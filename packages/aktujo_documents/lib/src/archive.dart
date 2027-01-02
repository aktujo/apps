// SPDX-License-Identifier: MIT
import 'dart:convert';
import 'dart:typed_data';

import 'package:kernoid_bridge/kernoid_bridge.dart';

typedef Json = Map<String, dynamic>;

/// Calls a method of the program `aktujo` in the app's native library (rust/src/program.rs); the answer as it comes.
Future<Uint8List> _bytes(String method, [Json input = const {}]) =>
    programCall(program: 'aktujo', method: method, input: utf8.encode(jsonEncode(input)));

/// The same for methods that answer in JSON.
Future<dynamic> _call(String method, [Json input = const {}]) async =>
    jsonDecode(utf8.decode(await _bytes(method, input)));

List<T> _list<T>(dynamic json, T Function(Json) of) => [for (final item in json as List<dynamic>) of(item as Json)];

List<String> _strings(dynamic json) => (json as List<dynamic>).cast<String>();

/// The archive on this device: its spaces and documents. The native library holds one at a time, opened by
/// `openArchive`.
class Archive {
  const Archive._();

  /// Opens – or makes – the data folder [folder] with its [key], none for a new folder; also returns the key, to keep.
  /// Another folder that was open is closed.
  static Future<(Archive, String)> open({required String folder, String? key}) async {
    final opened = await _call('open', {'folder': folder, 'key': key}) as Json;
    return (const Archive._(), opened['key'] as String);
  }

  /// Closes the archive: reading and syncing in the background end.
  Future<void> close() => _call('close');

  /// The language names of kinds and fields are given in (`en`, `de` …).
  Future<void> setLanguage(String language) => _call('set_language', {'language': language});

  Future<List<SpaceItem>> spaces() async => _list(await _call('spaces'), SpaceItem.of);

  /// Founds a space; returns its identity.
  Future<String> foundSpace({required String name}) async => await _call('found_space', {'name': name}) as String;

  /// The documents found by [words] – all, without words – in a space or its bin, in [folder] if one is named. A query
  /// that cannot be answered fails with a message that begins with `search:`.
  Future<List<DocumentItem>> documents({
    required String space,
    String words = '',
    String? folder,
    bool bin = false,
  }) async =>
      _list(await _call('documents', {'space': space, 'words': words, 'folder': folder, 'bin': bin}), DocumentItem.of);

  /// Adds files by their paths; returns how many were new.
  Future<int> addFiles({required String space, required List<String> paths}) async =>
      await _call('add_files', {'space': space, 'paths': paths}) as int;

  Future<DocumentDetail> document({required String space, required String document}) async =>
      DocumentDetail.of(await _call('document', {'space': space, 'document': document}) as Json);

  /// The bytes of a version, from 1.
  Future<Uint8List> original({required String space, required String document, required int number}) =>
      _bytes('original', {'space': space, 'document': document, 'number': number});

  /// Reads a document that could not be read once more, in the background.
  Future<void> readAgain({required String space, required String document}) =>
      _call('read_again', {'space': space, 'document': document});

  Future<void> setTitle({required String space, required String document, required String title}) =>
      _call('set_title', {'space': space, 'document': document, 'title': title});

  /// Puts a document into the bin, or takes it out.
  Future<void> setTrashed({required String space, required String document, required bool trashed}) =>
      _call('set_trashed', {'space': space, 'document': document, 'trashed': trashed});

  // Folders

  Future<List<FolderItem>> folders({required String space}) async =>
      _list(await _call('folders', {'space': space}), FolderItem.of);

  /// Files a document into the folder of this name, made if there is none.
  Future<void> file({required String space, required String document, required String folder}) =>
      _call('file', {'space': space, 'document': document, 'folder': folder});

  /// Takes a document out of a folder, by the folder's identity.
  Future<void> unfile({required String space, required String document, required String folder}) =>
      _call('unfile', {'space': space, 'document': document, 'folder': folder});

  Future<void> renameFolder({required String space, required String folder, required String name}) =>
      _call('rename_folder', {'space': space, 'folder': folder, 'name': name});

  /// Removes a folder; its documents stay.
  Future<void> removeFolder({required String space, required String folder}) =>
      _call('remove_folder', {'space': space, 'folder': folder});

  // Scanning

  /// Adds photos or images as the pages of one new document, a PDF; returns its identity.
  Future<String> addScan({
    required String space,
    required List<String> paths,
    required String title,
    required ScanOptions options,
  }) async =>
      await _call('add_scan', {'space': space, 'paths': paths, 'title': title, 'options': options.json}) as String;

  // Export and import

  /// The name an export of a space gets.
  Future<String> exportFileName({required String space}) async =>
      await _call('export_file_name', {'space': space}) as String;

  /// Exports a space as a ZIP to [path] – not encrypted; a file that is there is not overwritten.
  Future<ExportItem> exportSpace({required String space, required String path}) async =>
      ExportItem.of(await _call('export_space', {'space': space, 'path': path}) as Json);

  /// Reads an export back in as a new space.
  Future<ImportItem> importSpace({required String path, String? name}) async =>
      ImportItem.of(await _call('import_space', {'path': path, 'name': name}) as Json);

  // Sync and sharing

  Future<String?> deviceName() async => await _call('device_name') as String?;

  /// Brings a space to a relay; returns the recovery code, shown this once. [foundingKey] is for a relay that asks for
  /// one; it is sent this once and not kept.
  Future<String> startSync({required String space, required String relay, String? foundingKey, String? name}) async =>
      await _call('start_sync', {'space': space, 'relay': relay, 'founding_key': foundingKey, 'name': name}) as String;

  Future<SyncItem> syncNow({required String space}) async =>
      SyncItem.of(await _call('sync_now', {'space': space}) as Json);

  /// An invitation, good for a day – for another device of this person or for [anotherPerson] – with [permissions]
  /// (`write`, `members`, `purge`; none: reading).
  Future<String> invite({
    required String space,
    required bool anotherPerson,
    required List<String> permissions,
  }) async =>
      await _call('invite', {'space': space, 'another_person': anotherPerson, 'permissions': permissions}) as String;

  /// Asks to join a space; returns its identity. Without its relay the request is kept, and sent once it answers.
  Future<String> join({required String invitation, String? name}) async =>
      await _call('join', {'invitation': invitation, 'name': name}) as String;

  /// Brings a space back with its recovery code.
  Future<SyncItem> recover({required String relay, required String space, required String code, String? name}) async =>
      SyncItem.of(await _call('recover', {'relay': relay, 'space': space, 'code': code, 'name': name}) as Json);

  Future<List<MemberItem>> members({required String space}) async =>
      _list(await _call('members', {'space': space}), MemberItem.of);

  /// Removes a person or a device; a person's documents go as [leaving] says – `space`: they stay with the space,
  /// `erase`: the person asked to be forgotten, or the identity of the person who gets them.
  ///
  /// If changes of documents that would be deleted are not shown yet, nobody is removed and they are the answer: who was
  /// shown them confirms it with their [HeldItem.code] as [confirmed]. Otherwise null.
  Future<HeldItem?> removeMember({
    required String space,
    required String member,
    String leaving = 'space',
    String? confirmed,
  }) async => HeldItem.maybe(
    await _call('remove_member', {'space': space, 'member': member, 'leaving': leaving, 'confirmed': confirmed}),
  );

  // The kind and the fields of a document

  Future<void> setKind({required String space, required String document, String? kind}) =>
      _call('set_kind', {'space': space, 'document': document, 'kind': kind});

  /// Confirms the value of a field, given as text; empty clears it.
  Future<void> setField({required String space, required String document, required String key, required String text}) =>
      _call('set_field', {'space': space, 'document': document, 'key': key, 'text': text});

  Future<void> confirmSuggestions({required String space, required String document}) =>
      _call('confirm_suggestions', {'space': space, 'document': document});

  // Kinds

  Future<List<KindItem>> kinds({required String space}) async =>
      _list(await _call('kinds', {'space': space}), KindItem.of);

  Future<String> addKind({required String space, required String name}) async =>
      await _call('add_kind', {'space': space, 'name': name}) as String;

  Future<void> renameKind({required String space, required String kind, required String name}) =>
      _call('rename_kind', {'space': space, 'kind': kind, 'name': name});

  Future<void> removeKind({required String space, required String kind}) =>
      _call('remove_kind', {'space': space, 'kind': kind});

  /// Adds a field of a type: `text`, `date`, `money`, `number` or `flag`.
  Future<void> addField({
    required String space,
    required String kind,
    required String name,
    required String fieldType,
  }) => _call('add_field', {'space': space, 'kind': kind, 'name': name, 'field_type': fieldType});

  Future<void> removeField({required String space, required String kind, required String key}) =>
      _call('remove_field', {'space': space, 'kind': kind, 'key': key});

  /// Sets the weight of a word that speaks for a kind; 0 takes it off.
  Future<void> setWord({required String space, required String kind, required String word, required int weight}) =>
      _call('set_word', {'space': space, 'kind': kind, 'word': word, 'weight': weight});

  /// Takes over a file of kinds; returns how many changed.
  Future<int> importKinds({required String space, required String path}) async =>
      await _call('import_kinds', {'space': space, 'path': path}) as int;

  // Catalogs

  Future<List<SourceItem>> sources() async => _list(await _call('sources'), SourceItem.of);

  Future<void> addSource({required String url}) => _call('add_source', {'url': url});

  Future<void> setSource({required String url, required bool active}) =>
      _call('set_source', {'url': url, 'active': active});

  Future<void> removeSource({required String url}) => _call('remove_source', {'url': url});

  /// The templates of every source that is on, read now over the network.
  Future<CatalogItem> catalog({required String space}) async =>
      CatalogItem.of(await _call('catalog', {'space': space}) as Json);

  /// What taking a template over would do to the kinds of a space – or, with [take], does it.
  Future<List<PlannedItem>> takeTemplate({
    required String space,
    required String source,
    required String id,
    required bool take,
  }) async =>
      _list(await _call('take_template', {'space': space, 'source': source, 'id': id, 'take': take}), PlannedItem.of);
}

/// A page of a scan as it will be, as PNG.
Future<Uint8List> scanPreview({
  required String path,
  required int turn,
  required List<double> corners,
  required ScanOptions options,
  required int width,
}) => _bytes('scan_preview', {'path': path, 'turn': turn, 'corners': corners, 'options': options.json, 'width': width});

/// The photo at [path] as it is, as PNG.
Future<Uint8List> scanPhoto({required String path, required int width}) =>
    _bytes('scan_photo', {'path': path, 'width': width});

/// The corners of the sheet in a photo, as eight shares; empty if none stands out.
Future<List<double>> scanCorners({required String path}) async => [
  for (final share in await _call('scan_corners', {'path': path}) as List<dynamic>) (share as num).toDouble(),
];

/// A space, as the list shows it.
class SpaceItem {
  SpaceItem.of(Json json)
    : id = json['id'] as String,
      name = json['name'] as String,
      documents = json['documents'] as int,
      trashed = json['trashed'] as int,
      relay = json['relay'] as String?,
      permissions = _strings(json['permissions']).toSet(),
      waiting = json['waiting'] as bool,
      queued = json['queued'] as int,
      syncedAt = json['synced_at'] as int?,
      syncProblem = json['sync_problem'] as String?,
      heldBack = HeldItem.maybe(json['held_back']);

  final String id;
  final String name;
  final int documents;
  final int trashed;

  /// The relay it is synchronised through, if it is.
  final String? relay;

  /// What this device may do there: `write`, `members`, `purge` – none of them: it reads.
  final Set<String> permissions;

  /// Whether this device asked to join and waits to be taken in.
  final bool waiting;

  /// Changes made here that wait for the relay.
  final int queued;

  /// When synchronising it last ended since the app started, in milliseconds since 1970 – or failed, with why.
  final int? syncedAt;
  final String? syncProblem;

  /// What is there and not shown yet, if anything.
  final HeldItem? heldBack;
}

/// Changes that are not shown yet, as a device with a wrong clock dated them too far ahead.
class HeldItem {
  HeldItem.of(Json json)
    : changes = json['changes'] as int,
      until = json['until'] as int,
      by = [
        for (final device in json['by'] as List<dynamic>)
          (name: device['name'] as String?, changes: device['changes'] as int, until: device['until'] as int),
      ],
      code = json['code'] as String;

  static HeldItem? maybe(dynamic json) => json == null ? null : HeldItem.of(json as Json);

  final int changes;

  /// When all of them are shown at the latest, in milliseconds since 1970.
  final int until;

  /// The devices that dated them, each with how many and until when.
  final List<({String? name, int changes, int until})> by;

  /// Stands for exactly these changes; another as soon as one is added or shown.
  final String code;
}

/// A person of a synchronised space, with their devices.
class MemberItem {
  MemberItem.of(Json json)
    : id = json['id'] as String,
      name = json['name'] as String?,
      you = json['you'] as bool,
      devices = _list(json['devices'], DeviceItem.of);

  final String id;
  final String? name;
  final bool you;
  final List<DeviceItem> devices;
}

/// A device of a member.
class DeviceItem {
  DeviceItem.of(Json json)
    : id = json['id'] as String,
      name = json['name'] as String?,
      permissions = _strings(json['permissions']).toSet(),
      isThis = json['this'] as bool,
      recovery = json['recovery'] as bool;

  final String id;
  final String? name;
  final Set<String> permissions;
  final bool isThis;

  /// Whether this is no device but the recovery code.
  final bool recovery;
}

/// What a synchronisation did.
class SyncItem {
  SyncItem.of(Json json)
    : received = json['received'] as int,
      sent = json['sent'] as int,
      added = json['added'] as int,
      waiting = json['waiting'] as bool;

  final int received;
  final int sent;

  /// Devices taken in after an invitation.
  final int added;
  final bool waiting;
}

/// A folder of a space.
class FolderItem {
  FolderItem.of(Json json) : id = json['id'] as String, name = json['name'] as String;

  final String id;
  final String name;
}

/// A document, as a list shows it.
class DocumentItem {
  DocumentItem.of(Json json)
    : space = json['space'] as String,
      id = json['id'] as String,
      title = json['title'] as String,
      date = json['date'] as String,
      kind = json['kind'] as String?,
      folders = _list(json['folders'], FolderItem.of),
      reading = json['reading'] as String,
      trashed = json['trashed'] as bool,
      excerpt = json['excerpt'] as String;

  final String space;
  final String id;
  final String title;

  /// `YYYY-MM-DD`: its field `date`, or the day it was added.
  final String date;

  /// The kind, confirmed or else suggested – by its name.
  final String? kind;
  final List<FolderItem> folders;

  /// `waiting`, `reading`, `done`, `failed` or `skipped` (not to be read).
  final String reading;
  final bool trashed;

  /// Where the words looked for were found.
  final String excerpt;
}

/// A version of a document.
class VersionItem {
  VersionItem.of(Json json)
    : number = json['number'] as int,
      name = json['name'] as String,
      mediaType = json['media_type'] as String,
      size = json['size'] as int;

  final int number;
  final String name;
  final String mediaType;
  final int size;
}

/// A field of a document.
class FieldItem {
  FieldItem.of(Json json)
    : key = json['key'] as String,
      name = json['name'] as String,
      fieldType = json['field_type'] as String,
      value = json['value'] as String,
      suggested = json['suggested'] as String?;

  final String key;
  final String name;

  /// `text`, `date` (`YYYY-MM-DD`), `money` (`12.50 EUR`), `number` or `flag` (`yes`, `no`).
  final String fieldType;

  /// The confirmed value as text; empty if none was confirmed.
  final String value;

  /// What was read from the document and not confirmed yet.
  final String? suggested;
}

/// A document with what its page shows.
class DocumentDetail {
  DocumentDetail.of(Json json)
    : item = DocumentItem.of(json['item'] as Json),
      kindId = json['kind_id'] as String?,
      kindSuggested = json['kind_suggested'] as String?,
      versions = _list(json['versions'], VersionItem.of),
      fields = _list(json['fields'], FieldItem.of),
      text = json['text'] as String;

  final DocumentItem item;

  /// The kind a person confirmed, by its identity.
  final String? kindId;

  /// The kind suggested and not confirmed, by its identity.
  final String? kindSuggested;
  final List<VersionItem> versions;
  final List<FieldItem> fields;

  /// What was read; empty until it is.
  final String text;
}

/// A kind of document of a space.
class KindItem {
  KindItem.of(Json json)
    : id = json['id'] as String,
      name = json['name'] as String,
      fields = _list(json['fields'], FieldDefItem.of),
      words = _list(json['words'], WordItem.of),
      origin = json['origin'] == null ? null : KindOrigin.of(json['origin'] as Json);

  final String id;
  final String name;
  final List<FieldDefItem> fields;
  final List<WordItem> words;

  /// The template it was taken over from; none for a kind made here.
  final KindOrigin? origin;
}

/// A field of a kind.
class FieldDefItem {
  FieldDefItem.of(Json json)
    : key = json['key'] as String,
      name = json['name'] as String,
      fieldType = json['field_type'] as String;

  final String key;
  final String name;
  final String fieldType;
}

/// A word that speaks for a kind, with its weight.
class WordItem {
  WordItem.of(Json json) : word = json['word'] as String, weight = json['weight'] as int;

  final String word;
  final int weight;
}

/// Where a kind came from: a template of a catalog – or, without source and template, a file.
class KindOrigin {
  KindOrigin.of(Json json)
    : source = json['source'] as String?,
      template = json['template'] as String?,
      changed = json['changed'] as bool;

  final String? source;
  final String? template;

  /// Whether the kind was changed here since it was taken over.
  final bool changed;
}

/// A source of templates on this device.
class SourceItem {
  SourceItem.of(Json json)
    : url = json['url'] as String,
      active = json['active'] as bool,
      official = json['official'] as bool;

  final String url;
  final bool active;

  /// The official catalog: it can be switched off, not removed.
  final bool official;
}

/// The templates of every source that is on, and the sources that could not be read.
class CatalogItem {
  CatalogItem.of(Json json)
    : templates = _list(json['templates'], TemplateItem.of),
      problems = _strings(json['problems']);

  final List<TemplateItem> templates;
  final List<String> problems;
}

/// A template of a catalog, as it stands for a space.
class TemplateItem {
  TemplateItem.of(Json json)
    : source = json['source'] as String,
      sourceName = json['source_name'] as String,
      id = json['id'] as String,
      name = json['name'] as String,
      description = json['description'] as String,
      kinds = _strings(json['kinds']),
      standing = json['standing'] as String;

  final String source;
  final String sourceName;
  final String id;
  final String name;
  final String description;
  final List<String> kinds;

  /// `new`, `taken` or `update`.
  final String standing;
}

/// What taking a template over does, or did, to one kind.
class PlannedItem {
  PlannedItem.of(Json json)
    : id = json['id'] as String,
      name = json['name'] as String,
      step = json['step'] as String,
      conflicts = _strings(json['conflicts']);

  final String id;
  final String name;

  /// `new`, `same`, `replace`, `merge` or `gone`.
  final String step;

  /// Items changed both here and in the template, kept as here.
  final List<String> conflicts;
}

/// What an export wrote.
class ExportItem {
  ExportItem.of(Json json) : documents = json['documents'] as int, missing = json['missing'] as int;

  final int documents;

  /// Originals whose bytes are not on this device (yet).
  final int missing;
}

/// What reading an export back in did.
class ImportItem {
  ImportItem.of(Json json)
    : space = json['space'] as String,
      kinds = json['kinds'] as int,
      documents = json['documents'] as int,
      missing = json['missing'] as int,
      skipped = _strings(json['skipped']);

  final String space;
  final int kinds;
  final int documents;
  final int missing;
  final List<String> skipped;
}

/// How scanned pages are improved.
class ScanOptions {
  const ScanOptions({
    required this.deskew,
    required this.colour,
    this.trim = 0,
    this.turns = const [],
    this.corners = const [],
  });

  /// Straighten each page by the skew of its text.
  final bool deskew;

  /// `keep`, `grey` or `black_white`.
  final String colour;

  /// What is cut away from every side, as a share of the page.
  final double trim;

  /// Quarter turns clockwise for each page.
  final List<int> turns;

  /// The corners of the sheet on each page: eight shares, or none for the whole photo.
  final List<List<double>> corners;

  Json get json => {
    'deskew': deskew,
    'colour': colour,
    'turns': turns,
    'crop_left': trim,
    'crop_top': trim,
    'crop_right': trim,
    'crop_bottom': trim,
    'corners': corners,
  };
}
