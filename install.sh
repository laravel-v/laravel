#!/usr/bin/env bash
set -euo pipefail

NAME="${1:-}"
if [ -z "$NAME" ]; then
  echo "usage: curl -fsSL https://raw.githubusercontent.com/laravel-v/laravel/main/install.sh | bash -s -- my-app"
  exit 1
fi

if ! command -v git >/dev/null 2>&1; then
  echo "git is required to create a new Laravel V project."
  exit 1
fi

REPO="https://github.com/laravel-v/laravel.git"
if [ -e "$NAME" ]; then
  echo "destination '$NAME' already exists"
  exit 1
fi

git clone --depth 1 "$REPO" "$NAME"
rm -rf "$NAME/.git" "$NAME/site" "$NAME/storage" "$NAME/resources"
rm -f "$NAME"/*.exe "$NAME"/*.manifest 2>/dev/null || true
sed -i "s/name: 'laravel_v'/name: '${NAME}'/" "$NAME/v.mod"
echo "Created Laravel V project in $NAME"
echo "Next: cd $NAME && v test tests/ && v run ."
