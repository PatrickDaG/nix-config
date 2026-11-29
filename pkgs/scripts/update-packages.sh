#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f flake.nix || ! -f pkgs/scripts/update-packages.sh ]]; then
  printf '%s\n' 'Run update-packages from the nix-config repository root.' >&2
  exit 2
fi

system=$(nix eval --impure --raw --expr builtins.currentSystem)
# `live-iso` is a generated image, not a local package pin.
targets=$(nix eval --json ".#packages.$system" --apply builtins.attrNames | jq -er '.[] | select(. != "live-iso")')
failed=()
while IFS= read -r package; do
  printf '\n==> Updating %s\n' "$package"
  nix-update --flake "$package" || failed+=("$package")
done <<< "$targets"

if (( ${#failed[@]} > 0 )); then
  printf '\nFailed package updates (%d):\n' "${#failed[@]}" >&2
  printf '  - %s\n' "${failed[@]}" >&2
  exit 1
fi

printf '\nAll package updates completed successfully.\n'
