import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/ui.dart';
import '../../../l10n/l10n.dart';
import '../domain/event.dart';

String eventTypeLabel(L10n l, EventType t) => switch (t) {
      EventType.workshop => l.typeWorkshop, EventType.lecture => l.typeLecture, EventType.competition => l.typeCompetition, EventType.volunteering => l.typeVolunteering,
      EventType.exhibition => l.typeExhibition, EventType.sports => l.typeSports, EventType.cultural => l.typeCultural, EventType.other => l.typeOther,
    };

StatusTag statusTag(L10n l, EventStatus s) => switch (s) {
      EventStatus.draft => StatusTag(l.statusDraft, icon: Icons.edit_outlined),
      EventStatus.pending => StatusTag(l.statusPending, icon: Icons.hourglass_empty_rounded, tone: Tone.warning),
      EventStatus.published => StatusTag(l.statusPublished, icon: Icons.check_circle_outline_rounded, tone: Tone.success),
      EventStatus.completed => StatusTag(l.statusCompleted, icon: Icons.done_all_rounded),
      EventStatus.rejected => StatusTag(l.statusRejected, icon: Icons.block_rounded, tone: Tone.danger),
      EventStatus.cancelled => StatusTag(l.statusCancelled, icon: Icons.cancel_outlined, tone: Tone.danger),
    };
