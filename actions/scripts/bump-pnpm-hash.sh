#!/usr/bin/env bash
# Sync flake.nix's pnpmDeps.hash to whatever pnpm-lock.yaml currently produces.
# Idempotent: prints "ok" + leaves flake.nix untouched if the hash already matches.
# Shared by ci.yml's trivy job (in-memory only) and bump-pnpm-hash.yml (commits).
#
# Handles two starting states:
#   - hash = "sha256-...";    (the steady-state after a successful bump)
#   - hash = pkgs.lib.fakeHash;  (placeholder a developer leaves in to force a re-bump)
set -euo pipefail

ORIG_QUOTED=$(grep -oP 'hash = "\Ksha256-[A-Za-z0-9+/=]+' flake.nix | head -1 || true)
HAS_FAKEHASH=$(grep -c 'hash = pkgs\.lib\.fakeHash' flake.nix || true)
FAKE='sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA='

if [ -n "$ORIG_QUOTED" ]; then
  # Swap real → FAKE so the FOD build mismatches and prints the real `got:` hash.
  sed -i -E '0,/hash = "sha256-[A-Za-z0-9+\/=]+"/{ s|hash = "sha256-[A-Za-z0-9+\/=]+"|hash = "'"$FAKE"'"| }' flake.nix
elif [ "$HAS_FAKEHASH" -gt 0 ]; then
  : # Already a placeholder; build will mismatch as-is.
else
  echo "::error::No pnpmDeps.hash placeholder (quoted sha256 or pkgs.lib.fakeHash) found in flake.nix"
  exit 1
fi

PACKAGE=$(grep -oP '^\s+pname = "\K[^"]+' flake.nix | head -1)

# Expected to fail with the FOD mismatch — the `got:` line is the real hash.
LOG=$(nix build --impure --no-link --print-build-logs ".#$PACKAGE" 2>&1 || true)
# `|| true`: under pipefail a grep without a match would otherwise end the
# script silently, hiding the build log that explains why.
NEW=$(echo "$LOG" | grep -oP 'got:\s+\Ksha256-[A-Za-z0-9+/=]+' | head -1 || true)

if [ -z "$NEW" ]; then
  # The FAKE hash always mismatches, so a missing `got:` line means the build
  # failed for another reason (fetch error, broken lockfile, …).
  if [ -n "$ORIG_QUOTED" ]; then
    sed -i "s|$FAKE|$ORIG_QUOTED|" flake.nix
  fi
  echo "$LOG" | tail -n 60 >&2
  echo "::error::pnpmDeps build failed without a hash mismatch; see the log above"
  exit 1
elif [ "$NEW" = "$ORIG_QUOTED" ]; then
  sed -i "s|$FAKE|$ORIG_QUOTED|" flake.nix
  echo "ok"
else
  if [ -n "$ORIG_QUOTED" ]; then
    sed -i "s|$FAKE|$NEW|" flake.nix
    echo "bumped: $ORIG_QUOTED -> $NEW"
  else
    # Replace the whole `pkgs.lib.fakeHash` expression with the real quoted hash.
    sed -i -E "s|hash = pkgs\.lib\.fakeHash|hash = \"$NEW\"|" flake.nix
    echo "bumped: fakeHash -> $NEW"
  fi
fi
