import 'package:kiosk_mode/kiosk_mode.dart';

class KioskHelper {
  static Future<void> enableKioskMode() async {
    try {
      await startKioskMode();
    } catch (e) {
      // ignore: avoid_print
      print('Kiosk mode failed: $e');
    }
  }

  static Future<void> disableKioskMode() async {
    try {
      await stopKioskMode();
    } catch (e) {
      // ignore: avoid_print
      print('Disable kiosk failed: $e');
    }
  }
}
