#!/bin/sh
# SPDX-License-Identifier: MIT
# Runs a command with a relay for the tests of synchronising, and stops the relay after it:
#   scripts/test-relay.sh cargo test --manifest-path rust/Cargo.toml
# The relay is kernoid's own program, `kernoid-relay` on the PATH or the one KERNOID_RELAY names (README.md,
# Development), as it is set up by itself: only who holds a founding key founds spaces. It listens on a free port of
# this machine and keeps its file in a temporary directory; its address and the key are in AKTUJO_TEST_RELAY and
# AKTUJO_TEST_FOUNDING_KEY.
set -eu
program=${KERNOID_RELAY:-kernoid-relay}
command -v "$program" > /dev/null || { echo "$program not found – README.md, Development" >&2; exit 1; }
folder=$(mktemp -d)
key=$("$program" --data "$folder/data" --domain aktujo keys add tests 2>/dev/null)
KERNOID_RELAY__HTTP__LISTEN=127.0.0.1:0 NO_COLOR=1 \
  "$program" --data "$folder/data" --domain aktujo serve > "$folder/log" &
relay=$!
trap 'kill "$relay" 2>/dev/null || true; wait "$relay" 2>/dev/null || true; rm -rf "$folder"' EXIT
tries=0
# It says where it listens: "… address=127.0.0.1:<port> …".
until address=$(sed -n 's/.*address=\([0-9.:]*\).*/\1/p' "$folder/log" | head -n 1) && [ -n "$address" ]; do
  tries=$((tries + 1))
  [ "$tries" -lt 100 ] && kill -0 "$relay" 2>/dev/null || { cat "$folder/log" >&2; echo "the relay did not start" >&2; exit 1; }
  sleep 0.1
done
AKTUJO_TEST_FOUNDING_KEY="$key" AKTUJO_TEST_RELAY="http://$address/relay/aktujo" "$@"
