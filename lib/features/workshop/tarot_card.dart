import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Numbers match the illustrations and the persisted coverId on each card.
enum StarCover {
  ram(1, Color(0xffffe4db), Color(0xff8a3b3a)),
  bull(2, Color(0xfff8efcc), Color(0xff704124)),
  twins(3, Color(0xffe0f4f1), Color(0xff384576)),
  crab(4, Color(0xffdef3f8), Color(0xff764053), height: 1035),
  lion(5, Color(0xffffebcc), Color(0xff7a4429)),
  wheat(6, Color(0xffdcf3eb), Color(0xff305f5e), height: 1035),
  scales(7, Color(0xffffe4e9), Color(0xff753950), height: 1035),
  scorpion(8, Color(0xfff3e6f3), Color(0xff69365a)),
  archer(9, Color(0xffffe7d0), Color(0xff82402a)),
  goat(10, Color(0xfff1e6da), Color(0xff573739), height: 1036),
  waterBearer(11, Color(0xffe0f2f2), Color(0xff32566b), height: 1035),
  fish(12, Color(0xffe4ebff), Color(0xff354981)),
  dinosaur(13, Color(0xfff2f3ce), Color(0xff586336), height: 1036);

  const StarCover(this.number, this.tint, this.ink, {this.height = 1062});
  final int number, height;
  double get aspect => 708 / height;
  final Color tint, ink;
  String get asset => 'assets/workshop/covers/$number.webp';

  static StarCover resolve(Object? number, int slot) =>
      values.where((c) => c.number == number).firstOrNull ??
      values[slot % values.length];

  Widget illustration() => Image.asset(
    asset,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
    filterQuality: FilterQuality.medium,
  );
}

/// Shared by the welcome fan and the overview, including the paper edge.
class StarCoverArt extends StatelessWidget {
  const StarCoverArt(this.cover, {super.key, this.reverse});
  // Reserve equal slots for the deck, then fit the paper to each illustration.
  static const aspect = 2 / 3;
  final StarCover cover;
  final Widget? reverse;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: aspect,
    child: Center(
      child: AspectRatio(
        aspectRatio: cover.aspect,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            color: cover.tint,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .12),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(11)),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: cover.ink.withValues(alpha: .16)),
            ),
            child: reverse ?? cover.illustration(),
          ),
        ),
      ),
    ),
  );
}

class StarCoverFan extends StatelessWidget {
  const StarCoverFan({super.key});

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: SizedBox(
      width: 264,
      height: 184,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _FanCard(-1, StarCover.bull),
          _FanCard(1, StarCover.fish),
          _FanCard(0, StarCover.crab),
        ],
      ),
    ),
  );
}

class _FanCard extends StatelessWidget {
  const _FanCard(this.side, this.cover);
  final int side;
  final StarCover cover;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(side * 64, side == 0 ? -7 : 10),
    child: Transform.rotate(
      angle: side * .24,
      child: SizedBox(width: 108, child: StarCoverArt(cover)),
    ),
  );
}

class TarotCard extends StatefulWidget {
  static const _gap = 10.0;
  static const _captionHeight = 42.0;
  static const captionExtent = _gap + _captionHeight;

  const TarotCard({
    super.key,
    required this.cover,
    required this.title,
    required this.materials,
    required this.onTap,
  });

  final StarCover cover;
  final String title;
  final List<String> materials;
  final VoidCallback onTap;

  @override
  State<TarotCard> createState() => _TarotCardState();
}

class _TarotCardState extends State<TarotCard> {
  bool flipped = false;

  @override
  Widget build(BuildContext context) {
    final cover = widget.cover;
    final flipLabel = flipped ? '看封面' : '看素材';
    return LayoutBuilder(
      builder: (context, box) {
        final short =
            box.maxWidth < 200 ||
            MediaQuery.textScalerOf(context).scale(12) > 16;
        return Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                label: flipped
                    ? '${widget.title}，${widget.materials.join('、')}'
                    : widget.title,
                button: true,
                child: InkWell(
                  onTap: widget.onTap,
                  borderRadius: BorderRadius.circular(12),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: flipped ? 1 : 0),
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 420),
                    curve: Curves.easeInOutCubic,
                    builder: (context, turn, _) {
                      final reverse = turn >= .5;
                      final angle = (reverse ? turn - 1 : turn) * math.pi;
                      return Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, .0012)
                          ..rotateY(angle),
                        child: StarCoverArt(
                          cover,
                          reverse: reverse
                              ? _MaterialFace(
                                  cover,
                                  widget.materials,
                                  compact: box.maxWidth < 175,
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: TarotCard._gap),
              Material(
                color: Color.lerp(Colors.white, cover.tint, .40),
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: cover.ink.withValues(alpha: .20)),
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: widget.onTap,
                        child: SizedBox(
                          height: TarotCard._captionHeight,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 9),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                widget.title,
                                maxLines: 1,
                                style: TextStyle(
                                  fontFamily: 'Ma Shan Zheng',
                                  fontFamilyFallback: const ['LXGW ZhenKai GB'],
                                  fontSize: 21,
                                  color: cover.ink,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 1,
                      height: 18,
                      child: ColoredBox(
                        color: cover.ink.withValues(alpha: .22),
                      ),
                    ),
                    if (short)
                      IconButton(
                        tooltip: flipLabel,
                        onPressed: _flip,
                        color: cover.ink,
                        icon: const Icon(Icons.flip_rounded, size: 18),
                      )
                    else
                      TextButton.icon(
                        onPressed: _flip,
                        style: TextButton.styleFrom(
                          foregroundColor: cover.ink,
                          minimumSize: const Size(0, TarotCard._captionHeight),
                          padding: const EdgeInsets.symmetric(horizontal: 11),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: const RoundedRectangleBorder(),
                          iconSize: 16,
                          textStyle: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        icon: const Icon(Icons.flip_rounded),
                        label: Text(flipLabel),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _flip() => setState(() => flipped = !flipped);
}

class _MaterialFace extends StatelessWidget {
  const _MaterialFace(this.cover, this.materials, {required this.compact});
  final StarCover cover;
  final List<String> materials;
  final bool compact;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [cover.tint, const Color(0xfffffdf8), cover.tint],
      ),
    ),
    child: CustomPaint(
      painter: _PaperFrame(cover.ink),
      child: FractionallySizedBox(
        widthFactor: .80,
        heightFactor: .80,
        child: Column(
          children: [
            if (!compact) ...[
              Icon(Icons.auto_awesome_rounded, size: 20, color: cover.ink),
              const SizedBox(height: 6),
            ],
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '采用素材',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: cover.ink,
                ),
              ),
            ),
            SizedBox(height: compact ? 6 : 12),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  primary: false,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 6,
                        runSpacing: compact ? 5 : 8,
                        children: [
                          for (final label
                              in materials.isEmpty ? const ['暂无素材'] : materials)
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: .88),
                                border: Border.all(
                                  color: cover.ink.withValues(alpha: .24),
                                ),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: compact ? 6 : 10,
                                  vertical: compact ? 3 : 5,
                                ),
                                child: Text(
                                  label,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: cover.ink,
                                    fontWeight: FontWeight.w600,
                                    fontSize: compact ? 13 : 14,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Inset corners echo the two fine lines around the illustrations.
class _PaperFrame extends CustomPainter {
  const _PaperFrame(this.ink);
  final Color ink;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ink.withValues(alpha: .62)
      ..style = PaintingStyle.stroke;
    for (final (inset, stroke) in [(.045, 1.5), (.062, .8)]) {
      final d = size.width * inset, r = size.width * .065;
      final w = size.width - d, h = size.height - d;
      canvas.drawPath(
        Path()
          ..moveTo(d + r, d)
          ..lineTo(w - r, d)
          ..quadraticBezierTo(w - r, d + r, w, d + r)
          ..lineTo(w, h - r)
          ..quadraticBezierTo(w - r, h - r, w - r, h)
          ..lineTo(d + r, h)
          ..quadraticBezierTo(d + r, h - r, d, h - r)
          ..lineTo(d, d + r)
          ..quadraticBezierTo(d + r, d + r, d + r, d)
          ..close(),
        paint..strokeWidth = stroke,
      );
    }
  }

  @override
  bool shouldRepaint(_PaperFrame oldDelegate) => ink != oldDelegate.ink;
}
