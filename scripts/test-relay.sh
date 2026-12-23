#!/bin/sh
# SPDX-License-Identifier: MIT
# Runs a command with a relay for the tests of synchronising (tools/test-relay), and stops the relay after it:
#   scripts/test-relay.sh cargo test --manifest-path rust/Cargo.toml
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
cargo build --quiet --manifest-path "$root/tools/test-relay/Cargo.toml" --target-dir "$root/tools/test-relay/target"
said=$(mktemp)
"$root/tools/test-relay/target/debug/test-relay" > "$said" &
relay=$!
trap 'kill "$relay" 2>/dev/null || true; rm -f "$said"' EXIT
tries=0
until [ -s "$said" ]; do
  tries=$((tries + 1))
  [ "$tries" -lt 100 ] && kill -0 "$relay" 2>/dev/null || { echo "the relay did not start" >&2; exit 1; }
  sleep 0.1
done
AKTUJO_TEST_RELAY=$(cat "$said") "$@"
