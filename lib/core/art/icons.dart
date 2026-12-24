import 'package:material_ui/material_ui.dart';

import 'vector.dart';

/// Line icons of the chosen design, 24 x 24. They follow [IconTheme] like any icon.
enum GateIcon {
  homeFilled('<path d="M4 21V11a8 8 0 0116 0v10h-5.5v-6a2.5 2.5 0 00-5 0v6z" fill="currentColor"/>'),
  home('<path d="M4 21V11a8 8 0 0116 0v10h-5.5v-6a2.5 2.5 0 00-5 0v6z" LINE/>'),
  map('<path d="M9 4L3.5 6.5v13L9 17l6 3 5.5-2.5v-13L15 7zM9 4v13M15 7v13" LINE/>'),
  calendar('<rect x="4" y="5" width="16" height="15" rx="3" LINE/><path d="M4 10h16M8.5 3v4M15.5 3v4" LINE/>'),
  inbox('<path d="M4 13l2.5-8h11L20 13v6H4zM4 13h5l1 3h4l1-3h5" LINE/>'),
  people('<circle cx="9" cy="8" r="3.5" LINE/><path d="M3 20c0-4 2.5-6 6-6s6 2 6 6M15.5 4.8a3.5 3.5 0 010 6.4M17 14.4c2.5.6 4 2.5 4 5.6" LINE/>'),
  review('<rect x="4" y="4" width="16" height="16" rx="4" LINE/><path d="M8.5 12.2l2.500 2.500 4.500-5" LINE/>'),
  person('<circle cx="12" cy="8" r="4" LINE/><path d="M4.5 20.500c0-4.500 3-6.500 7.500-6.500s7.500 2 7.500 6.500" LINE/>'),
  search('<circle cx="11" cy="11" r="6.5" LINE/><path d="M16 16l4.5 4.5" LINE/>'),
  scan('<path d="M4 8V4h4M16 4h4v4M20 16v4h-4M8 20H4v-4M8 12h8" LINE/>'),
  walk('<circle cx="13" cy="4.5" r="1.8" LINE/><path d="M9 21l2.5-6L9.5 12.5 10.5 8 7 10v3M10.5 8l3 1.5 1.5 2.5 2.5.7M11.5 15l3 2.5 1 3.5" LINE/>'),
  check('<path d="M5 12.5l4.5 4.5L19 7.5" LINE/>'),
  close('<path d="M6 6l12 12M18 6L6 18" LINE/>'),
  warning('<path d="M12 4L2.8 19.500h18.400zM12 10v4.500M12 17.200v.1" LINE/>'),
  minus('<path d="M6 12h12" LINE/>'),
  plus('<path d="M6 12h12M12 6v12" LINE/>'),
  // These two point the reading way, so they turn around in Arabic.
  back('<path d="M19 12H5M11 6l-6 6 6 6" LINE/>', turns: true),
  forward('<path d="M10 6l6 6-6 6" LINE/>', turns: true);

  const GateIcon(this._source, {this.turns = false});
  final String _source;
  final bool turns;
  String source(double weight) => _source.replaceAll('LINE', 'fill="none" stroke="currentColor" stroke-width="$weight" stroke-linecap="round" stroke-linejoin="round"');
}

class LineIcon extends StatelessWidget {
  const LineIcon(this.icon, {super.key, this.size, this.weight = 2, this.color});
  final GateIcon icon;
  final double? size;
  final double weight;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final t = IconTheme.of(context), s = size ?? t.size ?? 24;
    final drawing = SizedBox.square(dimension: s, child: VectorDrawing(icon.source(weight), box: const Size.square(24), fit: BoxFit.contain, alignment: Alignment.center, color: color ?? t.color));
    return icon.turns && Directionality.of(context) == TextDirection.rtl ? Transform.flip(flipX: true, child: drawing) : drawing;
  }
}
