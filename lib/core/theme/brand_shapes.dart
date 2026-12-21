import 'dart:math' as math;
import 'dart:ui';

/// Corazón estilizado de «Corazón de Luz», inspirado en el corazón de gules del
/// escudo de Tuluá. [width] es el ancho total; el alto es proporcional.
Path corazonHeartPath(Offset center, double width) {
  final w = width;
  final h = width * 0.94;
  final left = center.dx - w / 2;
  final top = center.dy - h / 2;
  return Path()
    ..moveTo(center.dx, top + h * 0.3)
    ..cubicTo(
      center.dx - w * 0.1,
      top + h * 0.06,
      left + w * 0.06,
      top + h * 0.12,
      left + w * 0.02,
      top + h * 0.36,
    )
    ..cubicTo(
      left + w * 0.0,
      top + h * 0.58,
      left + w * 0.24,
      top + h * 0.76,
      center.dx,
      top + h,
    )
    ..cubicTo(
      left + w * 0.76,
      top + h * 0.76,
      left + w,
      top + h * 0.58,
      left + w * 0.98,
      top + h * 0.36,
    )
    ..cubicTo(
      left + w * 0.94,
      top + h * 0.12,
      center.dx + w * 0.1,
      top + h * 0.06,
      center.dx,
      top + h * 0.3,
    )
    ..close();
}

/// Estrella de cuatro puntas (destello) usada como motivo de luz.
Path destelloPath(Offset center, double outer, {double innerFactor = 0.22}) {
  final inner = outer * innerFactor;
  final path = Path();
  for (var i = 0; i < 8; i++) {
    final radius = i.isEven ? outer : inner;
    final angle = -math.pi / 2 + i * math.pi / 4;
    final point = Offset(
      center.dx + math.cos(angle) * radius,
      center.dy + math.sin(angle) * radius,
    );
    if (i == 0) {
      path.moveTo(point.dx, point.dy);
    } else {
      path.lineTo(point.dx, point.dy);
    }
  }
  path.close();
  return path;
}

/// Hoja sencilla orientada desde [base] hacia [tip], con un ancho máximo
/// [width]. Útil para cafetales, cacaotales y guadua.
Path hojaPath(Offset base, Offset tip, double width) {
  final dx = tip.dx - base.dx;
  final dy = tip.dy - base.dy;
  final length = math.sqrt(dx * dx + dy * dy);
  if (length == 0) return Path();
  final nx = -dy / length;
  final ny = dx / length;
  final mid = Offset(base.dx + dx * 0.48, base.dy + dy * 0.48);
  final control1 = Offset(mid.dx + nx * width, mid.dy + ny * width);
  final control2 = Offset(mid.dx - nx * width, mid.dy - ny * width);
  return Path()
    ..moveTo(base.dx, base.dy)
    ..quadraticBezierTo(control1.dx, control1.dy, tip.dx, tip.dy)
    ..quadraticBezierTo(control2.dx, control2.dy, base.dx, base.dy)
    ..close();
}
