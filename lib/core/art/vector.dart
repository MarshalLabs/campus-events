import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Draws the small vector format our pictures are written in: a subset of SVG
/// (rect, circle, ellipse, path, g) with plain colours. Pictures stay sharp at
/// any size and need no files.
class VectorDrawing extends StatelessWidget {
  const VectorDrawing(this.source, {super.key, required this.box, this.fit = BoxFit.cover, this.alignment = Alignment.bottomCenter, this.color});
  final String source;

  /// The size the drawing was made for.
  final Size box;
  final BoxFit fit;
  final Alignment alignment;

  /// Replaces `currentColor`.
  final Color? color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: CustomPaint(size: Size.infinite, painter: _VectorPainter(source, box, fit, alignment, color)));
}

class _VectorPainter extends CustomPainter {
  const _VectorPainter(this.source, this.box, this.fit, this.alignment, this.color);
  final String source;
  final Size box;
  final BoxFit fit;
  final Alignment alignment;
  final Color? color;
  static final _cache = <(String, Color?), ui.Picture>{};

  @override
  void paint(Canvas canvas, Size size) {
    final f = applyBoxFit(fit, box, size), scale = f.destination.width / f.source.width;
    final drawn = box * scale, at = alignment.inscribe(drawn, Offset.zero & size);
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(at.left, at.top)
      ..scale(scale)
      ..drawPicture(_cache.putIfAbsent((source, color), () => _record(source, color)))
      ..restore();
  }

  @override
  bool shouldRepaint(_VectorPainter o) => o.source != source || o.color != color || o.fit != fit || o.box != box;
}

final _tag = RegExp(r'<(/?)(\w+)([^>]*?)/?>'), _attribute = RegExp(r'([\w-]+)="([^"]*)"');

ui.Picture _record(String source, Color? current) {
  final recorder = ui.PictureRecorder(), canvas = Canvas(recorder);
  final groups = <Map<String, String>>[{}];
  Color parse(String v) => v == 'currentColor' ? current! : Color(0xFF000000 | int.parse(v.substring(1), radix: 16));
  for (final t in _tag.allMatches(source)) {
    if (t[1] == '/') {
      if (t[2] == 'g') {
        groups.removeLast();
        canvas.restore();
      }
      continue;
    }
    final own = {for (final a in _attribute.allMatches(t[3]!)) a[1]!: a[2]!};
    final all = {...groups.last, ...own}..remove('transform');
    double n(String k) => double.parse(own[k] ?? '0');
    canvas.save();
    if (own['transform'] case final m?) _transform(canvas, m);
    if (t[2] == 'g') {
      groups.add(all);
      continue; // restored at </g>
    }
    final path = switch (t[2]) {
      'rect' => Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(n('x'), n('y'), n('width'), n('height')), Radius.circular(n('rx')))),
      'circle' => Path()..addOval(Rect.fromCircle(center: Offset(n('cx'), n('cy')), radius: n('r'))),
      'ellipse' => Path()..addOval(Rect.fromCenter(center: Offset(n('cx'), n('cy')), width: n('rx') * 2, height: n('ry') * 2)),
      _ => vectorPath(own['d']!),
    };
    final fill = all['fill'] ?? (all.containsKey('stroke') ? 'none' : '#000000'), stroke = all['stroke'] ?? 'none';
    if (fill != 'none') canvas.drawPath(path, Paint()..color = parse(fill));
    if (stroke != 'none') {
      canvas.drawPath(
          all.containsKey('stroke-dasharray') ? _dots(path, all['stroke-dasharray']!) : path,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = parse(stroke)
            ..strokeWidth = double.parse(all['stroke-width'] ?? '1')
            ..strokeCap = all['stroke-linecap'] == 'round' ? StrokeCap.round : StrokeCap.butt
            ..strokeJoin = all['stroke-linejoin'] == 'round' ? StrokeJoin.round : StrokeJoin.miter);
    }
    canvas.restore();
  }
  return recorder.endRecording();
}

final _step = RegExp(r'(translate|scale|rotate)\(([^)]*)\)'), _number = RegExp(r'-?(?:\d+\.?\d*|\.\d+)');

void _transform(Canvas canvas, String m) {
  for (final s in _step.allMatches(m)) {
    final v = _number.allMatches(s[2]!).map((x) => double.parse(x[0]!)).toList();
    switch (s[1]) {
      case 'translate':
        canvas.translate(v[0], v.length > 1 ? v[1] : 0);
      case 'scale':
        canvas.scale(v[0], v.length > 1 ? v[1] : v[0]);
      default:
        canvas.translate(v[1], v[2]);
        canvas.rotate(v[0] * 3.1415926535 / 180);
        canvas.translate(-v[1], -v[2]);
    }
  }
}

Path _dots(Path path, String pattern) {
  final v = pattern.split(' ').map(double.parse).toList(), out = Path();
  for (final m in path.computeMetrics()) {
    for (var d = 0.0; d < m.length; d += v[0] + v[1]) {
      out.addPath(m.extractPath(d, d + v[0]), Offset.zero);
    }
  }
  return out;
}

final _command = RegExp(r'([A-Za-z])([^A-Za-z]*)');

/// Reads the `d` of an SVG path. Arc flags may be written together, as in "0 0116 0".
Path vectorPath(String d) {
  final p = Path();
  var x = 0.0, y = 0.0, startX = 0.0, startY = 0.0;
  (double, double)? bend; // The second control point of the last curve, which S continues.
  for (final c in _command.allMatches(d)) {
    final op = c[1]!, up = op.toUpperCase(), relative = op != up;
    final v = up == 'A' ? _arcNumbers(c[2]!) : _number.allMatches(c[2]!).map((m) => double.parse(m[0]!)).toList();
    if (up != 'C' && up != 'S') bend = null;
    double ax(double n) => relative ? x + n : n;
    double ay(double n) => relative ? y + n : n;
    switch (up) {
      case 'Z':
        p.close();
        (x, y) = (startX, startY);
      case 'H':
        for (final n in v) {
          p.lineTo(x = ax(n), y);
        }
      case 'V':
        for (final n in v) {
          p.lineTo(x, y = ay(n));
        }
      case 'M' || 'L':
        for (var i = 0; i < v.length; i += 2) {
          (x, y) = (ax(v[i]), ay(v[i + 1]));
          if (up == 'M' && i == 0) {
            p.moveTo(x, y);
            (startX, startY) = (x, y);
          } else {
            p.lineTo(x, y);
          }
        }
      case 'C':
        for (var i = 0; i < v.length; i += 6) {
          final e = (ax(v[i + 4]), ay(v[i + 5]));
          final b = (ax(v[i + 2]), ay(v[i + 3]));
          p.cubicTo(ax(v[i]), ay(v[i + 1]), b.$1, b.$2, e.$1, e.$2);
          bend = b;
          (x, y) = e;
        }
      case 'S':
        for (var i = 0; i < v.length; i += 4) {
          final e = (ax(v[i + 2]), ay(v[i + 3])), b = (ax(v[i]), ay(v[i + 1])), last = bend ?? (x, y);
          p.cubicTo(2 * x - last.$1, 2 * y - last.$2, b.$1, b.$2, e.$1, e.$2);
          bend = b;
          (x, y) = e;
        }
      case 'A':
        for (var i = 0; i < v.length; i += 7) {
          final e = Offset(ax(v[i + 5]), ay(v[i + 6]));
          p.arcToPoint(e, radius: Radius.elliptical(v[i], v[i + 1]), rotation: v[i + 2], largeArc: v[i + 3] == 1, clockwise: v[i + 4] == 1);
          (x, y) = (e.dx, e.dy);
        }
      default:
        throw FormatException('Unknown path command', d);
    }
  }
  return p;
}

List<double> _arcNumbers(String s) {
  final out = <double>[];
  for (var rest = s; ;) {
    rest = rest.replaceFirst(RegExp(r'^[\s,]+'), '');
    if (rest.isEmpty) return out;
    final flag = out.length % 7 == 3 || out.length % 7 == 4, m = flag ? rest[0] : _number.matchAsPrefix(rest)![0]!;
    out.add(double.parse(m));
    rest = rest.substring(m.length);
  }
}
