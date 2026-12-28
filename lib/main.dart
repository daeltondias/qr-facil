import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/app_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(QrFacilApp(store: await AppStore.open()));
}
