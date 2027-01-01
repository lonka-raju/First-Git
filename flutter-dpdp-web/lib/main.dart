import 'package:flutter/semantics.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SemanticsBinding.instance.ensureSemantics();
  final store = AppStore();
  await store.load();
  runApp(DpdpApp(store: store));
}
