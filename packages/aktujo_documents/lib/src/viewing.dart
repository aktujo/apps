// SPDX-License-Identifier: MIT
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:kernoid_files/viewer.dart';

import 'archive.dart';

/// Shows a version of a document: a PDF or an image in kernoid's viewer, anything else in another app of the system.
/// The viewer reads files, so the version is written – readable – below the app's temporary files, and removed when
/// the viewer closes; what another app was given, at the app's next start ([clearViewed]).
Future<void> viewVersion(
  BuildContext context,
  Archive archive, {
  required String space,
  required String document,
  required VersionItem version,
}) {
  final name = safeFileName(version.name);
  return viewFile(
    context,
    name: name,
    mediaType: version.mediaType,
    fetch: (directory) async {
      final bytes = await archive.original(space: space, document: document, number: version.number);
      return (await File('$directory${Platform.pathSeparator}$name').writeAsBytes(bytes, flush: true)).path;
    },
  );
}

/// The name of a version as one of a file on every system. Whoever shares a space names its files: nothing in the name
/// may lead out of a folder, name a part of a file or a device, or hide how it ends.
String safeFileName(String name) {
  // Separators, what Windows refuses, control characters, and those that turn the direction of writing.
  final plain = name.replaceAll(
    RegExp(r'[\x00-\x1f\x7f-\x9f/\\:*?"<>|\u061c\u200e\u200f\u2028-\u202e\u2066-\u2069]'),
    '_',
  );
  // Windows drops dots and spaces at the end; one at the beginning hides a file.
  var safe = plain.replaceAll(RegExp(r'^[. ]+|[. ]+$'), '');
  if (safe.isEmpty) return 'document';
  if (RegExp(r'^(con|prn|aux|nul|com[0-9]|lpt[0-9])(\.|$)', caseSensitive: false).hasMatch(safe)) safe = '_$safe';
  // File systems take 255 bytes: 60 characters of up to 4 each, the ending kept.
  final letters = safe.runes.toList();
  if (letters.length <= 60) return safe;
  final dot = letters.lastIndexOf(0x2e);
  final ending = dot > 0 && letters.length - dot <= 12 ? letters.sublist(dot) : const <int>[];
  return String.fromCharCodes([...letters.take(60 - ending.length), ...ending]);
}
