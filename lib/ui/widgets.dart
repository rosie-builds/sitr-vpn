import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../core/theme.dart';
import '../models.dart';

class StateScope extends InheritedNotifier<AppState> {
  const StateScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<StateScope>();
    assert(scope != null, 'StateScope is missing above this widget');
    return scope!.notifier!;
  }
}

Color stateColor(TunnelState state) {
  switch (state) {
    case TunnelState.up:
      return Palette.mint;
    case TunnelState.connecting:
    case TunnelState.disconnecting:
      return Palette.amber;
    case TunnelState.error:
      return Palette.rose;
    case TunnelState.down:
      return const Color(0xFF7183AA);
  }
}

/// Two soft aurora blobs over near-black. Cheap enough to sit behind every page.
class AuroraBackground extends StatelessWidget {
  const AuroraBackground({super.key, required this.child, this.accent});

  final Widget child;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final tint = accent ?? Palette.violet;
    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: Palette.ink)),
        Positioned(
          top: -170,
          left: -110,
          child: _Blob(color: Palette.mint.withValues(alpha: 0.20), size: 360),
        ),
        Positioned(
          top: 60,
          right: -150,
          child: _Blob(color: tint.withValues(alpha: 0.26), size: 430),
        ),
        Positioned(
          bottom: -190,
          left: 30,
          child: _Blob(color: tint.withValues(alpha: 0.13), size: 400),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
            stops: const [0, 1],
          ),
        ),
      ),
    );
  }
}

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.accent,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final border = accent == null
        ? Palette.line
        : accent!.withValues(alpha: 0.38);
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.062),
            Colors.white.withValues(alpha: 0.018),
          ],
        ),
        border: Border.all(color: border),
      ),
      child: child,
    );
    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: content),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
      child: Row(
        children: [
          Text(
            text,
            style: TextStyle(
              fontFamily: 'Plex',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Palette.muted.withValues(alpha: 0.95),
            ),
          ),
          const Spacer(),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 5),
          ],
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Plex',
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Live throughput line with a soft fill under it.
class Sparkline extends StatelessWidget {
  const Sparkline({super.key, required this.values, required this.color, this.height = 34});

  final List<double> values;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _SparkPainter(values: values, color: color)),
    );
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter({required this.values, required this.color});

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = LinearGradient(colors: [color.withValues(alpha: 0.65), color])
          .createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final data = values.isEmpty ? <double>[0] : values;
    final peak = data.reduce(math.max);
    final maxValue = peak <= 0 ? 1.0 : peak;
    final step = data.length <= 1 ? size.width : size.width / (data.length - 1);

    final path = Path();
    for (var i = 0; i < data.length; i++) {
      final x = step * i;
      final y = size.height - (data[i] / maxValue) * (size.height - 4) - 2;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        final prevX = step * (i - 1);
        final prevY = size.height - (data[i - 1] / maxValue) * (size.height - 4) - 2;
        final midX = (prevX + x) / 2;
        path.cubicTo(midX, prevY, midX, y, x, y);
      }
    }
    canvas.drawPath(path, paint);

    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.values != values || old.color != color;
}

/// The one control that matters: a big tap target that shows what the tunnel is doing.
class ConnectOrb extends StatefulWidget {
  const ConnectOrb({
    super.key,
    required this.state,
    required this.label,
    required this.hint,
    required this.onTap,
    this.size = 288,
  });

  final TunnelState state;
  final String label;
  final String hint;
  final VoidCallback onTap;
  final double size;

  @override
  State<ConnectOrb> createState() => _ConnectOrbState();
}

class _ConnectOrbState extends State<ConnectOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..repeat();

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = stateColor(widget.state);
    final isUp = widget.state == TunnelState.up;
    final isBusy = widget.state == TunnelState.connecting || widget.state == TunnelState.disconnecting;
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 700),
                width: widget.size * 0.62,
                height: widget.size * 0.62,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: isUp ? 0.42 : 0.16),
                      blurRadius: isUp ? 90 : 48,
                      spreadRadius: isUp ? 14 : 2,
                    ),
                  ],
                ),
              ),
              AnimatedBuilder(
                animation: _spin,
                builder: (context, _) => CustomPaint(
                  size: Size.square(widget.size),
                  painter: _RingPainter(
                    t: _spin.value,
                    color: color,
                    active: isUp,
                    busy: isBusy,
                  ),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                width: widget.size * 0.52,
                height: widget.size * 0.52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color.withValues(alpha: 0.30),
                      color.withValues(alpha: 0.06),
                    ],
                  ),
                  border: Border.all(color: color.withValues(alpha: 0.55), width: 1.4),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.power_settings_new_rounded,
                      size: 34,
                      color: color,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Palette.text,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.hint,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Plex',
                        fontSize: 11,
                        color: Palette.muted.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.t, required this.color, required this.active, required this.busy});

  final double t;
  final Color color;
  final bool active;
  final bool busy;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final base = size.width / 2;

    // Faint tick ring, like a dial.
    final tick = Paint()
      ..color = Colors.white.withValues(alpha: 0.10)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 72; i++) {
      final angle = (i / 72) * math.pi * 2;
      final outer = base - 6;
      final inner = outer - (i % 6 == 0 ? 7 : 3);
      canvas.drawLine(
        center + Offset(math.cos(angle) * inner, math.sin(angle) * inner),
        center + Offset(math.cos(angle) * outer, math.sin(angle) * outer),
        tick,
      );
    }

    // Three arcs that orbit at different speeds.
    final arcs = [
      (radius: base - 26, sweep: 1.15, speed: 1.0, width: 2.4, alpha: 0.85),
      (radius: base - 44, sweep: 0.7, speed: -0.6, width: 1.6, alpha: 0.5),
      (radius: base - 62, sweep: 1.9, speed: 0.35, width: 1.2, alpha: 0.3),
    ];
    for (final arc in arcs) {
      final start = t * math.pi * 2 * arc.speed;
      final rect = Rect.fromCircle(center: center, radius: arc.radius);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = arc.width
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: start,
          endAngle: start + arc.sweep,
          colors: [
            color.withValues(alpha: 0),
            color.withValues(alpha: arc.alpha),
            color.withValues(alpha: 0),
          ],
          transform: GradientRotation(start),
        ).createShader(rect);
      canvas.drawArc(rect, start, arc.sweep, false, paint);
    }

    if (active) {
      // Slow ripple: two rings that expand and fade, the "packets are flowing" cue.
      for (var i = 0; i < 2; i++) {
        final phase = (t + i * 0.5) % 1.0;
        final radius = (base - 30) + phase * 26;
        final paint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = color.withValues(alpha: (1 - phase) * 0.35);
        canvas.drawCircle(center, radius, paint);
      }
    }

    if (busy) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          colors: [color.withValues(alpha: 0), color],
          transform: GradientRotation(t * math.pi * 4),
        ).createShader(Rect.fromCircle(center: center, radius: base - 12));
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: base - 12),
        t * math.pi * 4,
        math.pi * 1.2,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.t != t || old.color != color || old.active != active;
}

/// Server row: monogram, name, endpoint, latency.
class ServerTile extends StatelessWidget {
  const ServerTile({
    super.key,
    required this.profile,
    required this.selected,
    required this.onTap,
    this.pingLabel,
    this.trailing,
  });

  final VpnProfile profile;
  final bool selected;
  final VoidCallback onTap;
  final String? pingLabel;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Palette.mint : Palette.violet;
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      radius: 20,
      accent: selected ? Palette.mint : null,
      child: Row(
        children: [
          Monogram(label: profile.name, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Plex',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: Palette.text,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  profile.endpoint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Grotesk',
                    fontSize: 11.5,
                    color: Palette.muted.withValues(alpha: 0.95),
                  ),
                ),
              ],
            ),
          ),
          if (pingLabel != null) ...[
            const SizedBox(width: 8),
            Pill(label: pingLabel!, color: selected ? Palette.mint : Palette.muted),
          ],
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class Monogram extends StatelessWidget {
  const Monogram({super.key, required this.label, required this.color, this.size = 40});

  final String label;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final letter = label.trim().isEmpty ? '?' : label.trim().substring(0, 1);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.32),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withValues(alpha: 0.34), color.withValues(alpha: 0.10)],
        ),
        border: Border.all(color: color.withValues(alpha: 0.40)),
      ),
      child: Text(
        letter,
        style: TextStyle(
          fontFamily: 'Plex',
          fontSize: size * 0.42,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class NavBar extends StatelessWidget {
  const NavBar({
    super.key,
    required this.index,
    required this.items,
    required this.onSelect,
  });

  final int index;
  final List<({IconData icon, String label})> items;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Palette.surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Palette.line),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: i == index
                        ? LinearGradient(
                            colors: [
                              Palette.mint.withValues(alpha: 0.20),
                              Palette.violet.withValues(alpha: 0.18),
                            ],
                          )
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        items[i].icon,
                        size: 20,
                        color: i == index ? Palette.mint : Palette.muted,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        items[i].label,
                        style: TextStyle(
                          fontFamily: 'Plex',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: i == index ? Palette.text : Palette.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
