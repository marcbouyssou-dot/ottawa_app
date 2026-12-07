// Keep the existing Flutter Material stack for this isolated prototype.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'ottawa_rules.dart';
import 'ottawa_report.dart';
import 'ottawa_ux.dart';

void main() => runApp(const OttawaApp());

const blue = Color(0xFF174E9A);
const ink = Color(0xFF14263D);
const mssante =
    'https://esante.gouv.fr/produits-services/echange-donnees-sante/mssante';
const authorCredit = 'Création : Marc Bouyssou (MB)';
const logoPath = ottawaLogoAsset;

class OttawaApp extends StatelessWidget {
  const OttawaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Ottawa',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      fontFamily: 'Noto Ottawa',
      colorScheme: ColorScheme.fromSeed(
        seedColor: blue,
      ).copyWith(primary: blue, onPrimary: Colors.white),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
      ),
      scaffoldBackgroundColor: const Color(0xFFF0F5FC),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    ),
    home: const OttawaPage(),
  );
}

class OttawaPage extends StatefulWidget {
  const OttawaPage({super.key});
  @override
  State<OttawaPage> createState() => _OttawaPageState();
}

class _OttawaPageState extends State<OttawaPage> {
  int step = 0;
  bool opening = true;
  static const int resultStep = 3;
  int get lastStep => resultStep + 2;
  final scroll = ScrollController();

  Zone zone = Zone.cheville;
  Answer? scope, alert, walkAtInjury, walkAtExam;
  Zone? selectedZone;
  bool showContext = true;
  List<Answer?> answers = List.filled(items[Zone.cheville]!.length, null);
  bool exporting = false;
  String side = 'Non renseigné';
  final patient = TextEditingController(text: 'Camille Démo');
  final kine = TextEditingController(text: 'Kiné Démo');
  final doctor = TextEditingController(text: 'Dr Démo');
  final notes = TextEditingController();
  final diagnosis = TextEditingController();

  Outcome get outcome => evaluate(zone, scope, alert, answers);
  int get positiveCount =>
      criteriaOnly(zone, answers).where((a) => a == Answer.oui).length;
  int get criteriaCount => criteriaOnly(zone, answers).length;
  int get recordedCount =>
      answers.where((a) => a == Answer.oui || a == Answer.non).length;
  String get tally => '$positiveCount / $criteriaCount critères positifs';
  bool get assessmentReady => outcome != Outcome.examenIncomplet;

  @override
  void dispose() {
    scroll.dispose();
    for (final c in [patient, kine, doctor, notes, diagnosis]) {
      c.dispose();
    }
    super.dispose();
  }

  String answerLabel(Answer? value) => switch (value) {
    Answer.oui => 'Oui',
    Answer.non => 'Non',
    Answer.nonEvalue => 'Non évalué',
    null => 'Non renseigné',
  };

  String sourceFor(Zone zone) => zone == Zone.genou
      ? 'HAS, genou (2022)'
      : 'Ottawa : Stiell et al. (1993) ; HAS, cheville (2025)';

  Future<void> export() async {
    if (exporting) return;
    if (side == 'Non renseigné') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Renseigne le côté avant de préparer le PDF.'),
        ),
      );
      return;
    }
    setState(() => exporting = true);
    try {
      final report = OttawaReport(
        zone: zone,
        side: side,
        scope: scope,
        alert: alert,
        answers: answers,
        walkAtInjury: walkAtInjury,
        walkAtExam: walkAtExam,
        patient: patient.text,
        kine: kine.text,
        doctor: doctor.text,
        diagnosis: diagnosis.text.trim(),
        notes: notes.text.trim(),
        date: DateTime.now(),
      );
      final result = report.outcome;
      final exportTally = tally;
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
      final logoBytes = (await rootBundle.load(logoPath)).buffer.asUint8List();
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (_) => [
            pw.Row(
              children: [
                pw.Image(pw.MemoryImage(logoBytes), width: 52, height: 52),
                pw.SizedBox(width: 12),
                pw.Text(
                  'Ottawa | Évaluation fictive',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
            pw.Divider(),
            pw.Text('DÉMONSTRATION - Aucun usage clinique'),
            pw.SizedBox(height: 10),
            pw.Text(
              'Date : ${report.date.toLocal().toIso8601String().substring(0, 10)}',
            ),
            pw.Text('Patient fictif : ${report.patient}'),
            pw.Text('Kinésithérapeute fictif : ${report.kine}'),
            pw.Text(
              'Médecin destinataire fictif : ${report.doctor.isEmpty ? "Non renseigné" : report.doctor}',
            ),
            pw.Text('Zone : ${report.zone.label}   |   Côté : ${report.side}'),
            pw.SizedBox(height: 12),
            pw.Text('Règle applicable : ${answerLabel(report.scope)}'),
            pw.Text(
              'Situation relevant d’un avis prioritaire : ${answerLabel(report.alert)}',
            ),
            for (var i = 0; i < report.answers.length; i++)
              pw.Padding(
                padding: const pw.EdgeInsets.only(top: 5),
                child: pw.Text(
                  '${items[report.zone]![i]} : ${answerLabel(report.answers[i])}',
                ),
              ),
            pw.Text(
              'Quatre pas impossibles juste après : ${answerLabel(report.walkAtInjury)}',
            ),
            pw.Text(
              'Quatre pas impossibles à l’examen : ${answerLabel(report.walkAtExam)}',
            ),
            pw.SizedBox(height: 12),
            pw.Text(
              result.label,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              recommendation(report.zone, result),
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(result.detail),
            pw.Text('$exportTally — repère de saisie, pas un seuil.'),
            pw.SizedBox(height: 8),
            pw.Text(
              'Conclusion kinésithérapique du professionnel : ${report.diagnosis.isEmpty ? "Non renseignée" : report.diagnosis}',
            ),
            if (report.notes.isNotEmpty)
              pw.Text('Observation fictive : ${report.notes}'),
            pw.SizedBox(height: 12),
            pw.Text(sourceFor(report.zone)),
            pw.Text(
              report.zone == Zone.genou ? hasKnee : hasAnkle,
              style: const pw.TextStyle(fontSize: 9),
            ),
            pw.Text(authorCredit),
            pw.Text(
              'La règle ne pose pas de diagnostic et ne vaut pas prescription.',
            ),
          ],
        ),
      );
      await Printing.sharePdf(
        bytes: await doc.save(),
        filename: 'Ottawa-demonstration.pdf',
      );
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Le PDF n’a pas pu être préparé.')),
        );
      }
    } finally {
      if (mounted) setState(() => exporting = false);
    }
  }

  Widget section(String title, List<Widget> children) => Card(
    elevation: 0,
    color: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    margin: const EdgeInsets.only(bottom: 14),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 19,
              color: ink,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    ),
  );

  Widget field(
    TextEditingController controller,
    String label, {
    int lines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: controller,
      maxLines: lines,
      maxLength: lines == 1 ? 80 : 300,
      decoration: InputDecoration(labelText: label, counterText: ''),
    ),
  );

  void copy(String value, String name) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$name copié')));
    }
  }

  void go(int next) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() => step = next);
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
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {
      step = 0;
      zone = Zone.cheville;
      side = 'Non renseigné';
      scope = alert = walkAtInjury = walkAtExam = null;
      showContext = true;
      answers = List.filled(items[zone]!.length, null);
      selectedZone = null;
      patient.text = 'Camille Démo';
      kine.text = 'Kiné Démo';
      doctor.text = 'Dr Démo';
      diagnosis.clear();
      notes.clear();
    });
  }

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
                  padding: const EdgeInsets.all(16),
                  children: [
                    section('Mentions légales et crédits', const [
                      Text(
                        authorCredit,
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '© 2026 Marc Bouyssou. Droits réservés sur les éléments originaux de l’application, hors contenus et composants de tiers. Les règles d’Ottawa et les références cliniques restent attribuées à leurs auteurs.',
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Mentions de la version de démonstration. Les informations d’édition, d’hébergement et le contact devront être complétés avant diffusion clinique.',
                      ),
                    ]),
                    section('Confidentialité', const [
                      Text(
                        'Données fictives uniquement. La saisie reste en mémoire pendant la session. L’application n’enregistre ni ne transmet de dossier. Si tu exportes un PDF, une copie peut être conservée sur ton appareil. Aucun service HDS n’est connecté.',
                      ),
                    ]),
                    section('Références cliniques', [
                      const Text(
                        'Ottawa aide à orienter. La règle ne pose pas de diagnostic et ne vaut pas prescription.',
                      ),
                      TextButton(
                        onPressed: () => copy(hasAnkle, 'Lien HAS'),
                        child: const Text('Copier la référence HAS : cheville'),
                      ),
                      TextButton(
                        onPressed: () => copy(hasKnee, 'Lien HAS'),
                        child: const Text('Copier la référence HAS : genou'),
                      ),
                      TextButton(
                        onPressed: () => copy(ankleOriginal, 'Lien de l’étude'),
                        child: const Text(
                          'Copier l’étude originale : cheville et pied',
                        ),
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

  void openAssessment(Zone value, String selected) {
    if (zone != value || side != selected) {
      zone = value;
      side = selected;
      scope = alert = walkAtInjury = walkAtExam = null;
      showContext = true;
      answers = List.filled(items[zone]!.length, null);
      diagnosis.clear();
      notes.clear();
    }
    go(2);
  }

  void recordContext({Answer? applicable, Answer? priority}) {
    setState(() {
      scope = applicable ?? scope;
      alert = priority ?? alert;
      if (scope == Answer.oui && alert == Answer.non) showContext = false;
    });
  }

  void recordWalking({Answer? injury, Answer? exam}) {
    setState(() {
      walkAtInjury = injury ?? walkAtInjury;
      walkAtExam = exam ?? walkAtExam;
      answers[answers.length - 1] = walkingCriterion(walkAtInjury, walkAtExam);
    });
  }

  void readDetails(String title, String body, {bool hasLink = false}) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Text(body),
        actions: [
          if (hasLink)
            TextButton(
              onPressed: () => copy(
                zone == Zone.genou ? hasKnee : hasAnkleGuide,
                'Lien HAS',
              ),
              child: const Text('Copier la référence HAS'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget contextChoice() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const OttawaHero(),
      const SizedBox(height: 24),
      const ScreenHeading(
        kicker: 'NOUVEL EXAMEN',
        title: 'Quelle zone examiner ?',
        subtitle: 'Choisis la zone, puis le côté.',
      ),
      const SizedBox(height: 14),
      LayoutBuilder(
        builder: (context, box) => Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            for (final z in Zone.values)
              SizedBox(
                width: box.maxWidth >= 630
                    ? (box.maxWidth - 24) / 3
                    : box.maxWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ZoneTile(
                      zone: z,
                      onTap: () => setState(
                        () => selectedZone = selectedZone == z ? null : z,
                      ),
                    ),
                    if (selectedZone == z)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            const Text('Côté :'),
                            for (final side in ['Gauche', 'Droit'])
                              FilledButton.tonal(
                                onPressed: () => openAssessment(z, side),
                                child: Text(side),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ],
  );

  Widget assessmentContext() {
    final knee = zone == Zone.genou;
    return AssessmentPanel(
      children: [
        Material(
          color: Colors.transparent,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Avant les tests'),
            subtitle: Text(
              scope == Answer.oui && alert == Answer.non
                  ? 'Règle applicable · pas d’autre motif signalé'
                  : 'Vérifier le contexte du traumatisme',
            ),
            trailing: Icon(showContext ? Icons.expand_less : Icons.expand_more),
            onTap: () => setState(() => showContext = !showContext),
          ),
        ),
        if (showContext) ...[
          CheckRow(
            key: const ValueKey('alert'),
            title: 'Autre motif d’orientation ou d’imagerie ?',
            detail: 'Si oui, ne pas attendre le résultat d’Ottawa.',
            value: alert,
            onChange: (v) => recordContext(priority: v),
            onGuide: () => readDetails(
              'Orientation indépendante d’Ottawa',
              knee
                  ? 'Par exemple : autre douleur osseuse focale, plaie profonde. Suivre la filière adaptée à la situation.'
                  : 'Si la situation impose un avis ou une orientation, suivre la filière adaptée sans attendre les tests.',
            ),
          ),
          if (alert != Answer.oui)
            CheckRow(
              key: const ValueKey('scope'),
              title: 'Règle d’Ottawa applicable ?',
              detail: knee
                  ? 'Adulte, traumatisme aigu du genou dans les 7 derniers jours, sans exclusion HAS.'
                  : 'Adulte, traumatisme aigu de la ${zone == Zone.pied ? 'région du médio-pied' : 'cheville'}, examen interprétable.',
              value: scope,
              onChange: (v) => recordContext(applicable: v),
              onGuide: () => readDetails(
                'Conditions d’application',
                knee
                    ? 'Exclusions HAS : traumatisme de plus de 7 jours, grossesse, lésion cutanée isolée, visite aux urgences avec radiographies préalables, précédente visite aux urgences pour la même lésion, trouble de conscience, paraplégie, traumatismes ou fractures multiples.'
                    : 'Cette version couvre l’adulte après traumatisme aigu. Si l’examen n’est pas fiable ou si le contexte sort du parcours utilisé, ne pas conclure automatiquement. La limite de 7 jours affichée pour le genou n’est pas appliquée à la cheville ou au pied dans cet outil.',
                hasLink: true,
              ),
            ),
        ],
      ],
    );
  }

  Widget quickAssessment() {
    final canExamine = scope == Answer.oui && alert == Answer.non;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeading(
          kicker: '${zone.label.toUpperCase()} · ${side.toUpperCase()}',
          title: 'Examen Ottawa',
          subtitle: canExamine
              ? '$recordedCount / ${answers.length} éléments renseignés'
              : 'Vérifier si la règle peut s’appliquer.',
        ),
        const SizedBox(height: 12),
        assessmentContext(),
        if (canExamine) ...[
          const SizedBox(height: 12),
          AssessmentPanel(
            compact: true,
            children: [
              for (var i = 0; i < answers.length - 1; i++)
                CheckRow(
                  key: ValueKey('item-$i'),
                  title: compactLabels[zone]![i],
                  detail: bedsideGuides[zone]![i],
                  value: answers[i],
                  onChange: (v) => setState(() => answers[i] = v),
                  onGuide: () =>
                      readDetails(items[zone]![i], examiner[zone]![i]),
                  compact: true,
                ),
            ],
          ),
          const SizedBox(height: 12),
          section('Marche · quatre pas en charge', [
            const Text(
              'Deux appuis par jambe, même en boitant. Ne pas faire marcher si l’essai paraît dangereux.',
            ),
            const SizedBox(height: 6),
            CheckRow(
              key: const ValueKey('walk-injury'),
              title: 'Impossible juste après le traumatisme ?',
              value: walkAtInjury,
              onChange: (v) => recordWalking(injury: v),
              onGuide: () =>
                  readDetails('Appui juste après le traumatisme', appuiRepere),
              compact: true,
            ),
            CheckRow(
              key: const ValueKey('walk-exam'),
              title: 'Impossible à l’examen ?',
              value: walkAtExam,
              onChange: (v) => recordWalking(exam: v),
              onGuide: () => readDetails('Appui lors de l’examen', appuiRepere),
              compact: true,
            ),
          ]),
        ],
      ],
    );
  }

  List<Widget> synthesisEvidence() => [
    if (zone != Zone.genou)
      Text('Douleur dans la zone : ${answerLabel(answers.first)}'),
    if (positiveCount > 0) ...[
      const SizedBox(height: 6),
      const Text(
        'Critères positifs',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      for (var i = zone == Zone.genou ? 0 : 1; i < answers.length; i++)
        if (answers[i] == Answer.oui) Text('• ${compactLabels[zone]![i]}'),
    ],
    if (recordedCount < answers.length) ...[
      const SizedBox(height: 6),
      Text(
        '${answers.length - recordedCount} élément(s) non renseigné(s) ou non évalué(s).',
      ),
    ],
  ];

  Widget screenContent() {
    if (step == 0) return contextChoice();
    if (step == 2) return quickAssessment();
    if (step == resultStep) {
      return section('Synthèse · ${zone.label} ${side.toLowerCase()}', [
        Semantics(
          liveRegion: true,
          child: Text(
            recommendation(zone, outcome),
            style: const TextStyle(
              color: blue,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(outcome.detail),
        if (scope == null ||
            scope == Answer.nonEvalue ||
            alert == null ||
            alert == Answer.nonEvalue)
          if (outcome == Outcome.examenIncomplet)
            const Text(
              'Reviens à « Avant les tests » pour vérifier si la règle peut s’appliquer.',
            ),
        if (scope == Answer.oui && alert == Answer.non) ...[
          const SizedBox(height: 10),
          Text('$tally · repère, pas un score.'),
          ...synthesisEvidence(),
        ],
        if (zone == Zone.cheville && outcome == Outcome.positif)
          const Text(
            'Après torsion de cheville, la HAS 2025 prévoit une évaluation complémentaire (critères Bernois et diapason 128 Hz). Elle n’est pas calculée ici.',
          ),
        const SizedBox(height: 16),
        field(diagnosis, 'Conclusion kinésithérapique', lines: 2),
      ]);
    }
    if (step == resultStep + 1) {
      return section('Identités fictives', [
        field(patient, 'Patient fictif'),
        field(kine, 'Kinésithérapeute fictif'),
        field(doctor, 'Médecin traitant fictif (facultatif)'),
      ]);
    }
    return section('Compte rendu fictif', [
      field(notes, 'Observation fictive (facultatif)', lines: 2),
      FilledButton.tonalIcon(
        onPressed: assessmentReady && !exporting ? export : null,
        icon: const Icon(Icons.picture_as_pdf_outlined),
        label: Text(exporting ? 'Préparation…' : 'Préparer le PDF de démo'),
      ),
      if (!assessmentReady)
        const Text(
          'PDF indisponible : complète l’examen ou indique si la règle n’est pas applicable.',
        ),
      const SizedBox(height: 8),
      const Text(
        'Aucun envoi automatique. Pour cette démo, ne renseigne aucune donnée réelle.',
      ),
      TextButton(
        onPressed: () => copy(mssante, 'Lien ANS MSSanté'),
        child: const Text('Copier le lien d’information MSSanté'),
      ),
      TextButton(
        onPressed: more,
        child: const Text('Mentions légales et crédits'),
      ),
    ]);
  }

  int previousStep() => step == 2 ? 0 : step - 1;

  @override
  Widget build(BuildContext context) {
    if (opening) {
      return OttawaSplash(onContinue: () => setState(() => opening = false));
    }
    return Scaffold(
      appBar: OttawaHeader(onMore: more),
      body: SafeArea(
        bottom: step == 0,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (step > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: OttawaStages(active: step),
                  ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scroll,
                    padding: EdgeInsets.fromLTRB(
                      16,
                      step == 0 ? 20 : 14,
                      16,
                      16,
                    ),
                    child: KeyedSubtree(
                      key: ValueKey(step),
                      child: screenContent(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: step == 0
          ? null
          : Material(
              color: Colors.white,
              child: SafeArea(
                top: false,
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 850),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: Row(
                        children: [
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 48),
                            ),
                            onPressed: exporting
                                ? null
                                : () => go(previousStep()),
                            child: const Text('Retour'),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton(
                              onPressed: exporting
                                  ? null
                                  : step == lastStep
                                  ? startOver
                                  : () => go(step + 1),
                              child: Text(switch (step) {
                                2 => 'Voir la synthèse',
                                3 => 'Préparer le compte rendu',
                                4 => 'Continuer',
                                _ => 'Nouvel examen',
                              }),
                            ),
                          ),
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
