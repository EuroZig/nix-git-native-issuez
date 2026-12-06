#!/bin/sh
# Points sources.json at a release: per flavor and system the archive's URL
# and SHA-256, from the release's SHA256SUMS.
#
#   scripts/update.sh VERSION SHA256SUMS [SOURCES]
#
# Writes nothing unless both flavors are there for every system. Needs jq.
set -eu

usage() {
    echo "usage: $0 VERSION SHA256SUMS [SOURCES]" >&2
    exit 2
}
[ $# -ge 2 ] && [ $# -le 3 ] || usage
version=$1
sums=$2
out=${3:-$(dirname "$0")/../sources.json}

case $version in
v*) echo "$0: VERSION is without the v: ${version#v}" >&2; exit 2 ;;
esac
echo "$version" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' ||
    { echo "$0: not a release version: $version" >&2; exit 2; }
[ -f "$sums" ] || { echo "$0: no such file: $sums" >&2; exit 2; }

base="https://github.com/EuroZig/git-native-issuez/releases/download/v$version"
json='{}'
for flavor in full minimal; do
    for pair in aarch64-macos:aarch64-darwin aarch64-linux:aarch64-linux \
        x86_64-linux:x86_64-linux; do
        target=${pair%%:*}
        system=${pair#*:}
        name="git-native-issuez-$version-$flavor-$target.tar.gz"
        hash=$(awk -v n="$name" '$2 == n || $2 == "*" n { print $1 }' "$sums")
        echo "$hash" | grep -Eq '^[0-9a-f]{64}$' ||
            { echo "$0: $name isn't in $sums" >&2; exit 1; }
        json=$(printf '%s' "$json" | jq --arg f "$flavor" --arg s "$system" \
            --arg u "$base/$name" --arg h "$hash" '.[$f][$s] = {url: $u, sha256: $h}')
    done
done
printf '%s' "$json" | jq --arg v "$version" '{version: $v} + .' > "$out.tmp"
mv "$out.tmp" "$out"
