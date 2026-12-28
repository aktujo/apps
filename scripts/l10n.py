#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Writes the translations of packages/aktujo_documents, lib/src/l10n/documents_<language>.arb, from two sources: the
# texts aktujo's web app and terminal interface share (the crate aktujo-i18n, in the version rust/Cargo.lock holds)
# and the package's own (l10n/documents_<language>.arb). A shared key becomes a Dart name (`space.new` → `spaceNew`,
# `doc.added` → `docAdded`);
# what is filled in (`{n}`) becomes a placeholder. The terminal interface's texts (`tui.`) are left out. An own key that
# is a shared one too is an error – rename it. Then `flutter gen-l10n` in the package. With --check, it only compares
# (CI).
#   scripts/l10n.py [--check]
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PACKAGE = ROOT / "packages/aktujo_documents"
LANGUAGES = ["en", "de"]


def shared_folder():
    """The folder `locales/` of aktujo-i18n, as cargo has it for rust/Cargo.lock."""
    # In rust/, whose rust-toolchain.toml says which cargo: a runner of our own has no other.
    metadata = subprocess.run(
        ["cargo", "metadata", "--locked", "--format-version", "1"],
        cwd=ROOT / "rust", check=True, stdout=subprocess.PIPE, text=True,
    )
    for package in json.loads(metadata.stdout)["packages"]:
        if package["name"] == "aktujo-i18n":
            return Path(package["manifest_path"]).parent / "locales"
    sys.exit("aktujo-i18n is not a dependency of rust/Cargo.toml")


def dart_name(key):
    return re.sub(r"[._]([A-Za-z0-9])", lambda m: m.group(1).upper(), key)


def arb(language, shared, own):
    out = {"@@locale": language}
    for key, text in shared.items():
        if key.startswith("tui."):
            continue
        name = dart_name(key)
        out[name] = text
        placeholders = list(dict.fromkeys(re.findall(r"\{(\w+)\}", text)))
        if placeholders and language == "en":
            out[f"@{name}"] = {"placeholders": {p: {} for p in placeholders}}
    for key, value in own.items():
        if key == "@@locale":
            continue
        if key in out:
            sys.exit(f"l10n/documents_{language}.arb: {key} is a shared text of aktujo-i18n too – rename it")
        out[key] = value
    return json.dumps(out, indent=2, ensure_ascii=False) + "\n"


def main():
    folder = shared_folder()
    stale = []
    for language in LANGUAGES:
        shared = json.loads((folder / f"{language}.json").read_text(encoding="utf-8"))
        own = json.loads((PACKAGE / f"l10n/documents_{language}.arb").read_text(encoding="utf-8"))
        target = PACKAGE / f"lib/src/l10n/documents_{language}.arb"
        text = arb(language, shared, own)
        if target.exists() and target.read_text(encoding="utf-8") == text:
            continue
        if "--check" in sys.argv:
            stale.append(str(target.relative_to(ROOT)))
        else:
            target.write_text(text, encoding="utf-8")
    if stale:
        sys.exit("not up to date – run scripts/l10n.py: " + ", ".join(stale))


main()
