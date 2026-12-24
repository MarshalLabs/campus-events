import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../events/domain/event.dart';
import '../domain/organizer.dart';

final organizerRepositoryProvider = Provider<OrganizerRepository>((_) => throw UnimplementedError());
final clubEventsProvider = FutureProvider.autoDispose.family<List<Event>, String>((ref, id) => ref.watch(organizerRepositoryProvider).clubEvents(id));
final rosterProvider = FutureProvider.autoDispose.family<List<Attendee>, String>((ref, id) => ref.watch(organizerRepositoryProvider).roster(id));

typedef PdfBuilder = Future<Uint8List> Function(Event event, List<Attendee> rows);
final attendancePdfProvider = Provider<PdfBuilder>((_) => throw UnimplementedError());

/// Hands a finished file to the phone's print or share sheet.
abstract interface class FileOutput {
  Future<void> shareCsv(String name, String content);
  Future<void> printPdf(String name, Uint8List bytes);
}

final fileOutputProvider = Provider<FileOutput>((_) => throw UnimplementedError());
