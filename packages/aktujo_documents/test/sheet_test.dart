// SPDX-License-Identifier: MIT
import 'package:aktujo_documents/src/pages/corners_page.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('four corners make a sheet only within the photo, convex and in order', () {
    expect(isSheet(wholePhoto), isTrue);
    expect(isSheet([0.1, 0.1, 0.9, 0.2, 0.8, 0.9, 0.2, 0.8]), isTrue);
    expect(isSheet([0, 0, 1, 0, 1, 1]), isFalse, reason: 'three corners');
    expect(isSheet([0, 0, 1, 0, 1, 1.2, 0, 1]), isFalse, reason: 'outside the photo');
    expect(isSheet([1, 0, 0, 0, 1, 1, 0, 1]), isFalse, reason: 'crossed');
    expect(isSheet([0, 0, 1, 0, 0.1, 0.1, 0, 1]), isFalse, reason: 'dented');
  });
}
