// SPDX-License-Identifier: MIT
import 'dart:io';

import 'package:kernoid_shell/kernoid_shell.dart';
import 'package:path_provider/path_provider.dart';

import 'archive.dart';

/// Where the key of the data folder is kept in the system's key store.
const _keyName = 'aktujo.archive-2';

/// Opens the archive in the app's own folder for application data – or makes it – or in [folder]. Its key is kept in
/// the system's key store ([KeyStore]), never beside the folder.
///
/// The folder is named for the second form of the data: what an app up to 0.2 kept (`aktujo`, in the first) cannot be
/// read any more and is left alone (aktujo/aktujo, docs/rfc/0012-on-kernoid.md, decision 8).
Future<Archive> openArchive({String? folder, String keyName = _keyName}) async {
  final path = folder ?? '${(await getApplicationSupportDirectory()).path}${Platform.pathSeparator}archive-2';
  final kept = await KeyStore.instance.read(key: keyName);
  final (archive, key) = await Archive.open(folder: path, key: kept);
  if (kept == null) await KeyStore.instance.write(key: keyName, value: key);
  return archive;
}
