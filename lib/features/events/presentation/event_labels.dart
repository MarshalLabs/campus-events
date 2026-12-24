
import '../../../core/widgets/ui.dart';
import '../../../l10n/l10n.dart';
import '../domain/event.dart';

String eventTypeLabel(L10n l, EventType t) => switch (t) {
      EventType.workshop => l.typeWorkshop, EventType.lecture => l.typeLecture, EventType.competition => l.typeCompetition, EventType.volunteering => l.typeVolunteering,
      EventType.exhibition => l.typeExhibition, EventType.sports => l.typeSports, EventType.cultural => l.typeCultural, EventType.other => l.typeOther,
    };

StatusTag? markTag(L10n l, EventMark? m) => switch (m) {
      null => null, EventMark.cancelled => StatusTag(l.statusCancelled, tone: Tone.danger), EventMark.live => StatusTag(l.happeningNow, tone: Tone.accent),
      EventMark.checkedIn => StatusTag(l.checkedInStatus, tone: Tone.success), EventMark.waitlisted => StatusTag(l.waitlisted, tone: Tone.warning),
      EventMark.full => StatusTag(l.full, tone: Tone.warning), EventMark.registered => StatusTag(l.registered, tone: Tone.success),
    };

StatusTag statusTag(L10n l, EventStatus s) => switch (s) {
      EventStatus.draft => StatusTag(l.statusDraft), EventStatus.pending => StatusTag(l.statusPending, tone: Tone.warning),
      EventStatus.published => StatusTag(l.statusPublished, tone: Tone.success), EventStatus.completed => StatusTag(l.statusCompleted),
      EventStatus.rejected => StatusTag(l.statusRejected, tone: Tone.danger), EventStatus.cancelled => StatusTag(l.statusCancelled, tone: Tone.danger),
    };
