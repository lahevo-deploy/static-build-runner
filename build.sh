#!/usr/bin/env bash
# Fetch an approved private GitHub repository and publish its static site/ directory.
# Required build variables: SOURCE_REPOSITORY (owner/name), SOURCE_KEY_B64 (read-only SSH key), optional SOURCE_BRANCH.
set +x
set -euo pipefail
umask 077
[[ ${SOURCE_REPOSITORY-} =~ ^[a-zA-Z0-9][a-zA-Z0-9-]*/[a-zA-Z0-9._-]+$ ]]
branch=${SOURCE_BRANCH:-main}
[[ $branch =~ ^[a-zA-Z0-9][a-zA-Z0-9._/-]*$ ]]
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
printf %s "${SOURCE_KEY_B64:?Missing read-only build credential}" | base64 -d > "$work/key"
unset SOURCE_KEY_B64
chmod 600 "$work/key"
cat > "$work/known_hosts" <<'T16P'
[ssh.github.com]:443 ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl
T16P
export GIT_SSH_COMMAND="ssh -i $work/key -o IdentitiesOnly=yes -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=$work/known_hosts -o GlobalKnownHostsFile=/dev/null -o ConnectTimeout=20"
git clone --quiet --depth 1 --single-branch --branch "$branch" -- "ssh://git@ssh.github.com:443/$SOURCE_REPOSITORY.git" "$work/source"
unset GIT_SSH_COMMAND
rm -f -- "$work/key"
test -f "$work/source/site/index.html"
if find "$work/source/site" -mindepth 1 ! -type d ! -type f -print -quit | grep -q .; then
  printf '%s\n' 'Non-regular file in static output' >&2; exit 1
fi
if find "$work/source/site" -name '.git' -o -name '.env*' -o -name '*.pem' -o -name '*.key' | grep -q .; then
  printf '%s\n' 'Forbidden entry in static output' >&2; exit 1
fi
rm -rf -- dist
mkdir dist
cp -a -- "$work/source/site/." dist/
printf 'Ready: %s static files at source revision %s\n' "$(find dist -type f | wc -l)" "$(git -C "$work/source" rev-parse --short HEAD)"
