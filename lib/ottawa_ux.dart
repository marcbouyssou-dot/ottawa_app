// Keep the framework’s Material imports during the Ottawa V2 update.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'ottawa_rules.dart';
import 'ottawa_theme.dart';

const ottawaLogoAsset = 'web/icons/ottawa-512.png';

class OttawaLogo extends StatelessWidget {
  const OttawaLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * .24),
    child: Image.asset(
      ottawaLogoAsset,
      width: size,
      height: size,
      excludeFromSemantics: true,
    ),
  );
}

class OttawaHeader extends StatelessWidget implements PreferredSizeWidget {
  const OttawaHeader({super.key, this.subtitle, this.onMore});

  final String? subtitle;
  final VoidCallback? onMore;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    centerTitle: false,
    title: Row(
      children: [
        const OttawaLogo(key: ValueKey('ottawa-header-logo'), size: 36),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            subtitle ?? 'Ottawa',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
    actions: [
      if (onMore != null)
        IconButton(
          tooltip: 'À propos',
          onPressed: onMore,
          icon: const Icon(Icons.info_outline),
        ),
      const SizedBox(width: 8),
    ],
  );
}

class OttawaHome extends StatelessWidget {
  const OttawaHome({super.key, required this.onStart, required this.onMore});

  final VoidCallback onStart;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    // Fond Fragilité, avec les surfaces sombres Mes Km.
                    colors: dark
                        ? [const Color(0xFF1A1D23), const Color(0xFF242832)]
                        : [const Color(0xFFF5FAFF), const Color(0xFFE6F2FA)],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Align(child: OttawaLogo(size: 88)),
                      const SizedBox(height: 16),
                      Text(
                        'Ottawa',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Évaluer avant d'orienter",
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Cheville, médio-pied et genou',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: onStart,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 56),
                        ),
                        child: const Text('Commencer un examen'),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: onMore,
                        child: const Text('À propos'),
                      ),
                      Text(
                        'Recette · Données fictives uniquement',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ZoneTile extends StatelessWidget {
  const ZoneTile({
    super.key,
    required this.zone,
    required this.selected,
    required this.onTap,
  });

  final Zone zone;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final description = switch (zone) {
      Zone.cheville => 'Zone malléolaire',
      Zone.pied => 'Médio-pied',
      Zone.genou => 'Traumatisme du genou',
    };
    return Semantics(
      selected: selected,
      child: Card(
        color: selected ? colors.primaryContainer : colors.surface,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: SizedBox.square(
            dimension: 32,
            child: CustomPaint(
              painter: _ZoneSymbol(
                zone,
                selected ? colors.onPrimaryContainer : colors.primary,
              ),
            ),
          ),
          title: Text(
            zone.label,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(description),
          trailing: Icon(
            selected ? Icons.keyboard_arrow_down : Icons.chevron_right,
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}

class _ZoneSymbol extends CustomPainter {
  _ZoneSymbol(this.zone, this.color);
  final Zone zone;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final line = Paint()
      ..color = color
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
        final toes = Paint()..color = color;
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
      oldDelegate.zone != zone || oldDelegate.color != color;
}

class AssessmentPanel extends StatelessWidget {
  const AssessmentPanel({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          for (var index = 0; index < children.length; index++) ...[
            if (index > 0)
              Divider(
                height: 1,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            children[index],
          ],
        ],
      ),
    ),
  );
}

class CheckRow extends StatelessWidget {
  const CheckRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChange,
    this.onGuide,
  });

  final String title;
  final Answer? value;
  final ValueChanged<Answer> onChange;
  final VoidCallback? onGuide;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final question = Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        height: 1.16,
        fontWeight: FontWeight.w600,
      ),
    );
    final help = onGuide == null
        ? null
        : IconButton(
            tooltip: 'Repère : $title',
            onPressed: onGuide,
            icon: Icon(Icons.info_outline, size: 18, color: colors.primary),
            padding: EdgeInsets.zero,
          );
    final buttons = Wrap(
      spacing: 4,
      children: [
        for (final answer in Answer.values)
          Semantics(
            selected: value == answer,
            child: Tooltip(
              message: answer.label,
              child: OutlinedButton(
                onPressed: () => onChange(answer),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(touchHeight, touchHeight),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  foregroundColor: value == answer
                      ? colors.onPrimary
                      : colors.onSurface,
                  backgroundColor: value == answer
                      ? colors.primary
                      : colors.surface,
                  side: BorderSide(
                    color: value == answer ? colors.primary : colors.outline,
                  ),
                ),
                child: Text(answer == Answer.nonEvalue ? '?' : answer.label),
              ),
            ),
          ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: LayoutBuilder(
        builder: (context, box) {
          final largeText = MediaQuery.textScalerOf(context).scale(14) > 17;
          if (box.maxWidth < 315 || largeText) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: question),
                    ?help,
                  ],
                ),
                buttons,
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: question),
              ?help,
              const SizedBox(width: 4),
              buttons,
            ],
          );
        },
      ),
    );
  }
}
