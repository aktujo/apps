// SPDX-License-Identifier: MIT
import 'package:aktujo_documents/aktujo_documents.dart';
import 'package:kernoid_shell/kernoid_shell.dart';

import 'brand.dart';

/// aktujo's app: kernoid's shell with aktujo's documents, in aktujo's look; its one native library is aktujo's (rust/).
/// Nothing in it needs an account, so it offers no login.
Future<void> main() =>
    runKernoidApp(features: [DocumentsFeature()], library: 'aktujo_bridge', brand: aktujoBrand, offersLogin: false);
