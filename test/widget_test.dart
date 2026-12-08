import 'dart:async';

// Keep the framework’s Material imports during the Ottawa V2 update.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ottawa_app/main.dart';
import 'package:ottawa_app/ottawa_rules.dart';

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
  expect(find.text("Évaluer avant d'orienter"), findsOneWidget);
  await t.pump(const Duration(seconds: 2));
  expect(find.text("Évaluer avant d'orienter"), findsOneWidget);
  await tap(t, 'Commencer un examen');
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
    await t.tap(find.byTooltip('À propos'));
    await t.pumpAndSettle();
    expect(find.byKey(key).hitTestable(), findsOneWidget);
    expect(find.text('À propos'), findsOneWidget);
  });

  testWidgets(
    'Consignes du genou visibles, quatre pas séparés et négatif complet',
    (t) async {
      await launch(t);
      await enterExam(t, 'Genou');
      expect(find.text('Âge ≥ 55 ans').hitTestable(), findsOneWidget);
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
      expect(find.text('Cadre vérifié'), findsOneWidget);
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
    final row = find.byKey(const ValueKey('item-1'));
    final selected = find.descendant(
      of: row,
      matching: find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.selected == true,
      ),
    );
    expect(selected, findsOneWidget);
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
    final prepare = find.text('Générer le PDF');
    await t.ensureVisible(prepare);
    await t.pumpAndSettle();
    expect(prepare.hitTestable(), findsOneWidget);
    const printing = MethodChannel('net.nfet.printing');
    final pdf = Completer<MethodCall>();
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(printing, (
      call,
    ) async {
      pdf.complete(call);
      return 1;
    });
    try {
      await t.tap(prepare);
      for (var i = 0; i < 80 && !pdf.isCompleted; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await t.pump();
      }
      expect(pdf.isCompleted, isTrue);
      final result = await pdf.future;
      expect(result.method, 'sharePdf');
      expect(result.arguments['name'], 'Ottawa-synthese.pdf');
      final bytes = result.arguments['doc'] as Uint8List;
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    } finally {
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(printing, null);
    }
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('À propos'));
    await t.pumpAndSettle();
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
    expect(find.text('Évaluation incomplète'), findsOneWidget);
  });

  for (final (device, size, padding) in [
    (
      'iPhone portrait',
      const Size(390, 780),
      const FakeViewPadding(top: 47, bottom: 34),
    ),
    (
      'iPad portrait',
      const Size(820, 1180),
      const FakeViewPadding(top: 24, bottom: 20),
    ),
    ('desktop', const Size(1440, 900), const FakeViewPadding()),
  ]) {
    for (final brightness in Brightness.values) {
      for (final zone in Zone.values) {
        testWidgets(
          '$device $brightness ${zone.label} : examen sans défilement',
          (t) async {
            t.view.padding = padding;
            t.binding.platformDispatcher.platformBrightnessTestValue =
                brightness;
            addTearDown(t.view.resetPadding);
            addTearDown(
              t.binding.platformDispatcher.clearPlatformBrightnessTestValue,
            );
            await launch(t, size: size);
            await enterExam(t, zone.label);
            final screen = find.byKey(const ValueKey('screen-scroll'));
            final scroll = t.state<ScrollableState>(
              find.descendant(of: screen, matching: find.byType(Scrollable)),
            );
            expect(scroll.position.maxScrollExtent, 0);
            expect(
              find.byKey(const ValueKey('walk-exam')).hitTestable(),
              findsOneWidget,
            );
            expect(Theme.of(t.element(screen)).brightness, brightness);
            expect(t.takeException(), isNull);
          },
        );
      }
    }
  }

  testWidgets('La copie reprend les propositions et la prescription déclarée', (
    t,
  ) async {
    await launch(t);
    await enterExam(t);
    await tap(t, 'Voir la synthèse');
    final fields = <String, String>{
      'Examens complémentaires': 'Radiographie à discuter',
      'Rééducation envisagée': 'Mobilisation progressive',
      'Matériel médical envisagé': 'Canne à discuter',
      'Observations libres': 'Exemple fictif',
    };
    for (final entry in fields.entries) {
      final field = find.widgetWithText(TextField, entry.key);
      await t.ensureVisible(field);
      await t.enterText(field, entry.value);
      await t.pumpAndSettle();
    }
    final prescription = find.text('Consigner une prescription déjà établie');
    await t.ensureVisible(prescription);
    await tap(t, 'Consigner une prescription déjà établie');
    final field = find.widgetWithText(TextField, 'Prescription déjà établie');
    await t.ensureVisible(field);
    await t.enterText(field, 'Exemple de prescription déjà établie');
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pumpAndSettle();
    final clipboard = Completer<String>();
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard.complete((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    try {
      await t.ensureVisible(find.text('Copier la synthèse'));
      await tap(t, 'Copier la synthèse');
      final copied = await clipboard.future;
      for (final value in fields.values) {
        expect(copied, contains(value));
      }
      expect(
        copied,
        contains(
          'Prescription déclarée comme déjà établie par un professionnel habilité',
        ),
      );
      expect(copied, contains('Exemple de prescription déjà établie'));
      await t.ensureVisible(find.text('Transmission MSSanté'));
      await tap(t, 'Transmission MSSanté');
      expect(find.textContaining('Annuaire Santé'), findsOneWidget);
    } finally {
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    }
  });
}
