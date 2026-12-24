import '../../../l10n/l10n.dart';
import '../domain/external_event.dart';

String externalTypeLabel(L10n l, ExternalType t) => switch (t) {
      ExternalType.competition => l.typeCompetition, ExternalType.hackathon => l.typeHackathon, ExternalType.workshop => l.typeWorkshop, ExternalType.conference => l.typeConference,
    };

String fieldLabel(L10n l, ExternalField f) => switch (f) {
      ExternalField.technology => l.fieldTechnology, ExternalField.engineering => l.fieldEngineering, ExternalField.business => l.fieldBusiness,
      ExternalField.design => l.fieldDesign, ExternalField.science => l.fieldScience, ExternalField.health => l.fieldHealth,
      ExternalField.humanities => l.fieldHumanities, ExternalField.law => l.fieldLaw, ExternalField.other => l.typeOther,
    };

/// JOD without needless zeros.
String feeLabel(L10n l, double fee) => fee == 0 ? l.free : l.feeJod(fee == fee.roundToDouble() ? '${fee.round()}' : fee.toStringAsFixed(2));
