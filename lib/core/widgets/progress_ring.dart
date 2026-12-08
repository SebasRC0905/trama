import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core_theme.dart';

// Un tramo del anillo: su valor y su color.
class RingSegment {
  final double valor;
  final Color color;
  const RingSegment(this.valor, this.color);
}

/// Anillo de progreso. Con un segmento muestra un porcentaje; con varios
/// funciona como gráfica de dona (por ejemplo, habilidades por estado).
class ProgressRing extends StatelessWidget {
  final List<RingSegment> segmentos;
  final double total;
  final double size;
  final double grosor;
  final Color pista;
  final Widget? centro;

  const ProgressRing({
    super.key,
    required this.segmentos,
    this.total = 1,
    this.size = 120,
    this.grosor = 12,
    this.pista = AppColors.primarioClaro,
    this.centro,
  });

  // TweenAnimationBuilder anima el anillo desde 0 hasta su valor al aparecer.
  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, avance, child) => CustomPaint(
          painter: _RingPainter(
            segmentos: segmentos,
            total: total,
            grosor: grosor,
            pista: pista,
            avance: avance,
          ),
          child: child,
        ),
        child: Center(child: centro),
      ),
    );
  }
}

// Dibuja el anillo a mano con Canvas: primero la pista gris y encima
// cada segmento como un arco.
class _RingPainter extends CustomPainter {
  final List<RingSegment> segmentos;
  final double total;
  final double grosor;
  final Color pista;
  final double avance;

  _RingPainter({
    required this.segmentos,
    required this.total,
    required this.grosor,
    required this.pista,
    required this.avance,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (size.shortestSide - grosor) / 2,
    );
    final pincel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, pincel..color = pista);
    if (total <= 0) return;

    final visibles = segmentos.where((s) => s.valor > 0).toList();
    // Con varios segmentos se deja un pequeño hueco para que no se encimen
    // los extremos redondeados.
    final hueco = visibles.length > 1 ? grosor / rect.width * 2.2 : 0.0;
    var inicio = -math.pi / 2;
    for (final s in visibles) {
      final barrido = (s.valor / total) * math.pi * 2 * avance;
      final dibujo = math.max(0.0, barrido - hueco);
      if (dibujo > 0) {
        canvas.drawArc(
          rect,
          inicio + hueco / 2,
          dibujo,
          false,
          pincel..color = s.color,
        );
      }
      inicio += barrido;
    }
  }

  // Solo vuelve a dibujar si cambió algún dato.
  @override
  bool shouldRepaint(_RingPainter old) =>
      old.avance != avance ||
      old.total != total ||
      old.segmentos != segmentos ||
      old.pista != pista;
}
