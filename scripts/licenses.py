#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Writes the licences of what others made and is in the app's native library and look, as licenses.toml says; with
# --check it compares instead and fails if a file is not current (CI). Run it after changing rust/Cargo.lock.
#   scripts/licenses.py [--check]
# The work is done by kernoid's scripts/licenses.py (AGPL-3.0-or-later, a program of its own), from the checkout cargo has
# of kernoid's repository for kernoid_bridge: nothing of it is copied here. It needs the Rust of rust/rust-toolchain.toml.
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def folders():
    """Where cargo has each crate of rust/Cargo.lock, by its name."""
    command = ["cargo", "metadata", "--locked", "--format-version=1"]
    listed = subprocess.run(command, cwd=ROOT / "rust", check=True, stdout=subprocess.PIPE, text=True)
    return {p["name"]: Path(p["manifest_path"]).parent for p in json.loads(listed.stdout)["packages"]}


def main():
    crates = folders()
    # kernoid's repository at the tag in rust/Cargo.toml: the bridge is its kit/flutter/kernoid_bridge/rust.
    checkout = crates["kernoid_bridge"].parents[3]
    config = (ROOT / "licenses.toml").read_text(encoding="utf-8")
    config = re.sub(r"\{crate:([\w-]+)\}", lambda m: crates[m[1]].as_posix(), config)
    for name, place in (("repo", ROOT), ("kernoid", checkout)):
        config = config.replace("{" + name + "}", place.as_posix())
    with tempfile.TemporaryDirectory() as folder:
        filled = Path(folder) / "licenses.toml"
        filled.write_text(config, encoding="utf-8")
        script = [sys.executable, "-B", str(checkout / "scripts/licenses.py"), "--config", str(filled)]
        # In rust/, where rustup takes the Rust of the crate.
        sys.exit(subprocess.run([*script, *sys.argv[1:]], cwd=ROOT / "rust").returncode)


main()
