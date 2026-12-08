import 'package:flutter_test/flutter_test.dart';
import 'package:ottawa_app/ottawa_rules.dart';

void main() {
  const y = Answer.oui, n = Answer.non, u = Answer.nonEvalue;
  test(
    'Quatre pas : les deux incapacités sont requises, inconnues distinctes',
    () {
      expect(walkingCriterion(y, y), y);
      expect(walkingCriterion(y, n), n);
      expect(walkingCriterion(n, y), n);
      expect(walkingCriterion(n, n), n);
      expect(walkingCriterion(y, u), u);
      expect(walkingCriterion(u, y), u);
      expect(walkingCriterion(y, null), isNull);
      expect(walkingCriterion(n, null), n);
      expect(walkingCriterion(u, n), n);
      expect(walkingCriterion(null, n), n);
    },
  );
  test(
    'Genou: chacun des cinq critères suffit; aucun critère donne négatif',
    () {
      for (var i = 0; i < 5; i++) {
        final set = List.filled(5, n)..[i] = y;
        expect(evaluate(Zone.genou, y, n, set), Outcome.positif);
      }
      expect(evaluate(Zone.genou, y, n, [n, n, n, n, n]), Outcome.negatif);
    },
  );
  for (final zone in [Zone.cheville, Zone.pied]) {
    test(
      '${zone.label}: la localisation est nécessaire et chaque signe compte',
      () {
        for (var i = 1; i < 4; i++) {
          final set = List.filled(4, n)..[i] = y;
          expect(evaluate(zone, y, n, set), Outcome.negatif);
          set[0] = y;
          expect(evaluate(zone, y, n, set), Outcome.positif);
        }
        expect(evaluate(zone, y, n, [y, n, n, n]), Outcome.negatif);
      },
    );
  }
  test(
    'Examen incomplet, hors cadre et priorité clinique ne deviennent pas négatifs',
    () {
      final no = [n, n, n, n];
      expect(evaluate(Zone.cheville, null, n, no), Outcome.examenIncomplet);
      expect(
        evaluate(Zone.cheville, y, n, [y, n, null, u]),
        Outcome.examenIncomplet,
      );
      expect(evaluate(Zone.cheville, y, u, no), Outcome.examenIncomplet);
      expect(evaluate(Zone.pied, n, n, no), Outcome.horsCadre);
      expect(evaluate(Zone.pied, n, y, no), Outcome.avisPrioritaire);
      expect(evaluate(Zone.pied, n, null, no), Outcome.examenIncomplet);
      expect(
        evaluate(Zone.pied, y, n, [null, y, y, y]),
        Outcome.examenIncomplet,
      );
    },
  );
  test('352 combinaisons binaires et partielles', () {
    var count = 0;
    for (final zone in Zone.values) {
      final length = items[zone]!.length;
      for (var mask = 0; mask < 1 << length; mask++) {
        final answers = List.generate(
          length,
          (i) => (mask & (1 << i)) != 0 ? Answer.oui : Answer.non,
        );
        final expected = zone == Zone.genou
            ? mask != 0
            : (mask & 1) != 0 && mask > 1;
        final actual = evaluate(zone, Answer.oui, Answer.non, answers);
        if (actual != (expected ? Outcome.positif : Outcome.negatif)) {
          throw StateError('${zone.label} masque $mask : $actual');
        }
        count++;
        for (var j = 0; j < length; j++) {
          final withUnknown = [...answers]..[j] = Answer.nonEvalue;
          final ifYes = evaluate(zone, y, n, [...answers]..[j] = y);
          final ifNo = evaluate(zone, y, n, [...answers]..[j] = n);
          final partial = evaluate(zone, y, n, withUnknown);
          final locationUnknown = zone != Zone.genou && j == 0;
          expect(
            partial,
            !locationUnknown && ifYes == ifNo ? ifYes : Outcome.examenIncomplet,
          );
          count++;
        }
      }
    }
    expect(count, 352);
  });
}
