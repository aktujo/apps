// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'documents_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class DocumentsLocalizationsDe extends DocumentsLocalizations {
  DocumentsLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get language => 'Deutsch';

  @override
  String get tagline => 'Deine Dokumente, sicher verwahrt – Ende zu Ende.';

  @override
  String get spaces => 'Spaces';

  @override
  String get spaceNew => 'Neuer Space';

  @override
  String get spaceName => 'Name des Space';

  @override
  String get spaceFound => 'Anlegen';

  @override
  String get spaceRename => 'Umbenennen';

  @override
  String get spaceFirst =>
      'Gib deinem ersten Space einen Namen – zum Beispiel ein privates Archiv. Weitere können folgen.';

  @override
  String get search => 'Suchen';

  @override
  String get searchPlaceholder => 'Wörter suchen, \"eine Phrase\"';

  @override
  String get filterKind => 'Art';

  @override
  String get filterAnyKind => 'Jede Art';

  @override
  String get filterFrom => 'Von';

  @override
  String get filterTo => 'Bis';

  @override
  String get filterReset => 'Filter zurücksetzen';

  @override
  String get binOutside => 'Dokumente';

  @override
  String get binInside => 'Papierkorb';

  @override
  String get binBoth => 'Alle';

  @override
  String get docAdd => 'Dateien hinzufügen';

  @override
  String get docDrop => 'Dateien hier ablegen, um sie hinzuzufügen';

  @override
  String docAdded(Object n) {
    return '$n hinzugefügt';
  }

  @override
  String docKnown(Object n) {
    return '$n waren schon da';
  }

  @override
  String get docNone => 'Hier sind keine Dokumente.';

  @override
  String docFound(Object n) {
    return '$n Dokumente';
  }

  @override
  String get docBack => 'Zurück';

  @override
  String get docTitle => 'Titel';

  @override
  String get docDate => 'Datum';

  @override
  String get docKind => 'Art';

  @override
  String get docNoKind => 'Keine Art';

  @override
  String get docSuggested => 'vorgeschlagen';

  @override
  String get docConfirm => 'Bestätigen';

  @override
  String get docFields => 'Felder';

  @override
  String get docVersions => 'Versionen';

  @override
  String docVersion(Object n) {
    return 'Version $n';
  }

  @override
  String get docAddVersion => 'Version hinzufügen';

  @override
  String get docOpen => 'Öffnen';

  @override
  String get docDownload => 'Herunterladen';

  @override
  String get docText => 'Gelesener Text';

  @override
  String get docTrash => 'In den Papierkorb';

  @override
  String get docRestore => 'Aus dem Papierkorb holen';

  @override
  String get docInBin => 'Im Papierkorb';

  @override
  String docTitleSuggestion(Object title) {
    return 'Vorgeschlagener Titel: $title';
  }

  @override
  String get docTake => 'Übernehmen';

  @override
  String get docEdit => 'Bearbeiten';

  @override
  String get docClear => 'Leeren';

  @override
  String get docSave => 'Speichern';

  @override
  String get docCancel => 'Abbrechen';

  @override
  String get readingWaiting => 'wartet aufs Lesen';

  @override
  String get readingReading => 'wird gelesen';

  @override
  String get readingDone => 'gelesen';

  @override
  String get readingFailed => 'Lesen fehlgeschlagen';

  @override
  String get readingSkipped => 'wird nicht gelesen';

  @override
  String get readingAgain => 'Erneut lesen';

  @override
  String readingUnread(Object unread, Object pages) {
    return '$unread von $pages Seiten ohne Text';
  }

  @override
  String get readingOcr => 'mit OCR';

  @override
  String get readingNoOcr => 'Dieser Build liest nur Textebenen (aktujo-minimal).';

  @override
  String readingProblem(Object problem) {
    return 'Das Lesen im Hintergrund ist angehalten: $problem';
  }

  @override
  String get valueYes => 'Ja';

  @override
  String get valueNo => 'Nein';

  @override
  String get docReading => 'Lesen';

  @override
  String get languageChoose => 'Sprache';

  @override
  String get settings => 'Einstellungen';

  @override
  String get settingsAbout => 'Dieses Programm';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsDevice => 'Gerät';

  @override
  String get settingsOcr => 'Liest Seiten ohne Text (OCR)';

  @override
  String get settingsLicenses => 'Lizenzen der Teile von anderen';

  @override
  String get theme => 'Farbschema';

  @override
  String get themeAuto => 'Wie das System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get syncTitle => 'Sync und Teilen';

  @override
  String get syncNotYet => 'Dieser Space ist nur auf diesem Gerät.';

  @override
  String syncQueued(Object count) {
    return '$count Änderungen warten auf das Relay.';
  }

  @override
  String get syncRelay => 'Adresse des Relays';

  @override
  String get syncRelayHint =>
      'Die Adresse eines kernoid-relay oder eines kernoid, der Relays führt – auf einem kleinen Server oder im Heimnetz. Er sieht nur verschlüsselte Daten.';

  @override
  String get syncFoundingKey => 'Gründungsschlüssel, falls das Relay einen verlangt';

  @override
  String get syncFoundingKeyHint =>
      'Wer das Relay betreibt, erzeugt den Schlüssel und gibt ihn dir. Er wird nur dieses eine Mal gebraucht und nicht gespeichert.';

  @override
  String get syncStart => 'Sync starten';

  @override
  String get syncCode => 'Wiederherstellungscode';

  @override
  String get syncCodeHint =>
      'Schreib ihn auf und bewahre ihn sicher auf. Er wird nur jetzt gezeigt: Ohne ihn und ohne ein Gerät dieses Space ist der Space verloren.';

  @override
  String get syncCodeDone => 'Ich habe ihn notiert';

  @override
  String syncVia(Object relay) {
    return 'Synchronisiert über $relay';
  }

  @override
  String syncLast(Object time) {
    return 'Zuletzt synchronisiert $time';
  }

  @override
  String get syncNever => 'Seit dem Start des Programms nicht synchronisiert';

  @override
  String get syncNow => 'Jetzt synchronisieren';

  @override
  String syncReport(Object received, Object sent) {
    return '$received empfangen, $sent gesendet';
  }

  @override
  String syncAdded(Object count) {
    return 'Geräte hinzugefügt: $count';
  }

  @override
  String get syncWaiting =>
      'Dieses Gerät wartet darauf, von einem Gerät des Space aufgenommen zu werden – bei dessen nächstem Sync.';

  @override
  String syncProblem(Object problem) {
    return 'Sync fehlgeschlagen: $problem';
  }

  @override
  String heldBack(Object count, Object day, Object by) {
    return 'Noch nicht sichtbare Änderungen: $count, spätestens am $day sind alle da. Auf einem Gerät ging die Uhr falsch: $by. Bis dahin kann etwas zu fehlen scheinen; verloren ist nichts davon. Dokumente mit solchen Änderungen lassen sich nur mit Bestätigung endgültig löschen.';
  }

  @override
  String heldBy(Object name, Object count, Object day) {
    return '$name: $count bis $day';
  }

  @override
  String heldPurge(Object by) {
    return 'Änderungen an diesem Dokument sind noch nicht sichtbar, weil auf einem Gerät die Uhr falsch ging – $by. Darunter kann eine Sperre sein. Du kannst darauf warten oder bestätigen, dass es trotzdem gelöscht wird.';
  }

  @override
  String heldConfirm(Object by, Object title) {
    return 'Noch nicht sichtbare Änderungen gehen mit verloren, und niemand kann sie vorher sehen – $by. Darunter kann eine Sperre sein, oder dass es inzwischen jemand anderem gehört. „$title“ trotzdem endgültig löschen?';
  }

  @override
  String heldConfirmPerson(Object name, Object by) {
    return 'Änderungen an Dokumenten von $name sind noch nicht sichtbar: Sie gehen mit verloren, und niemand kann sie vorher sehen – $by. Darunter kann eine Sperre sein, oder dass ein Dokument inzwischen jemand anderem gehört. Diese Dokumente trotzdem endgültig löschen? Sonst bleibt $name im Space.';
  }

  @override
  String heldConfirmPrompt(Object code) {
    return 'zum Löschen trotzdem $code eingeben';
  }

  @override
  String get syncInvite => 'Einladen';

  @override
  String get syncInviteHint =>
      'Die Einladung gilt einen Tag; das Gerät wird beim nächsten Sync dieses Geräts aufgenommen, mit dem, was angekreuzt ist – nichts angekreuzt: es darf nur lesen.';

  @override
  String get syncInviteDevice => 'Ein weiteres eigenes Gerät';

  @override
  String get syncInvitePerson => 'Eine andere Person';

  @override
  String get syncInvitation => 'Einladung – weitergeben';

  @override
  String get syncCopy => 'Kopieren';

  @override
  String get syncCopied => 'Kopiert';

  @override
  String get syncMembers => 'Mitglieder';

  @override
  String get syncThisDevice => 'dieses Gerät';

  @override
  String get syncRemove => 'Entfernen';

  @override
  String syncRemoveConfirm(Object name) {
    return '$name entfernen? Es bekommt danach nichts Neues mehr.';
  }

  @override
  String get syncReadOnly => 'Dieses Gerät darf in diesem Space nur lesen.';

  @override
  String get permissionsWrite => 'Darf schreiben';

  @override
  String get permissionsMembers => 'Darf Mitglieder verwalten';

  @override
  String get permissionsPurge => 'Darf endgültig löschen';

  @override
  String get settingsDeviceName => 'Name dieses Geräts';

  @override
  String get settingsDeviceNameHint =>
      'Die anderen Mitglieder eines Space sehen ihn – zum Beispiel „Laptop“ oder „Annas Handy“.';

  @override
  String get settingsJoin => 'Einem Space beitreten';

  @override
  String get settingsJoinHint => 'Füge eine Einladung ein, die du bekommen hast.';

  @override
  String get settingsRecover => 'Einen Space zurückholen';

  @override
  String get settingsRecoverHint => 'Mit seinem Wiederherstellungscode, wenn kein Gerät des Space mehr da ist.';

  @override
  String get settingsSpace => 'Kennung des Space';

  @override
  String get syncJoin => 'Beitreten';

  @override
  String get syncRecover => 'Zurückholen';

  @override
  String get syncInvitationField => 'Einladung';

  @override
  String get kindsTitle => 'Arten';

  @override
  String get kindsHint =>
      'Dokumentarten legst du selbst fest – Briefe, Noten, Paper, die Bücher einer Sammlung, alles. Jeder Space hat seine eigenen; sie werden mit seinen Mitgliedern geteilt.';

  @override
  String get kindsNone => 'Noch keine Arten. Lege eine an oder importiere eine Vorlage.';

  @override
  String get kindsNewName => 'Name einer neuen Art';

  @override
  String get kindsAdd => 'Art anlegen';

  @override
  String get kindsImport => 'Vorlage importieren …';

  @override
  String get kindsExport => 'Arten exportieren';

  @override
  String get kindsImportHint =>
      'Eine Vorlage ist eine JSON-Datei mit Arten, z. B. von github.com/aktujo/catalog oder aus einem anderen Space exportiert. Arten mit gleicher Kennung werden ersetzt.';

  @override
  String kindsImported(Object n) {
    return '$n Arten übernommen';
  }

  @override
  String get kindsSaved => 'Gespeichert';

  @override
  String kindsFieldCount(Object n) {
    return '$n Felder';
  }

  @override
  String get kindsName => 'Name';

  @override
  String get kindsFieldName => 'Feld';

  @override
  String get kindsFieldType => 'Typ';

  @override
  String get kindsLabels => 'Steht hinter';

  @override
  String get kindsLabelsPlaceholder => 'Bezeichnungen, durch Komma getrennt';

  @override
  String get kindsInTitle => 'Im Titel';

  @override
  String get kindsOrder => 'Reihenfolge';

  @override
  String get kindsUp => 'Nach oben';

  @override
  String get kindsDown => 'Nach unten';

  @override
  String kindsRemoveField(Object name) {
    return 'Feld $name entfernen';
  }

  @override
  String get kindsNewField => 'Name eines neuen Felds';

  @override
  String get kindsWords => 'Wörter, die für diese Art sprechen';

  @override
  String get kindsWordsHint =>
      'Eins pro Zeile, wahlweise mit Gewicht: „isbn = 6“. Ohne Gewicht zählt ein Wort 2; ab einer Summe von 6 wird die Art vorgeschlagen.';

  @override
  String get kindsAsJson => 'Als JSON bearbeiten';

  @override
  String get kindsRemove => 'Art entfernen';

  @override
  String kindsRemoveConfirm(Object name) {
    return 'Die Art „$name“ entfernen? Ihre Dokumente behalten sie.';
  }

  @override
  String get typeText => 'Text';

  @override
  String get typeDate => 'Datum';

  @override
  String get typeMoney => 'Betrag';

  @override
  String get typeNumber => 'Zahl';

  @override
  String get typeFlag => 'Ja/Nein';

  @override
  String get catalogBrowse => 'Aus Katalog …';

  @override
  String get catalogTitle => 'Vorlagen aus Katalogen';

  @override
  String get catalogHint =>
      'Jetzt aus den eingeschalteten Quellen gelesen (Einstellungen). Vor dem Übernehmen siehst du, was eine Vorlage ändern würde.';

  @override
  String get catalogReload => 'Neu lesen';

  @override
  String get catalogReading => 'Lese die Quellen …';

  @override
  String catalogUnreadable(Object source, Object problem) {
    return '$source ließ sich nicht lesen: $problem';
  }

  @override
  String get catalogEmpty => 'Keine Vorlagen – sind die Quellen eingeschaltet?';

  @override
  String catalogUpdates(Object n) {
    return '$n Vorlagen haben ein Update.';
  }

  @override
  String get catalogTag => 'Tag';

  @override
  String get catalogAnyTag => 'Alle';

  @override
  String get catalogOpen => 'Ansehen';

  @override
  String get catalogShowUpdate => 'Update ansehen';

  @override
  String get catalogOfficial => 'offiziell';

  @override
  String catalogNotReviewed(Object source) {
    return 'Aus $source – nicht vom aktujo-Team geprüft.';
  }

  @override
  String get catalogStandingTaken => 'übernommen';

  @override
  String get catalogStandingUpdate => 'Update';

  @override
  String get catalogStepNew => 'neu';

  @override
  String get catalogStepSame => 'schon gleich';

  @override
  String get catalogStepReplace => 'ersetzt die Art hier';

  @override
  String get catalogStepMerge => 'hier geändert – wird zusammengeführt';

  @override
  String get catalogStepGone => 'nicht mehr in der Vorlage';

  @override
  String get catalogAdd => 'Hinzufügen';

  @override
  String get catalogSkip => 'Weglassen';

  @override
  String get catalogReplace => 'Ersetzen';

  @override
  String get catalogMerge => 'Zusammenführen, Änderungen hier behalten';

  @override
  String get catalogTheirs => 'Fassung der Vorlage übernehmen';

  @override
  String get catalogKeepMine => 'So lassen, wie sie hier ist';

  @override
  String get catalogRemove => 'Entfernen';

  @override
  String get catalogConflicts => 'Hier und in der Vorlage geändert – die Fassung hier bleibt:';

  @override
  String get catalogItem => 'Was';

  @override
  String get catalogMine => 'Hier';

  @override
  String get catalogTheirsColumn => 'Vorlage';

  @override
  String get catalogAbsent => '(entfernt)';

  @override
  String get catalogTake => 'Übernehmen';

  @override
  String get sourcesTitle => 'Quellen für Vorlagen';

  @override
  String get sourcesHint =>
      'Kataloge, aus denen aktujo Vorlagen liest – nur, wenn du einen öffnest. Den offiziellen Katalog kannst du ausschalten.';

  @override
  String get sourcesOfficial => 'offiziell';

  @override
  String get sourcesAdd => 'Quelle hinzufügen';

  @override
  String get sourcesRemove => 'Entfernen';

  @override
  String sourcesRemoveConfirm(Object source) {
    return 'Die Quelle $source entfernen?';
  }

  @override
  String get watchTitle => 'Überwachte Ordner';

  @override
  String get watchHint =>
      'Neue Dateien in einem Ordner dieses Geräts – etwa vom Scanner – kommen von selbst in einen Space: PDF, PNG, JPEG und TIFF, sobald sie fertig geschrieben sind. aktujo sieht alle paar Sekunden nach, solange es läuft; in Unterordner nur, wenn du es willst.';

  @override
  String get watchFolder => 'Ordner';

  @override
  String get watchFolderPlaceholder => '/Users/…/Scans – der volle Pfad';

  @override
  String get watchSpace => 'Space';

  @override
  String get watchMoveOption => 'Aufgenommene Dateien in den Ordner „added“ darin verschieben';

  @override
  String get watchAdd => 'Ordner überwachen';

  @override
  String get watchLeave => 'Dateien bleiben liegen';

  @override
  String get watchMove => 'Dateien werden nach „added“ verschoben';

  @override
  String get watchToMove => 'Verschieben';

  @override
  String get watchToLeave => 'Liegen lassen';

  @override
  String watchTaken(Object n, Object time) {
    return '$n aufgenommen, zuletzt $time';
  }

  @override
  String get watchRemove => 'Nicht mehr überwachen';

  @override
  String watchRemoveConfirm(Object folder) {
    return '$folder nicht mehr überwachen? Seine Dateien und die daraus aufgenommenen Dokumente bleiben.';
  }

  @override
  String get improveOpen => 'Verbessern …';

  @override
  String get improveTitle => 'Verbessern';

  @override
  String get improveHint =>
      'Drehen, gerade richten, zuschneiden, Graustufen oder Schwarz-Weiß, Seiten wählen und ordnen – gespeichert als neue Version; die bisherige bleibt.';

  @override
  String get improvePages => 'Seiten';

  @override
  String improvePage(Object n) {
    return 'Seite $n';
  }

  @override
  String improveShow(Object n) {
    return 'Seite $n zeigen';
  }

  @override
  String get improveTurn => 'Um eine Vierteldrehung drehen';

  @override
  String get improveLeaveOut => 'Diese Seite weglassen';

  @override
  String get improveAllPages => 'Wieder alle Seiten';

  @override
  String get improveSteps => 'Verbessern';

  @override
  String get improveCorners => 'Blatt finden und Perspektive entzerren (Fotos von Papier)';

  @override
  String get improveDeskew => 'Gerade richten (schief gescannte Seiten)';

  @override
  String get improveColour => 'Farben';

  @override
  String get improveColourKeep => 'Wie sie sind';

  @override
  String get improveColourGrey => 'Graustufen';

  @override
  String get improveColourBlackWhite => 'Schwarz-Weiß';

  @override
  String get improveCrop => 'Abschneiden';

  @override
  String get improveCropLeft => 'Links';

  @override
  String get improveCropTop => 'Oben';

  @override
  String get improveCropRight => 'Rechts';

  @override
  String get improveCropBottom => 'Unten';

  @override
  String get improveSave => 'Als neue Version speichern';

  @override
  String get improvePreview => 'Vorschau';

  @override
  String get docPages => 'Seiten';

  @override
  String get docHidePages => 'Seiten ausblenden';

  @override
  String get combineChoose => 'Zusammenfügen …';

  @override
  String combineDo(Object n) {
    return '$n zu einem zusammenfügen';
  }

  @override
  String get combineHint =>
      'Wähle die Dokumente, deren Seiten ein Dokument ergeben, in der Reihenfolge der Liste. Das erste bekommt sie als neueste Version; die anderen kommen in den Papierkorb.';

  @override
  String combinePick(Object title) {
    return '$title wählen';
  }

  @override
  String combineDone(Object title) {
    return 'Zusammengefügt zu „$title“';
  }

  @override
  String get spaceExport => 'Exportieren';

  @override
  String get spaceExportHint =>
      'Diesen Space als ZIP herunterladen: jedes Dokument mit seinen Versionen, dem gelesenen Text, dem Stand als JSON und den Ereignissen – ohne aktujo lesbar, nicht verschlüsselt.';

  @override
  String get importTitle => 'Export wieder einlesen';

  @override
  String get importHint =>
      'Ein ZIP, das aktujo exportiert hat, wird ein neuer Space: seine Arten, Dokumente mit ihren Versionen, Titeln, bestätigten Feldern, Labels und dem Papierkorb. Seine Geschichte beginnt heute; der Text wird neu gelesen.';

  @override
  String get importFile => 'Das exportierte ZIP';

  @override
  String get importName => 'Name des neuen Space (freiwillig)';

  @override
  String get importStart => 'Einlesen';

  @override
  String importDone(Object documents, Object kinds) {
    return 'Eingelesen: $documents Dokumente, $kinds Arten.';
  }

  @override
  String importMissing(Object n) {
    return '$n Versionen waren nicht im Export.';
  }

  @override
  String importSkipped(Object what) {
    return 'Nicht übernommen: $what';
  }

  @override
  String get watchDeepOption => 'Auch in seine Unterordner sehen';

  @override
  String get watchDeep => 'mit Unterordnern';

  @override
  String get watchFlat => 'ohne Unterordner';

  @override
  String get watchToDeep => 'Mit Unterordnern';

  @override
  String get watchToFlat => 'Ohne Unterordner';

  @override
  String get docFolders => 'Ordner';

  @override
  String get docFileInto => 'Ordner, in den es kommt (wird angelegt, wenn es ihn nicht gibt)';

  @override
  String get docOwner => 'Gehört';

  @override
  String get docOwnerSpace => 'dem Space';

  @override
  String get docOwnerYou => 'dir';

  @override
  String get docPrivate => 'Privat – niemand sonst sieht es';

  @override
  String get docLockReason => 'Warum es gesperrt wird';

  @override
  String docLockedBecause(Object reason) {
    return 'Gesperrt: $reason';
  }

  @override
  String get filterFolders => 'Ordner';

  @override
  String get docAccess => 'Wer es sieht';

  @override
  String get docAudience => 'Gezeigt';

  @override
  String get docToSpace => 'dem Space geben';

  @override
  String get docToMe => 'mir geben';

  @override
  String docUnfile(Object folder) {
    return 'Aus $folder herausnehmen';
  }

  @override
  String get docLocks => 'Sperren';

  @override
  String get docLock => 'Sperren';

  @override
  String get docUnlock => 'entsperren';

  @override
  String docByRule(Object rule) {
    return 'durch die Regel $rule';
  }

  @override
  String get docLockedShort => 'gesperrt';

  @override
  String get docPrivateShort => 'privat';

  @override
  String get docPurge => 'Endgültig löschen';

  @override
  String docPurgeConfirm(Object title) {
    return '„$title“ endgültig löschen – auf allen Geräten, mit allen Versionen? Das lässt sich nicht rückgängig machen.';
  }

  @override
  String get linkTitle => 'Gast-Links';

  @override
  String get linkHint =>
      'Ein Gast-Link zeigt dieses Dokument jemandem außerhalb des Space – dort, wo ein Server des Space Gast-Links ausliefert (aktujo serve --guests).';

  @override
  String linkMade(Object path) {
    return 'Angelegt: $path';
  }

  @override
  String get linkMake => 'Link anlegen';

  @override
  String get linkCurrent => 'immer die aktuelle Fassung';

  @override
  String get linkExactly => 'genau diese Fassung';

  @override
  String get linkExpires => 'Bis';

  @override
  String linkUntil(Object day) {
    return 'bis $day';
  }

  @override
  String get linkPassword => 'Passwort';

  @override
  String get linkDownload => 'darf herunterladen';

  @override
  String get linkRevoke => 'widerrufen';

  @override
  String linkRefused(Object rule) {
    return 'Nicht angelegt: $rule.';
  }

  @override
  String get linkRuleAllowed => 'Gast-Links sind hier abgeschaltet';

  @override
  String get linkRuleExpiry => 'ein Gast-Link braucht einen letzten Tag';

  @override
  String get linkRuleDays => 'ein Gast-Link darf nicht so lange gelten';

  @override
  String get linkRulePassword => 'ein Gast-Link braucht ein Passwort';

  @override
  String get linkRuleDownload => 'Gast-Links dürfen das Herunterladen nicht erlauben';

  @override
  String get linkByOperator => 'So ist es für den ganzen Server festgelegt.';

  @override
  String get linkByTenant => 'So ist es für die Organisation festgelegt.';

  @override
  String get linkByPlace => 'So ist es für diesen Space festgelegt.';

  @override
  String linkAtMost(Object days) {
    return 'Ein Gast-Link gilt höchstens $days Tage.';
  }

  @override
  String linkClosedBy(Object rule) {
    return 'geschlossen: $rule';
  }

  @override
  String get linkEnded => 'abgelaufen';

  @override
  String linkEndsEarlier(Object day) {
    return 'durch eine Regel nur bis $day';
  }

  @override
  String get linkNoDownload => 'durch eine Regel zurzeit ohne Herunterladen';

  @override
  String get linkInBin => 'im Papierkorb: zeigt nichts';

  @override
  String get linkAllHint => 'Alle Gast-Links dieses Space zu dem, was du sehen kannst, die neuesten zuerst.';

  @override
  String get linkNone => 'Es gibt keine Gast-Links.';

  @override
  String linkClosedOnly(Object n) {
    return 'nur die, die sich zurzeit nicht öffnen lassen ($n)';
  }

  @override
  String get guestNotShown => 'Diese Datei lässt sich hier nicht anzeigen';

  @override
  String get guestNotShownWhy =>
      'Dieser Link erlaubt nur das Ansehen, und ansehen lassen sich hier nur PDF-Dateien und Bilder (PNG, JPEG, WebP, GIF). Für andere Dateien braucht es einen Link, der das Herunterladen erlaubt – von der Person, die diesen Link geschickt hat.';

  @override
  String get guestNotGiven => 'Manche Dateien gibt es hier nicht. Frag danach, wer dir den Link gegeben hat.';

  @override
  String get guestOthersDownloaded => 'Andere Dateien als PDF-Dateien und Bilder werden hier heruntergeladen.';

  @override
  String get guestOthersShown =>
      'Andere Dateien als PDF-Dateien und Bilder erscheinen so, wie sie sind. Eine solche Datei kann von Dritten stammen, wie eine bekannte Seite aussehen und deinen Browser mit fremden Servern verbinden. Gib darin nichts ein.';

  @override
  String get accessYou => 'Du in diesem Space';

  @override
  String accessRights(Object rights) {
    return 'Du darfst: $rights';
  }

  @override
  String get accessMyName => 'Dein Name für die anderen (löschbar)';

  @override
  String get accessRoles => 'Rollen';

  @override
  String get accessRole => 'Rolle';

  @override
  String get accessDefineRoles => 'Rollen festlegen';

  @override
  String get accessRoleId => 'Kennung (a-z, 0-9, -)';

  @override
  String get accessRoleName => 'Name';

  @override
  String get accessSettings => 'Einstellungen des Space';

  @override
  String get accessOwners => 'Neue Dokumente gehören';

  @override
  String get accessOwnersAdder => 'dem, der sie hinzufügt (er kann sie dem Space geben)';

  @override
  String get accessOwnersOffered => 'dem Space (wer sie hinzufügt, kann sie behalten)';

  @override
  String get accessOwnersSpace => 'immer dem Space';

  @override
  String get accessPrivateDocuments => 'Personen dürfen private Dokumente haben';

  @override
  String get accessNewRevisions => 'Ein gesperrtes Dokument darf neue Fassungen bekommen';

  @override
  String get accessGroups => 'Gruppen';

  @override
  String get accessGroupName => 'Name der Gruppe';

  @override
  String get accessListed => 'für alle sichtbar';

  @override
  String get accessMakeGroup => 'Gruppe anlegen';

  @override
  String get accessConflicts => 'Abgelehnte Änderungen';

  @override
  String get rulesTitle => 'Sperren nach Zeit';

  @override
  String get rulesHint =>
      'Dokumente werden einige Tage nach einem Datum gesperrt – von einem Gerät, das sperren darf, wenn es synchronisiert.';

  @override
  String get rulesAll => 'alle Dokumente';

  @override
  String get rulesInFolder => 'Dokumente in einem Ordner';

  @override
  String get rulesScope => 'Welche Dokumente';

  @override
  String get rulesDays => 'Nach Tagen';

  @override
  String rulesAfter(Object days) {
    return 'nach $days Tagen ab';
  }

  @override
  String get rulesFrom => 'Ab';

  @override
  String get rulesFromAdded => 'dem Hinzufügen';

  @override
  String get rulesFromField => 'einem Datumsfeld';

  @override
  String rulesDue(Object n) {
    return '$n heute fällig';
  }

  @override
  String get rulesApply => 'Jetzt anwenden';

  @override
  String rulesApplied(Object locked, Object binned) {
    return '$locked gesperrt, $binned in den Papierkorb';
  }

  @override
  String syncEraseConfirm(Object name) {
    return 'Hat $name darum gebeten, vergessen zu werden? OK löscht die eigenen Dokumente endgültig (gesperrte bleiben beim Space) und den Namen; Abbrechen gibt die Dokumente dem Space.';
  }

  @override
  String get rightRead => 'lesen';

  @override
  String get rightWrite => 'schreiben';

  @override
  String get rightMembers => 'Mitglieder verwalten';

  @override
  String get rightRoles => 'Rollen vergeben';

  @override
  String get rightGroups => 'Gruppen verwalten';

  @override
  String get rightShare => 'teilen';

  @override
  String get rightLink => 'Gast-Links anlegen';

  @override
  String get rightLock => 'sperren';

  @override
  String get rightUnlock => 'entsperren';

  @override
  String get rightPurge => 'endgültig löschen';

  @override
  String get rightAct => 'für andere schreiben (nur Server)';

  @override
  String get accountTitle => 'Konto';

  @override
  String get accountHint =>
      'Name, Passwort und Sitzungen – und für Administratoren die Konten der Organisation – werden auf einer eigenen Seite verwaltet.';

  @override
  String get accountElsewhere => 'Dein Konto wird dort verwaltet, wo du dich anmeldest, nicht hier.';

  @override
  String get accountOpen => 'Öffnen';

  @override
  String get accountSignOut => 'Abmelden';

  @override
  String get accountAskToBeAdded => 'Oder bitte einen Admin eines Space, dich hinzuzufügen.';

  @override
  String get accountNoSpaces => 'Du bist noch in keinem Space. Bitte einen Admin eines Space, dich hinzuzufügen.';

  @override
  String get accountSharing => 'Personen und Rechte';

  @override
  String get accountReadOnly => 'Du darfst in diesem Space nur lesen.';

  @override
  String get accountYou => 'du';

  @override
  String get accountAdd => 'Hinzufügen';

  @override
  String get accountAddHint =>
      'Mit der Adresse, mit der sich das Konto anmeldet. Es ist ein Konto deiner Organisation. Melden sich alle mit einem Konto von woanders an, muss es schon einmal hier gewesen sein.';

  @override
  String get accountAddress => 'Adresse des Kontos';

  @override
  String accountRemoveConfirm(Object name) {
    return '$name aus diesem Space entfernen? Was davon sonst niemand sieht, wird endgültig gelöscht.';
  }

  @override
  String accountLinkMade(Object path) {
    return 'Der Link zum Weitergeben: $path';
  }

  @override
  String get accountLinkHint => 'Für Leute ohne Konto. Wer den Link hat, sieht, was er zeigt – bis er widerrufen wird.';

  @override
  String get firstSpace => 'Gib deinem ersten Space einen Namen – etwa ein privates Archiv. Weitere können folgen.';

  @override
  String get documents => 'Dokumente';

  @override
  String get bin => 'Papierkorb';

  @override
  String get noDocuments => 'Noch keine Dokumente. Füge PDFs oder Bilder hinzu.';

  @override
  String get waiting => 'wartet aufs Lesen';

  @override
  String get reading => 'wird gelesen';

  @override
  String get failed => 'konnte nicht gelesen werden';

  @override
  String get text => 'Text';

  @override
  String get failedHint =>
      'Dieses Dokument konnte nicht gelesen werden; die Suche findet seinen Text deshalb nicht. Die Datei ist vielleicht beschädigt oder braucht mehr, als dieses Gerät ihr gibt.';

  @override
  String get skippedHint =>
      'Der Text dieses Dokuments soll nicht gelesen werden; die Suche findet es über Titel, Art und Felder.';

  @override
  String get noText => 'Dieses Dokument hat keinen Text, der sich hier lesen lässt.';

  @override
  String get toBin => 'In den Papierkorb';

  @override
  String get fromBin => 'Aus dem Papierkorb';

  @override
  String get syncHint =>
      'Halte diesen Space mit deinen anderen Geräten gleich – und teile ihn mit anderen Menschen – über ein Relay: ein kernoid, das du selbst betreibst oder jemand, dem du vertraust. Alles ist Ende-zu-Ende verschlüsselt: Das Relay sieht nichts.';

  @override
  String get deviceNameHint => 'Die anderen Mitglieder sehen ihn – etwa „Laptop“ oder „Annas Telefon“.';

  @override
  String get recoveryCodeHint =>
      'Schreib ihn auf und bewahre ihn auf Papier auf. Er wird nur jetzt gezeigt. Ohne ihn und ohne ein Gerät dieses Space ist der Space verloren.';

  @override
  String syncedAt(String time) {
    return 'Synchronisiert $time';
  }

  @override
  String get notSynced => 'Seit dem Start der App nicht synchronisiert.';

  @override
  String get waitingToBeAdded => 'Wartet darauf, von einem Gerät hinzugefügt zu werden, das diesen Space verwaltet.';

  @override
  String get recover => 'Space zurückholen';

  @override
  String get recoverHint => 'Mit seinem Wiederherstellungscode, wenn kein Gerät davon übrig ist.';

  @override
  String get spaceId => 'Identität des Space';

  @override
  String suggestedKind(String kind) {
    return 'Vorgeschlagen: $kind';
  }

  @override
  String get confirmSuggestions => 'Vorschläge bestätigen';

  @override
  String get noValue => '–';

  @override
  String get hintDate => 'JJJJ-MM-TT';

  @override
  String get hintMoney => '12,50 EUR';

  @override
  String get hintNumber => '12,5';

  @override
  String get hintFlag => 'ja oder nein';

  @override
  String get kindsIntro =>
      'Die Arten von Dokumenten dieses Space – ihre Felder und die Wörter, die für sie sprechen. aktujo bringt keine mit: Leg eigene an oder übernimm eine Vorlage aus einem Katalog.';

  @override
  String get noKinds => 'Noch keine Arten. Leg eine an oder übernimm eine Vorlage aus einem Katalog.';

  @override
  String get addKind => 'Art anlegen';

  @override
  String kindFromTemplate(String template, String source) {
    return 'Aus der Vorlage $template von $source';
  }

  @override
  String get kindFromFile => 'Aus einer als Datei eingelesenen Vorlage';

  @override
  String get kindChangedHere => 'seitdem hier geändert';

  @override
  String get kindName => 'Name der Art';

  @override
  String removeKindConfirm(String name) {
    return 'Die Art $name entfernen? Dokumente behalten sie als ihre Art.';
  }

  @override
  String get addField => 'Feld hinzufügen';

  @override
  String get fieldName => 'Name des Felds';

  @override
  String get fieldTypeText => 'Text';

  @override
  String get fieldTypeDate => 'Datum';

  @override
  String get fieldTypeMoney => 'Betrag';

  @override
  String get fieldTypeNumber => 'Zahl';

  @override
  String get fieldTypeFlag => 'ja / nein';

  @override
  String get words => 'Wörter';

  @override
  String get wordsHint => 'Wörter in einem Dokument, die für diese Art sprechen; ab 6 wird eine Art vorgeschlagen.';

  @override
  String get addWord => 'Wort hinzufügen';

  @override
  String get word => 'Wort';

  @override
  String get weight => 'Gewicht';

  @override
  String get importKinds => 'Datei mit Arten importieren';

  @override
  String imported(int n) {
    return '$n Arten geändert';
  }

  @override
  String get catalog => 'Katalog';

  @override
  String get catalogIntro =>
      'Vorlagen von Arten aus den Katalogen, die du nutzt – jetzt gelesen. Wer eine übernimmt, bekommt ihre Arten; geänderte Arten behalten deine Änderungen.';

  @override
  String get standingTaken => 'übernommen';

  @override
  String get standingUpdate => 'Update verfügbar';

  @override
  String get update => 'Aktualisieren';

  @override
  String get plan => 'Was passiert';

  @override
  String get stepNew => 'hinzugefügt';

  @override
  String get stepSame => 'unverändert';

  @override
  String get stepReplace => 'ersetzt';

  @override
  String get stepMerge => 'zusammengeführt, deine Änderungen bleiben';

  @override
  String get stepGone => 'nicht mehr in der Vorlage – bleibt';

  @override
  String keptHere(String items) {
    return 'wie hier behalten: $items';
  }

  @override
  String get sources => 'Quellen';

  @override
  String get sourcesIntro => 'Kataloge, aus denen dieses Gerät Vorlagen liest. Der offizielle lässt sich ausschalten.';

  @override
  String get addSource => 'Quelle hinzufügen';

  @override
  String get sourceAddress => 'Adresse (https://…)';

  @override
  String get scan => 'Scannen';

  @override
  String get scanHint =>
      'Fotografiere die Seiten – oder wähle Bilder – und aktujo macht ein PDF daraus: das Blatt gefunden, gerade gerückt, beschnitten, auf Wunsch schwarzweiß.';

  @override
  String get takePhoto => 'Foto aufnehmen';

  @override
  String get chooseImages => 'Bilder wählen';

  @override
  String get noPages => 'Noch keine Seiten.';

  @override
  String page(int n) {
    return 'Seite $n';
  }

  @override
  String get turn => 'Drehen';

  @override
  String get moveUp => 'Hoch';

  @override
  String get moveDown => 'Runter';

  @override
  String get corners => 'Ecken';

  @override
  String get cornersHint => 'Ziehe jede Ecke auf eine Ecke des Blatts.';

  @override
  String get wholePhoto => 'Ganzes Foto';

  @override
  String get trim => 'Ränder beschneiden';

  @override
  String get saveScan => 'Als Dokument speichern';

  @override
  String exported(int n) {
    return 'Exportiert: $n Dokumente.';
  }

  @override
  String exportedMissing(int n) {
    return '$n Versionen sind noch nicht auf diesem Gerät und fehlen.';
  }

  @override
  String get more => 'Mehr';

  @override
  String get spacesShow => 'Spaces und Ordner';

  @override
  String get folderRename => 'Ordner umbenennen';

  @override
  String get folderRemove => 'Ordner entfernen';

  @override
  String get folderName => 'Name des Ordners';

  @override
  String folderRemoveConfirm(String name) {
    return 'Den Ordner $name entfernen? Seine Dokumente bleiben im Space.';
  }

  @override
  String get searchTooMuch => 'Zu viele Wörter auf einmal gesucht.';

  @override
  String get onlyReads => 'Liest nur';

  @override
  String get you => 'du';

  @override
  String get inviteFor => 'Für wen ist sie?';

  @override
  String personRemove(String name) {
    return '$name entfernen';
  }

  @override
  String personDocuments(String name) {
    return '$name bekommt nichts mehr, was danach geschrieben wird. Was geschieht mit den Dokumenten, die $name gehören?';
  }

  @override
  String get leavingSpace => 'Sie bleiben beim Space';

  @override
  String get leavingYou => 'Sie gehen an dich';

  @override
  String leavingTo(String name) {
    return 'Sie gehen an $name';
  }

  @override
  String get leavingErase => 'Diese Person vergessen: endgültig löschen, auch den Namen';

  @override
  String get leavingEraseHint => 'Gesperrte Dokumente bleiben beim Space. Das lässt sich nicht rückgängig machen.';

  @override
  String get deviceRemove => 'Gerät entfernen';

  @override
  String get aPerson => 'eine Person ohne Namen';

  @override
  String get aDevice => 'ein Gerät ohne Namen';

  @override
  String trimmed(int percent) {
    return '$percent %';
  }
}
