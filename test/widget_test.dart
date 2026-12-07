import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ottawa_app/main.dart';
import 'package:ottawa_app/ottawa_rules.dart';
import 'package:ottawa_app/ottawa_ux.dart';

Future<void> tap(WidgetTester t, String label) async {
  final target = find.text(label).hitTestable();
  expect(target, findsOneWidget);
  await t.tap(target);
  await t.pumpAndSettle();
}

Future<void> answer(WidgetTester t, String key, String label) async {
  final target = find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.text(label),
  );
  expect(target, findsOneWidget);
  await t.ensureVisible(target);
  await t.pumpAndSettle();
  expect(target.hitTestable(), findsOneWidget);
  await t.tap(target);
  await t.pumpAndSettle();
}

Future<void> launch(WidgetTester t, {Size size = const Size(390, 780)}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  await t.pumpWidget(const OttawaApp());
  expect(find.text('Ouvrir Ottawa'), findsOneWidget);
  await t.pump(const Duration(seconds: 2));
  expect(find.text('Ouvrir Ottawa'), findsOneWidget);
  await tap(t, 'Ouvrir Ottawa');
  expect(find.text('Cheville').hitTestable(), findsOneWidget);
  expect(find.text('Genou').hitTestable(), findsOneWidget);
}

Future<void> enterExam(WidgetTester t, [String region = 'Cheville']) async {
  await tap(t, region);
  await tap(t, 'Gauche');
  await answer(t, 'alert', 'Non');
  await answer(t, 'scope', 'Oui');
  expect(find.text('Examen Ottawa'), findsOneWidget);
}

void main() {
  testWidgets('Le pictogramme reste dans le bandeau commun', (t) async {
    await launch(t);
    const key = ValueKey('ottawa-header-logo');
    expect(find.byKey(key).hitTestable(), findsOneWidget);
    await tap(t, 'Pied');
    await tap(t, 'Droit');
    expect(find.byKey(key).hitTestable(), findsOneWidget);
    await answer(t, 'alert', 'Oui');
    await tap(t, 'Voir la synthèse');
    expect(find.byKey(key).hitTestable(), findsOneWidget);
    await tap(t, 'Préparer le compte rendu');
    expect(find.byKey(key).hitTestable(), findsOneWidget);
    await tap(t, 'Plus');
    expect(find.byKey(key).hitTestable(), findsOneWidget);
    expect(find.text('À propos'), findsOneWidget);
  });

  testWidgets(
    'Consignes du genou visibles, quatre pas séparés et négatif complet',
    (t) async {
      await launch(t);
      await enterExam(t, 'Genou');
      expect(find.text(bedsideGuides[Zone.genou]!.first), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        await answer(t, 'item-$i', 'Non');
      }
      await answer(t, 'walk-injury', 'Oui');
      await answer(t, 'walk-exam', 'Non');
      await tap(t, 'Voir la synthèse');
      expect(
        find.text('Pas d’indication de radiographie selon Ottawa seul'),
        findsOneWidget,
      );
      await tap(t, 'Retour');
      expect(find.text('5 / 5 éléments renseignés'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('Repère complet accessible sans perdre la réponse', (t) async {
    await launch(t);
    await enterExam(t);
    await answer(t, 'item-1', 'Oui');
    final label = compactLabels[Zone.cheville]![1];
    final guide = find.byTooltip('Repère : $label');
    await t.ensureVisible(guide);
    await t.tap(guide);
    await t.pumpAndSettle();
    expect(find.text(examiner[Zone.cheville]![1]), findsOneWidget);
    await tap(t, 'Fermer');
    expect(find.text('1 / 4 éléments renseignés'), findsOneWidget);
  });

  testWidgets('Préconisation positive, puis PDF et mentions', (t) async {
    await launch(t, size: const Size(390, 844));
    await enterExam(t);
    for (final (i, label) in ['Oui', 'Oui', 'Non'].indexed) {
      await answer(t, 'item-$i', label);
    }
    await answer(t, 'walk-injury', 'Non');
    await answer(t, 'walk-exam', 'Non');
    await tap(t, 'Voir la synthèse');
    expect(
      find.text('Radiographie de la cheville à envisager selon Ottawa'),
      findsOneWidget,
    );
    await tap(t, 'Préparer le compte rendu');
    expect(find.text('Identités fictives'), findsOneWidget);
    await tap(t, 'Continuer');
    expect(find.text('Préparer le PDF de démo').hitTestable(), findsOneWidget);
    const printing = MethodChannel('net.nfet.printing');
    final pdf = Completer<MethodCall>();
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(printing, (
      call,
    ) async {
      pdf.complete(call);
      return 1;
    });
    try {
      await t.tap(find.text('Préparer le PDF de démo'));
      for (var i = 0; i < 80 && !pdf.isCompleted; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await t.pump();
      }
      expect(pdf.isCompleted, isTrue);
      final result = await pdf.future;
      expect(result.method, 'sharePdf');
      expect(result.arguments['name'], 'Ottawa-demonstration.pdf');
      final bytes = result.arguments['doc'] as Uint8List;
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    } finally {
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(printing, null);
    }
    await t.pumpAndSettle();
    await tap(t, 'Mentions légales et crédits');
    expect(find.text(authorCredit), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'Motif prioritaire : accès direct au résultat puis retour au cadre',
    (t) async {
      await launch(t);
      await tap(t, 'Cheville');
      await tap(t, 'Gauche');
      await answer(t, 'alert', 'Oui');
      await tap(t, 'Voir la synthèse');
      expect(
        find.text('Orientation clinique prioritaire, indépendamment d’Ottawa'),
        findsOneWidget,
      );
      await tap(t, 'Retour');
      expect(find.text('Avant les tests'), findsOneWidget);
    },
  );

  testWidgets('Aucune préconisation négative quand des réponses manquent', (
    t,
  ) async {
    await launch(t);
    await enterExam(t);
    await answer(t, 'item-0', 'Oui');
    await tap(t, 'Voir la synthèse');
    expect(
      find.text('Pas de préconisation : examen incomplet'),
      findsOneWidget,
    );
    expect(
      find.text('0 / 3 critères positifs · repère, pas un score.'),
      findsOneWidget,
    );
  });
}
