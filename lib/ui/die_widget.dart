import 'dart:math';

import 'package:flutter/material.dart';

/// Vértices de cada dado dentro de un cuadrado de lado [s]. Null = círculo.
List<Offset>? _points(int sides, double s) {
  final c = s / 2;
  final r = c * 0.92;
  List<Offset> poly(int n, double start) => [
        for (var i = 0; i < n; i++)
          Offset(c + r * cos(start + 2 * pi * i / n), c + r * sin(start + 2 * pi * i / n)),
      ];
  switch (sides) {
    case 4:
      return poly(3, -pi / 2);
    case 6:
      return poly(4, -pi / 4);
    case 8:
      return poly(4, -pi / 2);
    case 10:
    case 100:
      return [
        Offset(c, c - r),
        Offset(c + r * 0.92, c - r * 0.12),
        Offset(c, c + r),
        Offset(c - r * 0.92, c - r * 0.12),
      ];
    case 12:
      return poly(5, -pi / 2);
    case 20:
      return poly(6, -pi / 2);
  }
  return null;
}

Path _outline(int sides, double s) {
  final pts = _points(sides, s);
  final path = Path();
  if (pts == null) {
    path.addOval(Rect.fromCircle(center: Offset(s / 2, s / 2), radius: s / 2 * 0.92));
  } else {
    path.addPolygon(pts, true);
  }
  return path;
}

class _DiePainter extends CustomPainter {
  _DiePainter(this.sides, this.fill, this.stroke);
  final int sides;
  final Color fill;
  final Color stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final s = min(size.width, size.height);
    final c = s / 2;
    final center = Offset(c, c);
    final path = _outline(sides, s);
    final pts = _points(sides, s);

    // Base con degradado de luz (arriba a la izquierda) a sombra (abajo a la derecha).
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(fill, Colors.white, 0.35)!,
            fill,
            Color.lerp(fill, Colors.black, 0.22)!,
          ],
        ).createShader(Rect.fromLTWH(0, 0, s, s)),
    );

    canvas.save();
    canvas.clipPath(path);

    // Caras: cada triángulo centro-arista recibe más o menos luz según hacia dónde mira.
    if (pts != null) {
      const light = Offset(-0.7071, -0.7071);
      for (var i = 0; i < pts.length; i++) {
        final a = pts[i];
        final b = pts[(i + 1) % pts.length];
        final mid = (a + b) / 2 - center;
        final len = mid.distance == 0 ? 1.0 : mid.distance;
        final l = (mid.dx / len) * light.dx + (mid.dy / len) * light.dy;
        final tint = l > 0
            ? Colors.white.withAlpha((l * 70).round())
            : Colors.black.withAlpha((-l * 55).round());
        canvas.drawPath(
          Path()
            ..moveTo(center.dx, center.dy)
            ..lineTo(a.dx, a.dy)
            ..lineTo(b.dx, b.dy)
            ..close(),
          Paint()..color = tint,
        );
      }
    }

    // Brillo suave.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, s, s),
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.45, -0.55),
          radius: 0.7,
          colors: [Colors.white.withAlpha(95), Colors.white.withAlpha(0)],
        ).createShader(Rect.fromLTWH(0, 0, s, s)),
    );
    canvas.restore();

    // Aristas interiores.
    final thin = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = max(1.2, s * 0.02)
      ..color = stroke.withAlpha(140);
    if (pts != null) {
      for (final p in pts) {
        canvas.drawLine(center, p, thin..color = stroke.withAlpha(70));
      }
      thin.color = stroke.withAlpha(150);
    }
    Path inner(int n, double rad, double start) {
      final p = Path();
      for (var i = 0; i < n; i++) {
        final o = Offset(c + rad * cos(start + 2 * pi * i / n), c + rad * sin(start + 2 * pi * i / n));
        if (i == 0) {
          p.moveTo(o.dx, o.dy);
        } else {
          p.lineTo(o.dx, o.dy);
        }
      }
      return p..close();
    }

    if (sides == 20) {
      canvas.drawPath(inner(3, c * 0.58, -pi / 2), thin);
    } else if (sides == 12) {
      canvas.drawPath(inner(5, c * 0.5, pi / 2), thin);
    } else if (sides == 8) {
      canvas.drawLine(Offset(c - c * 0.92, c), Offset(c + c * 0.92, c), thin);
    } else if (sides == 10 || sides == 100) {
      canvas.drawLine(Offset(c, c - c * 0.92), Offset(c, c + c * 0.92), thin);
    }

    // Contorno.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = max(2, s * 0.045)
        ..color = stroke,
    );
  }

  @override
  bool shouldRepaint(_DiePainter old) =>
      old.sides != sides || old.fill != fill || old.stroke != stroke;
}

/// Un dado dibujado con su etiqueta centrada. El texto nunca se parte en dos líneas.
class DieShape extends StatelessWidget {
  const DieShape({
    super.key,
    required this.sides,
    required this.label,
    this.size = 64,
    this.angle = 0,
    this.color,
    this.glow = false,
  });

  final int sides;
  final String label;
  final double size;
  final double angle;
  final Color? color;

  /// Halo de color alrededor del dado (para 20 y 1 naturales al detenerse).
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final stroke = color ?? cs.primary;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (glow)
            Positioned.fill(
              child: Transform.scale(
                scale: 1.15,
                child: CustomPaint(
                  painter: _GlowPainter(sides, stroke.withAlpha(150), size * 0.12),
                ),
              ),
            ),
          Transform.rotate(
            angle: angle,
            child: CustomPaint(
              size: Size(size, size),
              painter: _DiePainter(sides, cs.primaryContainer, stroke),
            ),
          ),
          Transform.rotate(
            angle: angle,
            child: Padding(
              padding: EdgeInsets.all(size * 0.24),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: size * 0.34,
                    fontWeight: FontWeight.w800,
                    color: cs.onPrimaryContainer,
                    shadows: [
                      Shadow(
                        color: Colors.black.withAlpha(60),
                        blurRadius: size * 0.04,
                        offset: Offset(0, size * 0.015),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowPainter extends CustomPainter {
  _GlowPainter(this.sides, this.color, this.blur);
  final int sides;
  final Color color;
  final double blur;

  @override
  void paint(Canvas canvas, Size size) {
    final s = min(size.width, size.height);
    canvas.drawPath(
      _outline(sides, s),
      Paint()
        ..color = color
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
    );
  }

  @override
  bool shouldRepaint(_GlowPainter old) =>
      old.sides != sides || old.color != color || old.blur != blur;
}

/// Botón de dado para elegir qué dado tirar.
class DieButton extends StatelessWidget {
  const DieButton({super.key, required this.sides, required this.onPressed});
  final int sides;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onPressed,
      radius: 40,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: DieShape(sides: sides, label: 'd$sides', size: 64),
      ),
    );
  }
}

/// Dado que cae, rebota tres veces girando en 3D y se detiene en [value].
class RollingDie extends StatefulWidget {
  const RollingDie({
    super.key,
    required this.sides,
    required this.value,
    required this.animate,
    required this.size,
    this.color,
    this.glow = false,
    this.onDone,
  });

  final int sides;
  final int value;
  final bool animate;
  final double size;
  final Color? color;
  final bool glow;
  final VoidCallback? onDone;

  @override
  State<RollingDie> createState() => _RollingDieState();
}

class _RollingDieState extends State<RollingDie> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _c.addStatusListener((s) {
        if (s == AnimationStatus.completed) widget.onDone?.call();
      });
      _c.forward();
    } else {
      // Sin animación: el dado queda quieto y se avisa una sola vez, después del frame
      // (avisar durante el build hacía saltar un error en la ventana de la tirada).
      _c.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onDone?.call();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    return SizedBox(
      width: size * 1.5,
      height: size * 1.7,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final v = _c.value;
          final done = v >= 1;
          // Tres rebotes cada vez más bajos; el último termina en el suelo.
          final bounce = done ? 0.0 : pow(sin(v * 3 * pi).abs(), 0.8) * pow(1 - v, 1.6);
          final lift = bounce * size * 0.75;
          final eased = Curves.easeOutCubic.transform(v);
          final spin = (1 - eased) * 5 * pi;
          final tiltX = (1 - eased) * 2.2 * pi;
          final tiltY = (1 - eased) * 1.6 * pi;
          // Al final el dado "cae" con un pequeño golpe de escala.
          final settle = v > 0.86 ? sin((v - 0.86) / 0.14 * pi) * 0.1 : 0.0;
          // Los números cambian cada vez más despacio hasta fijarse.
          final shown = (done || v > 0.82)
              ? widget.value
              : Random((pow(v, 0.55) * 26).floor() * 7 + widget.sides).nextInt(widget.sides) + 1;
          final matrix = Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateX(tiltX)
            ..rotateY(tiltY)
            ..rotateZ(spin)
            ..scaleByDouble(1 + settle + 0.08 * bounce, 1 + settle + 0.08 * bounce,
                1 + settle + 0.08 * bounce, 1);
          return Stack(
            alignment: Alignment.center,
            children: [
              // Sombra en el suelo: se encoge y se aclara cuando el dado está en el aire.
              Positioned(
                bottom: size * 0.06,
                child: Opacity(
                  opacity: (0.35 * (1 - bounce)).clamp(0.0, 0.35),
                  child: Container(
                    width: size * (0.9 - 0.35 * bounce),
                    height: size * 0.14,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(size),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: size * 0.2 + lift,
                child: Transform(
                  alignment: Alignment.center,
                  transform: matrix,
                  child: DieShape(
                    sides: widget.sides,
                    label: '$shown',
                    size: size,
                    color: done ? widget.color : null,
                    glow: done && widget.glow,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
