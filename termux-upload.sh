#!/data/data/com.termux/files/usr/bin/bash
# Run this helper manually in Termux. It creates a new repository only.
set -euo pipefail
cd -- "$(dirname -- "$0")"
visibility="--private"
if [[ $# -gt 0 ]]; then visibility="$1"; shift; fi
case "$visibility" in
    --private|--public) ;;
    *) echo "Usage: bash termux-upload.sh [--private|--public] [new-repository-name]" >&2; exit 2 ;;
esac
repo="koji-xz-hub"
if [[ $# -gt 0 ]]; then repo="$1"; shift; fi
if [[ $# -ne 0 || ! "$repo" =~ ^[A-Za-z0-9][A-Za-z0-9._-]{0,99}$ ]]; then
    echo "Choose a new repository name using letters, numbers, dots, underscores or hyphens." >&2
    exit 2
fi
for tool in git gh; do
    command -v "$tool" >/dev/null || { echo "Install git and gh first." >&2; exit 1; }
done
files=(koji_xz_hub.lua loader.lua KojiXZHub.rbxmx README.md TESTS.txt termux-upload.sh)
for src in "${files[@]}"; do
    [[ -f "$src" && ! -L "$src" ]] || { echo "Missing regular file: $src" >&2; exit 1; }
done
if [[ -e .git || -L .git ]]; then echo "Extract a fresh copy first. This directory already has Git metadata." >&2; exit 1; fi
if ! gh auth status --hostname github.com >/dev/null 2>&1; then
    gh auth login --hostname github.com --git-protocol https --web
fi
owner="$(gh api --hostname github.com user --jq '.login')"
uid="$(gh api --hostname github.com user --jq '.id')"
[[ "$owner" =~ ^[A-Za-z0-9-]+$ && "$uid" =~ ^[0-9]+$ ]] || { echo "Cannot determine GitHub account." >&2; exit 1; }
printf 'New GitHub repository: %s/%s (%s)\n' "$owner" "$repo" "$visibility"
printf 'Upload the six package files listed in README.md? Type yes to continue: '
read -r answer
[[ "$answer" == yes ]] || { echo "No upload made."; exit 0; }
git init -b main
git config --local user.name "$owner"
git config --local user.email "$uid+$owner@users.noreply.github.com"
git config --local credential.https://github.com.helper '!gh auth git-credential'
git add -- "${files[@]}"
git commit -m "Add KOJI XZ Hub local UI and Studio model"
gh repo create "$owner/$repo" "$visibility" --source=. --remote=origin --push
printf 'Repository: https://github.com/%s/%s\n' "$owner" "$repo"
if [[ "$visibility" == --public ]]; then
    printf 'Raw source: https://raw.githubusercontent.com/%s/%s/main/koji_xz_hub.lua\n' "$owner" "$repo"
else
    printf 'Private repository. Use the signed-in GitHub file view to access source.\n'
fi
