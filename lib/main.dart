import 'package:flutter/material.dart';

import 'app.dart';
import 'app_state.dart';
import 'engine.dart';
import 'store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState(engine: createEngine(), store: Store());
  runApp(SitrApp(state: state));
  state.bootstrap();
}
