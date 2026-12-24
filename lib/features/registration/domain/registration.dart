import '../../events/domain/event.dart';

enum RegistrationStatus { registered, waitlisted, cancelled }

/// An event the student joined, with what they did about it.
class MyEvent {
  const MyEvent({required this.event, required this.status, required this.attended});
  final Event event;
  final RegistrationStatus? status;
  final bool attended;
}

abstract interface class RegistrationRepository {
  Future<List<MyEvent>> mine();

  /// Registered or waitlisted, as decided by the server.
  Future<RegistrationStatus> register(String eventId, {bool external = false});
  Future<void> cancel(String eventId);
}
