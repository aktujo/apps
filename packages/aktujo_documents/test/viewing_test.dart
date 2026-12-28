// SPDX-License-Identifier: MIT
import 'dart:convert';

import 'package:aktujo_documents/src/viewing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the name of a version becomes one of a file in the folder it is written to', () {
    expect(safeFileName('Lease 2026.pdf'), 'Lease 2026.pdf');
    expect(safeFileName('Mietvertrag – Küche.pdf'), 'Mietvertrag – Küche.pdf');
    expect(safeFileName('../../Library/x.pdf'), '_.._Library_x.pdf');
    expect(safeFileName(r'..\..\x.pdf'), r'_.._x.pdf');
    expect(safeFileName('/etc/passwd'), '_etc_passwd');
    expect(safeFileName('x.exe:y.pdf'), 'x.exe_y.pdf');
    expect(safeFileName('x.pdf\u0000'), 'x.pdf_');
    expect(safeFileName('x\u202efdp.exe'), 'x_fdp.exe', reason: 'the ending is not hidden');
    expect(safeFileName('run.exe. .'), 'run.exe');
    expect(safeFileName('nul.pdf'), '_nul.pdf');
    for (final nothing in ['', '.', '..', ' . ']) {
      expect(safeFileName(nothing), 'document');
    }
  });

  test('a long name fits a file system and keeps its ending', () {
    final name = safeFileName('${'🗂' * 300}.pdf');
    expect(name, endsWith('.pdf'));
    expect(utf8.encode(name).length, lessThanOrEqualTo(255));
    expect(safeFileName('a.${'b' * 300}').length, 60);
  });
}
