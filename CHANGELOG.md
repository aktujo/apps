<!-- SPDX-License-Identifier: MIT -->
# Changelog

What changes from release to release of aktujo's apps, newest first. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions follow [Semantic Versioning](https://semver.org).
The apps share aktujo's version numbers: apps 0.12.x belong to aktujo 0.12.x. 0.12.0 is the first release; the versions before it
stood in the files only.

## [Unreleased]

## [0.12.0] – 2027-01-02

The first release: the app for macOS, Linux, Android and Windows, in English and German – an archive on the device,
end-to-end encrypted, on aktujo 0.12 and kernoid 0.14. It builds for iOS as well, but there is no package: iOS installs
only what is signed. An archive of the app before 0.6.0 is not read; its folder is left alone.

### Added

- Documents with their versions, folders, kinds and fields, the search and the bin.
- Kinds of documents made in the app, imported from a file or taken from a catalog of templates.
- Scanning with the camera or from images into one PDF: the sheet found, straightened, trimmed, grey or black and white.
- Spaces kept in step between devices and shared through a relay: invitations, members, the recovery code.
- A space says what it does not show yet: how many changes a device with a wrong clock dated too far ahead, whose device it was
  and until when. Nothing of it is lost, but something may seem to be missing until then.
- Who removes a person and has their documents deleted is shown before if changes of these documents are not shown yet, and
  confirms it or leaves everything as it is.
- A space exported as a ZIP and read back in as a new one.
- A document opens in the app: PDFs, drawn by hayro in Rust, and images; anything else in another app of the system.
- A document that could not be read says so, and is read once more when you ask for it: “Read again”. One at which the app
  ended three times is not read again by itself.
- A document that another program added as one not to be read says so; “Read again” has it read after all.
- The licences of what others made and is in the app, in its settings.
- Packages of a release for macOS, Windows, Linux (x64, arm64) and Android, not signed by a developer account – for
  testing. Each comes with a statement of where it was built, from which commit and by which workflow:
  `gh attestation verify <package> --repo aktujo/apps`.

### Changed

- In a large space a change no longer asks the relay about every document. What others wrote comes once a minute, or when you
  synchronise.
- On macOS the app is built for Apple silicon only.
- Linux no longer needs WebKitGTK.
- Building: a build hook of Dart's builds the Rust side; cargokit and CocoaPods are gone.

### Fixed

- Android: the app checks a relay's certificate against the system's trust store; before, no relay could be reached over
  HTTPS. Not tried on a device yet (OPEN).

### Security

- A file made to take too much memory or time can still end the app or keep it from reading other documents, as an app
  cannot read files in a process of its own: what holds and what does not is in the README, “Files you did not make”.
