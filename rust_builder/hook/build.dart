// SPDX-License-Identifier: MIT
// Builds aktujo's native library into the app (KPR 0008, 21).
import 'package:kernoid_bridge/build.dart';

void main(List<String> args) => buildRustLibrary(args, crate: '../rust', library: 'aktujo_bridge');
