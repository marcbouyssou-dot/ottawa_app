// Keep Material compatible with the existing Flutter project.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'ottawa_rules.dart';

const ottawaLogoAsset = 'web/icons/ottawa-512.png';

const _brandGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF0F2145), Color(0xFF174E9A)],
);
const _navy = Color(0xFF142C56);
const _blue = Color(0xFF174E9A);
const _muted = Color(0xFF435773);
const _border = Color(0xFFDAE4F1);

// Each summary keeps the decision-relevant wording; the info button opens the
// complete original wording and clinical examination instructions.
const compactLabels = <Zone, List<String>>{
  Zone.cheville: [
    'Douleur dans la zone malléolaire',
    'Malléole latérale : douleur osseuse à la pointe ou au bord postérieur des 6 cm distaux',
    'Malléole médiale : douleur osseuse à la pointe ou au bord postérieur des 6 cm distaux',
    '4 pas en charge impossibles après le traumatisme ET à l’examen',
  ],
  Zone.pied: [
    'Douleur dans la zone du médio-pied',
    'Douleur osseuse à la base du 5e métatarsien',
    'Douleur osseuse sur le naviculaire',
    '4 pas en charge impossibles après le traumatisme ET à l’examen',
  ],
  Zone.genou: [
    'Âge de 55 ans ou plus',
    'Douleur osseuse isolée de la patella',
    'Douleur de la tête de la fibula',
    'Flexion du genou impossible à 90°',
    '4 pas en charge impossibles après le traumatisme ET à l’examen',
  ],
};

class _LogoTile extends StatelessWidget {
  const _LogoTile({
    super.key,
    required this.size,
    required this.radius,
    this.raised = false,
  });
  final double size, radius;
  final bool raised;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      color: const Color(0xFFFCFCFC),
      border: raised ? null : Border.all(color: _border),
      boxShadow: raised
          ? const [
              BoxShadow(
                color: Color(0x33213051),
                blurRadius: 28,
                offset: Offset(0, 10),
              ),
            ]
          : null,
    ),
    clipBehavior: Clip.antiAlias,
    child: Image.asset(ottawaLogoAsset, excludeFromSemantics: true),
  );
}

class OttawaHeader extends StatelessWidget implements PreferredSizeWidget {
  const OttawaHeader({super.key, this.subtitle = 'Examen guidé', this.onMore});
  final String subtitle;
  final VoidCallback? onMore;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    centerTitle: false,
    automaticallyImplyLeading: onMore == null,
    titleSpacing: onMore == null ? 0 : 16,
    title: Row(
      children: [
        const _LogoTile(
          key: ValueKey('ottawa-header-logo'),
          size: 42,
          radius: 11,
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Ottawa',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _navy,
                  fontSize: 20,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _muted,
                  fontSize: 11,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
    actions: [
      if (onMore != null)
        TextButton.icon(
          onPressed: onMore,
          icon: const Icon(Icons.more_horiz),
          label: const Text('Plus'),
        ),
      const SizedBox(width: 8),
    ],
  );
}

class OttawaSplash extends StatelessWidget {
  const OttawaSplash({super.key, required this.onContinue});
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF0F2145),
    body: DecoratedBox(
      decoration: const BoxDecoration(gradient: _brandGradient),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: _BrandLines()),
          SafeArea(
            child: Center(
              child: TextButton(
                onPressed: onContinue,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 144,
                      width: 144,
                      decoration: BoxDecoration(
                        color: const Color(0x147BAAFF),
                        borderRadius: BorderRadius.circular(36),
                        border: Border.all(color: const Color(0x4489B5FF)),
                      ),
                      alignment: Alignment.center,
                      child: const _LogoTile(
                        size: 116,
                        radius: 26,
                        raised: true,
                      ),
                    ),
                    const SizedBox(height: 17),
                    const Text(
                      'Ottawa',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 44,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 9),
                    const Text(
                      'Aide à l’orientation après un traumatisme',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Color(0xFFDAE8FF)),
                    ),
                    const SizedBox(height: 17),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      child: const Text(
                        'Ouvrir Ottawa',
                        style: TextStyle(
                          color: _navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _BrandLines extends CustomPainter {
  const _BrandLines({this.hero = false});
  final bool hero;
  @override
  void paint(Canvas canvas, Size size) {
    final lines = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0x2785B6FF)
      ..strokeWidth = 1;
    final center = Offset(size.width * .94, size.height * (hero ? .1 : .15));
    final basis = size.shortestSide * (hero ? .65 : .26);
    for (var i = 0; i < 4; i++) {
      canvas.drawCircle(center, basis * (1 + i * .30), lines);
    }
    if (!hero) {
      lines.color = const Color(0x1B85B6FF);
      final lower = Offset(size.width * .05, size.height * .92);
      for (var i = 0; i < 3; i++) {
        canvas.drawCircle(lower, basis * (1.05 + i * .35), lines);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BrandLines oldDelegate) =>
      oldDelegate.hero != hero;
}

class OttawaHero extends StatelessWidget {
  const OttawaHero({super.key});
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(26),
    child: DecoratedBox(
      decoration: const BoxDecoration(gradient: _brandGradient),
      child: const CustomPaint(
        painter: _BrandLines(hero: true),
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CHEVILLE · PIED · GENOU',
                style: TextStyle(
                  color: Color(0xFFCEE0FF),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .8,
                ),
              ),
              SizedBox(height: 9),
              Text(
                'Évaluer avant d’orienter',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  height: 1.12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Traumatisme aigu · Aide à l’orientation',
                style: TextStyle(color: Color(0xFFE0EAFF), fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class ScreenHeading extends StatelessWidget {
  const ScreenHeading({
    super.key,
    required this.kicker,
    required this.title,
    required this.subtitle,
  });
  final String kicker, title, subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        kicker,
        style: const TextStyle(
          color: _blue,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        title,
        style: const TextStyle(
          color: _navy,
          fontSize: 23,
          height: 1.12,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 3),
      Text(subtitle, style: const TextStyle(color: _muted, fontSize: 13)),
    ],
  );
}

class ZoneTile extends StatelessWidget {
  const ZoneTile({super.key, required this.zone, required this.onTap});
  final Zone zone;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final sub = switch (zone) {
      Zone.cheville => 'Zone malléolaire',
      Zone.pied => 'Médio-pied',
      Zone.genou => 'Traumatisme du genou',
    };
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
        side: const BorderSide(color: _border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(13),
                ),
                padding: const EdgeInsets.all(9),
                child: CustomPaint(painter: _ZoneSymbol(zone)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      zone.label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: _navy,
                        fontSize: 17,
                      ),
                    ),
                    Text(
                      sub,
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: _blue, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _ZoneSymbol extends CustomPainter {
  _ZoneSymbol(this.zone);
  final Zone zone;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final line = Paint()
      ..color = _blue
      ..strokeWidth = 1.65
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final path = Path();
    switch (zone) {
      case Zone.cheville:
        path.moveTo(8, 3);
        path.lineTo(9, 12);
        path.quadraticBezierTo(10, 15, 15, 16);
        path.lineTo(20, 17);
        path.quadraticBezierTo(23, 18, 21, 21);
        path.lineTo(6, 21);
        path.quadraticBezierTo(3, 21, 4, 17);
        path.lineTo(5, 12);
        path.lineTo(4, 3);
        canvas.drawCircle(const Offset(8, 15), 1.5, line);
      case Zone.pied:
        path.moveTo(9, 21);
        path.cubicTo(5, 18, 9, 14, 6, 11);
        path.cubicTo(3, 6, 10, 4, 15, 6);
        path.cubicTo(21, 8, 15, 13, 14, 18);
        path.quadraticBezierTo(13, 23, 9, 21);
        final toes = Paint()..color = _blue;
        for (final (center, radius) in const [
          (Offset(5.5, 6.2), .85),
          (Offset(7.5, 4), .95),
          (Offset(10, 2.8), 1.05),
          (Offset(12.8, 2.4), 1.15),
          (Offset(16.1, 3.2), 1.53),
        ]) {
          canvas.drawCircle(center, radius, toes);
        }
      case Zone.genou:
        path.moveTo(3, 4);
        path.lineTo(15, 7);
        path.quadraticBezierTo(21, 9, 18, 14);
        path.lineTo(14, 21);
        path.moveTo(3, 9);
        path.lineTo(12, 12);
        path.lineTo(9, 21);
        path.moveTo(19, 9);
        path.quadraticBezierTo(22, 10, 20, 14);
    }
    canvas.drawPath(path, line);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ZoneSymbol oldDelegate) =>
      oldDelegate.zone != zone;
}

class OttawaStages extends StatelessWidget {
  const OttawaStages({super.key, required this.active});
  final int active;
  @override
  Widget build(BuildContext context) {
    const labels = ['Examen', 'Synthèse'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: Container(
                  margin: EdgeInsets.only(
                    right: i == labels.length - 1 ? 0 : 6,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: (active == 2 && i == 0) || (active >= 3 && i == 1)
                        ? const Color(0xFFDAE9FF)
                        : const Color(0xFFE7EEF8),
                  ),
                  child: Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _navy,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Version de validation · Sans données patient',
          style: TextStyle(color: _muted, fontSize: 10),
        ),
      ],
    );
  }
}

class AssessmentPanel extends StatelessWidget {
  const AssessmentPanel({
    super.key,
    required this.children,
    this.compact = false,
  });
  final List<Widget> children;
  final bool compact;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(19),
      border: Border.all(color: _border),
    ),
    padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 14),
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const Divider(height: 1, color: _border),
          children[i],
        ],
      ],
    ),
  );
}

class CheckRow extends StatelessWidget {
  const CheckRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChange,
    required this.onGuide,
    this.detail,
    this.compact = false,
  });
  final String title;
  final String? detail;
  final Answer? value;
  final ValueChanged<Answer> onChange;
  final VoidCallback onGuide;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final question = Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: _navy,
                  fontSize: compact ? 13 : 15,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (detail != null) ...[
                const SizedBox(height: 4),
                Text(
                  detail!,
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          tooltip: 'Repère : $title',
          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          padding: EdgeInsets.zero,
          iconSize: 19,
          onPressed: onGuide,
          icon: const Icon(Icons.info_outline, color: _blue),
        ),
      ],
    );
    final buttons = Wrap(
      spacing: 5,
      runSpacing: 1,
      children: [
        for (final a in Answer.values)
          Semantics(
            selected: value == a,
            child: OutlinedButton(
              onPressed: () => onChange(a),
              style: OutlinedButton.styleFrom(
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                minimumSize: const Size(46, 44),
                visualDensity: VisualDensity.standard,
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                foregroundColor: value == a ? Colors.white : _navy,
                backgroundColor: value == a ? _blue : const Color(0xFFF6F9FF),
                side: BorderSide(color: value == a ? _blue : _border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: Text(
                switch (a) {
                  Answer.oui => 'Oui',
                  Answer.non => 'Non',
                  Answer.nonEvalue => 'Non évalué',
                },
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: compact ? 4 : 9),
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth >= 535
            ? Row(
                children: [
                  Expanded(child: question),
                  const SizedBox(width: 12),
                  buttons,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [question, buttons],
              ),
      ),
    );
  }
}
