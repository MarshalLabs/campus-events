@Tags(['shots'])
library;

import 'dart:io';
import 'package:campus_events/features/organizer/data/attendance_pdf.dart';
import 'package:campus_events/features/organizer/domain/organizer.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support/fakes.dart';

/// Writes a sample list to look at: docs/screens/attendance.pdf
void main() => testWidgets('attendance list', (t) async {
      final w = World();
      final e = w.events.first;
      await t.runAsync(() async {
        final names = ['سارة طالبة تجريبية', 'ليان تجريبي', 'محمد عبد الله لا يوجد', 'Test Student', 'آلاء أبو تجربة'];
        final rows = [for (var i = 0; i < 45; i++) Attendee(userId: '$i', name: names[i % 5], studentNumber: '${900000100 + i}', status: 'registered', checkedInAt: e.startsAt.add(Duration(minutes: i)))];
        File('docs/screens/attendance.pdf').writeAsBytesSync(await buildAttendancePdf(e, rows));
      });
    });
