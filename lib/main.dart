import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/notification/notification_providers.dart';
import 'features/obligations/presentation/providers/obligation_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final container = ProviderContainer();
  try {
    final service = container.read(notificationServiceProvider);
    await service.initialize();
    await service.requestPermissions();
    await container.read(refreshRecurringObligationsProvider)();
    unawaited(container.read(reminderCoordinatorProvider).syncAll());
  } catch (_) {
    // Notifikasi gagal dipersiapkan; aplikasi tetap berjalan normal.
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const InfoSakuApp(),
    ),
  );
}