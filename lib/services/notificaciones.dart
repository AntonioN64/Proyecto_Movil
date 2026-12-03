import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/tarea.dart';

// Recordatorios de las tareas
class Notificaciones {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  static Future<void> iniciar() async {
    try {
      tz.initializeTimeZones();
      final zona = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zona.identifier));

      const ajustes = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      );
      await _plugin.initialize(settings: ajustes);

      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('No se pudieron iniciar las notificaciones: $e');
    }
  }

  static Future<void> programar(Tarea tarea) async {
    if (tarea.id == null) return;
    await cancelar(tarea.id!);

    if (tarea.recordatorio == 0 || tarea.completada) return;

    final cuando = tarea.fecha.subtract(Duration(minutes: tarea.recordatorio));
    if (cuando.isBefore(DateTime.now())) return;

    try {
      await _plugin.zonedSchedule(
        id: tarea.id!,
        title: 'Entrega próxima: ${tarea.titulo}',
        body: '${tarea.materiaNombre ?? 'Tarea'} - se entrega pronto',
        scheduledDate: tz.TZDateTime.from(cuando, tz.local),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'recordatorios',
            'Recordatorios de tareas',
            channelDescription: 'Avisos antes de la fecha de entrega',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('No se pudo programar el recordatorio: $e');
    }
  }

  static Future<void> cancelar(int id) async {
    try {
      await _plugin.cancel(id: id);
    } catch (e) {
      debugPrint('No se pudo cancelar el recordatorio: $e');
    }
  }
}
