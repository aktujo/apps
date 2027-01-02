#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Whether the checkout can be released as a version: `scripts/release-check.sh 0.10.0`. Says everything that is wrong,
# changes nothing. The job `candidate` of .github/workflows/release.yml runs it before anybody is asked to approve.
set -euo pipefail
cd "$(dirname "$0")/.."
version=${1:-}
if ! [[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]]; then
  echo "usage: scripts/release-check.sh <version>, e.g. 0.10.0" >&2
  exit 2
fi

wrong=0
problem() { # file, what is wrong
  wrong=$((wrong + 1))
  echo "$1: $2" >&2
  if [ -n "${GITHUB_ACTIONS:-}" ]; then echo "::error file=$1::$2"; fi
}
says() { # file, the version it says
  [ "$2" = "$version" ] || problem "$1" "says version ${2:-(none)}, not $version"
}

# The app's version carries the number of the build after a plus sign, which app stores count.
said=$(sed -n 's/^version: *//p' pubspec.yaml)
says pubspec.yaml "${said%%+*}"
for file in packages/aktujo_documents/pubspec.yaml rust_builder/pubspec.yaml; do
  says "$file" "$(sed -n 's/^version: *//p' "$file")"
done
# The lock names the app's own packages by path, with their versions.
for package in aktujo_bridge aktujo_documents; do
  says pubspec.lock "$(sed -n "/^  $package:/,/^    version:/s/^    version: \"\(.*\)\"/\1/p" pubspec.lock)"
done
says rust/Cargo.toml "$(sed -n '/^\[package\]/,/^\[/s/^version = "\(.*\)"/\1/p' rust/Cargo.toml)"
says rust/Cargo.lock "$(grep -A 1 '^name = "aktujo_bridge"$' rust/Cargo.lock | sed -n 's/^version = "\(.*\)"/\1/p')"

# kernoid's kit at one release's tag everywhere: its Dart packages and the bridge in the native library belong together.
kit=$(sed -n 's/^kernoid_bridge = .*tag = "\([^"]*\)".*/\1/p' rust/Cargo.toml)
[[ $kit =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || problem rust/Cargo.toml "kernoid_bridge is not at a release's tag: ${kit:-(none)}"
for file in pubspec.yaml packages/aktujo_documents/pubspec.yaml rust_builder/pubspec.yaml; do
  refs=$(sed -n 's/^ *ref: *//p' "$file" | sort -u)
  [ "$refs" = "$kit" ] || problem "$file" "has kernoid's kit at ${refs//$'\n'/, }, rust/Cargo.toml at $kit"
done

# The apps share aktujo's version numbers: the first two places are those of the aktujo they are built on, the third is its
# own or a later one, for a correction of the apps alone.
# Cargo.toml names it twice, for the app and for the tests: both the same.
aktujo=$(sed -n 's/^aktujo-service = .*version = "=\([^"]*\)".*/\1/p' rust/Cargo.toml | sort -u)
own=${version%%-*}
if [ "${own%.*}" != "${aktujo%.*}" ] || [ "${own##*.}" -lt "${aktujo##*.}" ]; then
  problem rust/Cargo.toml "is on aktujo ${aktujo:-(none)}, which $version does not belong to"
fi

# The version has its section in the changelog, the newest, with the day of the release and something in it.
heading=$(grep '^## ' CHANGELOG.md | grep -v -m 1 '^## \[Unreleased\]' || true)
if [[ "$heading " != "## [$version] "* ]]; then
  problem CHANGELOG.md "the newest section is \"$heading\", not [$version]"
elif ! [[ $heading =~ \ –\ [0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
  problem CHANGELOG.md "\"$heading\" does not end with \" – YYYY-MM-DD\""
elif ! scripts/release-notes.sh "$version" >/dev/null 2>&1; then
  problem CHANGELOG.md "nothing is written about $version"
fi

if [ "$wrong" -gt 0 ]; then
  echo "$wrong problem(s): $version cannot be released from here" >&2
  exit 1
fi
echo "$version can be released"
