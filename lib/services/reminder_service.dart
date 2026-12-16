import 'reminder_service_contract.dart';
import 'reminder_service_stub.dart'
    if (dart.library.io) 'reminder_service_native.dart'
    as platform;

export 'reminder_service_contract.dart';

/// The reminder service for whichever platform the app is compiled for.
final ReminderService reminderService = platform
    .createPlatformReminderService();
