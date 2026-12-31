import 'package:flutter/widgets.dart';

import 'app.dart';
import 'services/app_controller.dart';
import 'services/reminders.dart';
import 'services/storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  late final AppController controller;
  controller = AppController(
    storage: await Storage.open(),
    reminders: LocalReminders(onMarkDone: (id) => controller.markDoneToday(id)),
  );
  runApp(TeachHopeApp(controller: controller));
  await controller.load();
}
