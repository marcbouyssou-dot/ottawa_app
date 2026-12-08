// Keep the framework’s Material imports during the Ottawa V2 update.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'ottawa_report.dart';
import 'ottawa_rules.dart';
import 'ottawa_theme.dart';
import 'ottawa_ux.dart';

void main() => runApp(const OttawaApp());

const mssante =
    'https://esante.gouv.fr/produits-services/echange-donnees-sante/mssante';
const authorCredit = 'Création : Marc Bouyssou (MB)';

enum Step { accueil, territoire, examen, synthese }

class OttawaApp extends StatelessWidget {
  const OttawaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Ottawa',
    debugShowCheckedModeBanner: false,
    theme: ottawaTheme(Brightness.light),
    darkTheme: ottawaTheme(Brightness.dark),
    home: const OttawaPage(),
  );
}

class OttawaPage extends StatefulWidget {
  const OttawaPage({super.key});

  @override
  State<OttawaPage> createState() => _OttawaPageState();
}

class _OttawaPageState extends State<OttawaPage> {
  Step step = Step.accueil;
  Zone? selectedZone;
  Zone zone = Zone.cheville;
  String side = '';
  Answer? scope, alert, walkAtInjury, walkAtExam;
  bool showContext = true;
  bool showPrescription = false;
  bool exporting = false;
  List<Answer?> answers = List.filled(items[Zone.cheville]!.length, null);

  final exams = TextEditingController();
  final rehab = TextEditingController();
  final equipment = TextEditingController();
  final prescription = TextEditingController();
  final notes = TextEditingController();
  final scroll = ScrollController();

  List<TextEditingController> get fields => [
    exams,
    rehab,
    equipment,
    prescription,
    notes,
  ];
  bool get canExamine => scope == Answer.oui && alert == Answer.non;

  OttawaReport get report => OttawaReport(
    zone: zone,
    side: side,
    scope: scope,
    alert: alert,
    answers: answers,
    walkAtInjury: walkAtInjury,
    walkAtExam: walkAtExam,
    proposals: (
      exams: exams.text.trim(),
      rehab: rehab.text.trim(),
      equipment: equipment.text.trim(),
    ),
    prescription: showPrescription ? prescription.text.trim() : '',
    notes: notes.text.trim(),
    date: DateTime.now(),
  );

  @override
  void dispose() {
    scroll.dispose();
    for (final field in fields) {
      field.dispose();
    }
    super.dispose();
  }

  void navigate(Step next) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() => step = next);
  }

  void resetExam() {
    scope = alert = walkAtInjury = walkAtExam = null;
    showContext = true;
    showPrescription = false;
    answers = List.filled(items[zone]!.length, null);
    for (final field in fields) {
      field.clear();
    }
  }

  void openExam(Zone value, String lateralite) {
    if (zone != value || side != lateralite) {
      zone = value;
      side = lateralite;
      resetExam();
    }
    navigate(Step.examen);
  }

  Future<void> startOver() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouvel examen ?'),
        content: const Text(
          'Les réponses et les notes de cet examen seront effacées.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Effacer et recommencer'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    selectedZone = null;
    side = '';
    resetExam();
    navigate(Step.territoire);
  }

  void notify(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  Future<void> copy(String value, String name) async {
    try {
      await Clipboard.setData(ClipboardData(text: value));
      if (mounted) notify('$name copié');
    } on Exception {
      if (mounted) details('Copie manuelle', value, selectable: true);
    }
  }

  Future<void> export() async {
    if (exporting) return;
    final snapshot = report;
    setState(() => exporting = true);
    try {
      final doc = pw.Document(
        theme: pw.ThemeData.withFont(
          base: pw.Font.ttf(
            await rootBundle.load('design/fonts/NotoSans-Regular.ttf'),
          ),
          bold: pw.Font.ttf(
            await rootBundle.load('design/fonts/NotoSans-Bold.ttf'),
          ),
        ),
      );
      final logoBytes = (await rootBundle.load(
        ottawaLogoAsset,
      )).buffer.asUint8List();
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (_) => [
            pw.Row(
              children: [
                pw.Image(pw.MemoryImage(logoBytes), width: 52, height: 52),
                pw.SizedBox(width: 12),
                pw.Text(
                  'Ottawa · Synthèse',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
            pw.Divider(),
            for (final section in snapshot.sections)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 10),
                child: pw.Text(section),
              ),
            pw.UrlLink(
              destination: snapshot.source,
              child: pw.Text(
                snapshot.sourceTitle,
                style: const pw.TextStyle(
                  color: PdfColors.blue800,
                  decoration: pw.TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      );
      final success = await Printing.sharePdf(
        bytes: await doc.save(),
        filename: 'Ottawa-synthese.pdf',
      );
      if (!success && mounted) notify('Le PDF n’a pas été enregistré.');
    } on Exception {
      if (mounted) notify('Le PDF n’a pas pu être préparé.');
    } finally {
      if (mounted) setState(() => exporting = false);
    }
  }

  void details(String title, String body, {bool selectable = false}) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: selectable ? SelectableText(body) : Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget section(String title, List<Widget> children) => Card(
    child: Padding(
      padding: const EdgeInsets.all(panelPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    ),
  );

  void more() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: const OttawaHeader(subtitle: 'À propos'),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: ListView(
                  padding: const EdgeInsets.all(panelPadding),
                  children: [
                    section('Recette Ottawa', const [
                      Text(authorCredit),
                      SizedBox(height: 8),
                      Text(
                        'Données fictives uniquement. La saisie reste en mémoire pendant la session. Le PDF et le presse-papiers sont gérés par l’appareil.',
                      ),
                    ]),
                    const SizedBox(height: 12),
                    section('Références cliniques', [
                      for (final (label, url) in const [
                        ('HAS · Cheville et pied', hasAnkleGuide),
                        ('HAS · Genou', hasKneeGuide),
                        ('Stiell et al. · Cheville et pied', ankleOriginal),
                        ('Stiell et al. · Genou', kneeOriginal),
                        (
                          'OPS · Conditions cheville et pied',
                          ankleScopeReference,
                        ),
                      ])
                        TextButton(
                          onPressed: () => copy(url, 'Lien'),
                          child: Text('Copier · $label'),
                        ),
                    ]),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget title(String text) => Text(
    text,
    style: Theme.of(
      context,
    ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
  );

  Widget territory() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      title('Territoire et latéralité'),
      const SizedBox(height: 8),
      const Text('Sélectionnez une zone, puis le côté à examiner.'),
      const SizedBox(height: 16),
      for (final value in Zone.values) ...[
        ZoneTile(
          zone: value,
          selected: selectedZone == value,
          onTap: () => setState(
            () => selectedZone = selectedZone == value ? null : value,
          ),
        ),
        if (selectedZone == value)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                for (final (index, lateralite) in [
                  'Gauche',
                  'Droit',
                ].indexed) ...[
                  if (index > 0) const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: () => openExam(value, lateralite),
                      child: Text(lateralite),
                    ),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 8),
      ],
      const Text(
        'Si la cheville et le médio-pied sont douloureux, évaluez les deux territoires séparément.',
      ),
    ],
  );

  void recordContext({Answer? applicable, Answer? priority}) {
    setState(() {
      scope = applicable ?? scope;
      alert = priority ?? alert;
      if (canExamine) showContext = false;
    });
  }

  void recordWalking({Answer? injury, Answer? exam}) {
    setState(() {
      walkAtInjury = injury ?? walkAtInjury;
      walkAtExam = exam ?? walkAtExam;
      answers[answers.length - 1] = walkingCriterion(walkAtInjury, walkAtExam);
    });
  }

  Widget assessmentContext() => AssessmentPanel(
    children: [
      ListTile(
        dense: true,
        minTileHeight: touchHeight,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
        title: Text(
          canExamine && !showContext ? 'Cadre vérifié' : 'Avant les tests',
        ),
        trailing: Icon(showContext ? Icons.expand_less : Icons.expand_more),
        onTap: () => setState(() => showContext = !showContext),
      ),
      if (showContext) ...[
        CheckRow(
          key: const ValueKey('alert'),
          title: 'Autre motif d’orientation ou d’imagerie ?',
          value: alert,
          onChange: (value) => recordContext(priority: value),
          onGuide: () =>
              details('Orientation indépendante d’Ottawa', alertDetails(zone)),
        ),
        if (alert == Answer.non) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 2),
            child: Text('${scopeSummary(zone)} ${scopeDetails(zone)}'),
          ),
          CheckRow(
            key: const ValueKey('scope'),
            title: 'Conditions remplies, sans exclusion ?',
            value: scope,
            onChange: (value) => recordContext(applicable: value),
          ),
        ],
      ],
    ],
  );

  Widget exam() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      title('Examen Ottawa'),
      const SizedBox(height: 4),
      Text('${zone.label} · ${side.toLowerCase()} · ? = non évalué'),
      const SizedBox(height: 8),
      assessmentContext(),
      if (canExamine) ...[
        const SizedBox(height: 12),
        if (zone == Zone.cheville || zone == Zone.pied)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              zone == Zone.cheville
                  ? 'Douleur osseuse à la pointe ou sur les 6 cm distaux du bord postérieur.'
                  : 'Recherchez une douleur osseuse à la palpation.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        AssessmentPanel(
          children: [
            for (var index = 0; index < answers.length - 1; index++)
              CheckRow(
                key: ValueKey('item-$index'),
                title: compactLabels[zone]![index],
                value: answers[index],
                onChange: (value) => setState(() => answers[index] = value),
                onGuide: () =>
                    details(items[zone]![index], examiner[zone]![index]),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text(
                'Quatre pas en charge impossibles ?',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            IconButton(
              tooltip: 'Repère : quatre pas en charge',
              onPressed: () => details('Quatre pas en charge', appuiRepere),
              icon: Icon(
                Icons.info_outline,
                size: 18,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        AssessmentPanel(
          children: [
            CheckRow(
              key: const ValueKey('walk-injury'),
              title: 'Juste après le traumatisme',
              value: walkAtInjury,
              onChange: (value) => recordWalking(injury: value),
            ),
            CheckRow(
              key: const ValueKey('walk-exam'),
              title: 'À l’examen',
              value: walkAtExam,
              onChange: (value) => recordWalking(exam: value),
            ),
          ],
        ),
      ],
    ],
  );

  Widget field(TextEditingController controller, String label) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: controller,
      minLines: 1,
      maxLines: 3,
      maxLength: 300,
      enableSuggestions: false,
      autocorrect: false,
      decoration: InputDecoration(labelText: label, counterText: ''),
    ),
  );

  void transmission() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Transmission via MSSanté'),
        content: const Text(
          '1. Enregistrez le PDF ou copiez la synthèse.\n\n'
          '2. Dans votre messagerie MSSanté, vérifiez l’adresse du destinataire professionnel dans l’Annuaire Santé.\n\n'
          '3. Joignez le PDF ou collez la synthèse. Relisez le message avant de l’envoyer.\n\n'
          'Pour la recette, utilisez des données fictives.',
        ),
        actions: [
          TextButton(
            onPressed: () => copy(mssante, 'Lien MSSanté'),
            child: const Text('Copier le lien ANS'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget synthesis() {
    final snapshot = report;
    final outcome = snapshot.outcome;
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        title('Synthèse'),
        const SizedBox(height: 4),
        Text('${zone.label} · ${side.toLowerCase()}'),
        const SizedBox(height: 12),
        section(outcome.label, [
          Semantics(
            liveRegion: true,
            child: Text(
              recommendation(zone, outcome),
              style: TextStyle(
                color: outcome == Outcome.avisPrioritaire
                    ? colors.error
                    : colors.primary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(outcome.detail),
          if (clinicalFollowUp(zone, outcome) case final String followUp) ...[
            const SizedBox(height: 8),
            Text(followUp),
          ],
          ExpansionTile(
            title: const Text('Détail de l’examen'),
            tilePadding: EdgeInsets.zero,
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final line in snapshot.findings)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(line),
                ),
            ],
          ),
        ]),
        const SizedBox(height: 12),
        section('Propositions à discuter', [
          field(exams, 'Examens complémentaires'),
          field(rehab, 'Rééducation envisagée'),
          field(equipment, 'Matériel médical envisagé'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Consigner une prescription déjà établie'),
            subtitle: const Text('Par un professionnel habilité'),
            value: showPrescription,
            onChanged: (value) => setState(() => showPrescription = value),
          ),
          if (showPrescription)
            field(prescription, 'Prescription déjà établie'),
          const SizedBox(height: 8),
          field(notes, 'Observations libres'),
        ]),
        const SizedBox(height: 12),
        section('Compte rendu de recette', [
          const Text(
            'Données fictives uniquement. Ce document est un compte rendu d’orientation sans valeur d’ordonnance.',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: exporting ? null : export,
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: Text(exporting ? 'Préparation…' : 'Générer le PDF'),
              ),
              OutlinedButton.icon(
                onPressed: () => copy(report.plainText, 'Compte rendu'),
                icon: const Icon(Icons.copy_outlined),
                label: const Text('Copier la synthèse'),
              ),
              TextButton.icon(
                onPressed: transmission,
                icon: const Icon(Icons.lock_outline),
                label: const Text('Transmission MSSanté'),
              ),
            ],
          ),
        ]),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (step == Step.accueil) {
      return Scaffold(
        body: OttawaHome(
          onStart: () => navigate(Step.territoire),
          onMore: more,
        ),
      );
    }
    final content = switch (step) {
      Step.territoire => territory(),
      Step.examen => exam(),
      Step.synthese => synthesis(),
      Step.accueil => const SizedBox.shrink(),
    };
    return Scaffold(
      appBar: OttawaHeader(onMore: more),
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              key: const ValueKey('screen-scroll'),
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: content,
            ),
          ),
        ),
      ),
      bottomNavigationBar: Material(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    OutlinedButton(
                      onPressed: exporting
                          ? null
                          : () => navigate(Step.values[step.index - 1]),
                      child: const Text('Retour'),
                    ),
                    if (step != Step.territoire) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: exporting
                              ? null
                              : step == Step.examen
                              ? () => navigate(Step.synthese)
                              : startOver,
                          child: Text(
                            step == Step.examen
                                ? 'Voir la synthèse'
                                : 'Nouvel examen',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
