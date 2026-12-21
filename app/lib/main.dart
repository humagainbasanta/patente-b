import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/patente_app.dart';

export 'app/patente_app.dart' show PatenteItalianoApp;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: PatenteItalianoApp()));
}
