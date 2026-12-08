import 'ottawa_rules.dart';

/// Instantané en mémoire partagé entre la synthèse, le presse-papiers et le PDF.
final class OttawaReport {
  OttawaReport({
    required this.zone,
    required this.side,
    required this.scope,
    required this.alert,
    required List<Answer?> answers,
    required this.walkAtInjury,
    required this.walkAtExam,
    required this.proposals,
    required this.prescription,
    required this.notes,
    required this.date,
  }) : answers = List.unmodifiable(answers);

  final Zone zone;
  final String side, prescription, notes;
  final ({String exams, String rehab, String equipment}) proposals;
  final Answer? scope, alert, walkAtInjury, walkAtExam;
  final List<Answer?> answers;
  final DateTime date;

  Outcome get outcome => evaluate(zone, scope, alert, answers);

  List<String> get findings {
    String label(Answer? value) => value?.label ?? 'Non renseigné';
    return [
      'Autre motif d’orientation ou d’imagerie : ${label(alert)}',
      'Conditions d’application remplies : ${label(scope)}',
      if (scope == Answer.oui && alert == Answer.non) ...[
        for (var index = 0; index < answers.length - 1; index++)
          '${items[zone]![index]} : ${label(answers[index])}',
        'Quatre pas impossibles juste après : ${label(walkAtInjury)}',
        'Quatre pas impossibles à l’examen : ${label(walkAtExam)}',
      ],
    ];
  }

  List<String> get sections => [
    'Recette · Données fictives uniquement',
    '${zone.label} · Côté ${side.toLowerCase()} · ${date.toLocal().toIso8601String().substring(0, 10)}',
    '${outcome.label}\n${recommendation(zone, outcome)}\n${outcome.detail}',
    if (clinicalFollowUp(zone, outcome) case final String followUp) followUp,
    findings.join('\n'),
    if (proposals.exams.isNotEmpty)
      'Examens complémentaires à discuter\n${proposals.exams}',
    if (proposals.rehab.isNotEmpty) 'Rééducation envisagée\n${proposals.rehab}',
    if (proposals.equipment.isNotEmpty)
      'Matériel médical envisagé\n${proposals.equipment}',
    if (prescription.isNotEmpty)
      'Prescription déclarée comme déjà établie par un professionnel habilité\n$prescription',
    if (notes.isNotEmpty) 'Observations\n$notes',
    'Compte rendu d’orientation · Document sans valeur d’ordonnance.',
  ];

  String get source => zone == Zone.genou ? hasKneeGuide : hasAnkleGuide;

  String get sourceTitle => zone == Zone.genou
      ? 'HAS · Imagerie du genou après traumatisme (2022)'
      : 'HAS · Critères d’Ottawa cheville et pied (2025)';

  String get plainText =>
      'Ottawa\n\n${sections.join('\n\n')}\n\n$sourceTitle\n$source';
}
