#!/usr/bin/env bash
# 只允许两个固定包名，不执行制品中的任何代码。
set -euo pipefail
umask 077
cd "${1:?expected a prepared AUR directory}"
case "${2:-bin}" in
    bin) pkg=fcitx5-wetypex-next-bin ;;
    source) pkg=fcitx5-wetypex-next ;;
    *) exit 2 ;;
esac
grep -qx "pkgbase = $pkg" .SRCINFO
grep -qx "pkgname = $pkg" .SRCINFO
version() {
    awk '$1=="pkgver" { v=$3 } $1=="pkgrel" { r=$3 } END {
        if (v !~ /^[0-9]+(\.[0-9]+)+$/ || r !~ /^[0-9]+(\.[0-9]+)?$/) exit 1
        print v "-" r
    }'
}
candidate=$(version <.SRCINFO)
if [[ -z "${AUR_NEXT_BIN_SSH_KEY:-}" ]]; then
    echo "::warning::AUR account not configured. The verified build recipe is available as an artifact."
    exit 0
fi

temp=$(mktemp -d)
trap 'unlink "$temp/key" 2>/dev/null || true' EXIT
printf '%s\n' "$AUR_NEXT_BIN_SSH_KEY" >"$temp/key"
unset AUR_NEXT_BIN_SSH_KEY
# https://aur.archlinux.org/ 公布的 Ed25519 主机密钥，禁止在发布时自动信任新主机。
echo 'aur.archlinux.org ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEuBKrPzbawxA/k2g6NcyV5jmqwJ2s+zpgZGZ7tpLIcN' >"$temp/known_hosts"
export GIT_SSH_COMMAND="ssh -F /dev/null -i '$temp/key' -o IdentitiesOnly=yes -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile='$temp/known_hosts' -o ConnectTimeout=20 -o ConnectionAttempts=3"
export GIT_TERMINAL_PROMPT=0
remote="$temp/aur"
git clone --no-checkout "ssh://aur@aur.archlinux.org/$pkg.git" "$remote"
if git -C "$remote" rev-parse --verify --quiet HEAD >/dev/null; then
    git -C "$remote" show HEAD:.SRCINFO >"$temp/previous"
    grep -qx "pkgbase = $pkg" "$temp/previous"
    previous=$(version <"$temp/previous")
    if [[ "$candidate" != "$previous" && $(printf '%s\n' "$candidate" "$previous" | sort -V | tail -1) == "$previous" ]]; then
        echo "Refusing rollback from $previous" >&2
        exit 1
    fi
    git -C "$remote" read-tree HEAD
fi
cp PKGBUILD .SRCINFO fcitx5-wetypex.install "$remote/"
cd "$remote"
git add -- PKGBUILD .SRCINFO fcitx5-wetypex.install
if ! git diff --cached --quiet; then
    if [[ ${previous:-} == "$candidate" ]]; then
        echo 'Same version with different contents: review required' >&2
        exit 1
    fi
    git -c user.name=Loong-OvO -c user.email=112679489+Loong-OvO@users.noreply.github.com \
        commit -m "Update $pkg to $candidate"
    git push origin HEAD:refs/heads/master
fi
sha=$(git rev-parse HEAD)
[[ $(git ls-remote --exit-code origin refs/heads/master | cut -f1) == "$sha" ]]
for f in PKGBUILD .SRCINFO fcitx5-wetypex.install; do
    git show "HEAD:$f" | cmp - "$f"
done
printf 'Verified AUR master %s\n' "$sha"
if [[ -n ${GITHUB_OUTPUT:-} ]]; then
    printf 'sha=%s\n' "$sha" >> "$GITHUB_OUTPUT"
fi
