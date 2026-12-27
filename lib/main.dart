import 'package:flutter/material.dart';

import 'app.dart';
import 'data/store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await TaskStore.load();
  runApp(TasksApp(store: store));
}
