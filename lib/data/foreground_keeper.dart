import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import 'bulk_spells.dart';

/// Mantiene viva la app (servicio de Android en primer plano con una notificación)
/// mientras dura la descarga en lote, para que siga al salir de la app o apagar la
/// pantalla. La descarga sigue en el código de siempre (`BulkSpells`); el servicio
/// solo evita que Android la pause y muestra el progreso.
class ForegroundKeeper implements BulkKeepAlive {
  bool _ready = false;

  void _init() {
    if (_ready) return;
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'bulk_download',
        channelName: 'Downloads',
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(showNotification: false),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.nothing(),
        autoRunOnBoot: false,
        autoRunOnMyPackageReplaced: false,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
    _ready = true;
  }

  @override
  Future<void> start(String title, String text) async {
    try {
      _init();
      // Android 13+: la notificación necesita permiso. Si se niega, el servicio
      // funciona igual pero sin mostrarla.
      if (await FlutterForegroundTask.checkNotificationPermission() != NotificationPermission.granted) {
        await FlutterForegroundTask.requestNotificationPermission();
      }
      if (await FlutterForegroundTask.isRunningService) {
        await FlutterForegroundTask.updateService(notificationTitle: title, notificationText: text);
      } else {
        await FlutterForegroundTask.startService(
          serviceId: 300,
          serviceTypes: [ForegroundServiceTypes.dataSync],
          notificationTitle: title,
          notificationText: text,
        );
      }
    } catch (_) {
      // Sin servicio la descarga sigue igual mientras la app esté abierta.
    }
  }

  @override
  Future<void> update(String title, String text) async {
    try {
      if (await FlutterForegroundTask.isRunningService) {
        await FlutterForegroundTask.updateService(notificationTitle: title, notificationText: text);
      }
    } catch (_) {}
  }

  @override
  Future<void> stop() async {
    try {
      if (await FlutterForegroundTask.isRunningService) await FlutterForegroundTask.stopService();
    } catch (_) {}
  }
}
