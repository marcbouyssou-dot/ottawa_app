import 'ottawa_rules.dart';

/// Instantané en mémoire, indépendant des écrans Flutter et du PDF.
/// Ne contient ni mécanisme réseau, ni stockage, ni identifiant serveur.
final class OttawaReport {
  OttawaReport({
    required this.zone,
    required this.side,
    required this.scope,
    required this.alert,
    required this.walkAtInjury,
    required this.walkAtExam,
    required List<Answer?> answers,
    required this.patient,
    required this.kine,
    required this.doctor,
    required this.diagnosis,
    required this.notes,
    required this.date,
  }) : answers = List.unmodifiable(answers);

  final Zone zone;
  final String side, patient, kine, doctor, diagnosis, notes;
  final Answer? scope, alert, walkAtInjury, walkAtExam;
  final List<Answer?> answers;
  final DateTime date;

  Outcome get outcome => evaluate(zone, scope, alert, answers);
}
