// SPDX-License-Identifier: MIT
import 'package:kernoid_shell/kernoid_shell.dart';

import 'archive_feature.dart';

/// aktujo's app: kernoid's shell, its one native library aktujo's (rust/, kernoid RFC 0011, 4).
Future<void> main() => runKernoidApp(features: const [ArchiveFeature()], library: 'aktujo_bridge');
