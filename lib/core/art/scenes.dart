import '../../features/events/domain/event.dart' show EventType;

/// The large picture on the main card and at the top of an event: arches inside
/// arches, the event in the light, the audience in front. 390 x 320.
///
/// [base] is the colour of the surface below the picture. The front row takes
/// it, so the picture and the text become one piece.
String sceneSource(EventType type, {String? base}) {
  final s = switch (type) {
    EventType.workshop => _workshop,
    EventType.cultural => _cultural,
    EventType.exhibition => _exhibition,
    EventType.volunteering => _volunteering,
    EventType.sports => _sports,
    EventType.competition => _competition,
    EventType.lecture || EventType.other => _lecture,
  };
  final front = base ?? s.front;
  return '<rect width="390" height="320" fill="${s.arches[0]}"/>'
      '<path d="M7 320 V196 A188 188 0 0 1 383 196 V320 Z" fill="${s.arches[1]}"/>'
      '<path d="M41 320 V198 A154 154 0 0 1 349 198 V320 Z" fill="${s.arches[2]}"/>'
      '<path d="M74 320 V200 A121 121 0 0 1 316 200 V320 Z" fill="${s.arches[3]}"/>'
      '<path d="M105 320 V202 A90 90 0 0 1 285 202 V320 Z" fill="${s.arches[4]}"/>'
      '${s.stage}'
      '${_short(22, 258, 1, s.back)}${_long(70, 266, 1.05, s.back)}${_short(330, 262, 1.05, s.back)}${_long(376, 256, 1, s.back)}'
      '${_short(46, 284, 1.2, front)}${_long(112, 290, 1.25, front)}${_short(180, 294, 1.2, front)}${_long(246, 290, 1.25, front)}${_short(306, 292, 1.2, front)}${_long(360, 284, 1.2, front)}'
      '<rect y="304" width="390" height="16" fill="$front"/>';
}

class _Scene {
  const _Scene(this.arches, this.stage, {required this.back, required this.front});

  /// From the outside in. The last one is the light.
  final List<String> arches;
  final String stage, back, front;
}

String _short(num x, num y, num s, String c) =>
    '<g transform="translate($x $y) scale($s)" fill="$c"><circle r="15"/><path d="M-6 8 H6 V22 H-6 Z M-34 60 C-34 30 -20 21 0 21 C20 21 34 30 34 60 Z"/></g>';
String _long(num x, num y, num s, String c) =>
    '<path transform="translate($x $y) scale($s)" d="M-34 60 C-34 34 -24 26 -19 18 C-22 -8 -14 -19 0 -19 C14 -19 22 -8 19 18 C24 26 34 34 34 60 Z" fill="$c"/>';

/// Someone standing, short hair. The head is at 0,0 and the feet are hidden by the audience.
String _man(num x, num y, String skin, String shirt) => '<g transform="translate($x $y)">'
    '<circle r="13" fill="$skin"/><path d="M-14 -2 C-15 -18 15 -18 14 -2 C8 -8 -6 -8 -14 -2 Z" fill="#14171F"/>'
    '<path d="M-19 92 V40 C-19 24 -10 17 0 17 C10 17 19 24 19 40 V92 Z" fill="$shirt"/></g>';

/// Someone standing, with a headscarf.
String _woman(num x, num y, String skin, String scarf, String dress) => '<g transform="translate($x $y)">'
    '<path d="M-19 108 V44 C-19 28 -11 21 0 21 C11 21 19 28 19 44 V108 Z" fill="$dress"/>'
    '<path d="M-16 10 C-19 -14 -8 -21 0 -21 C8 -21 19 -14 16 10 C19 18 22 22 23 30 C9 38 -9 38 -23 30 C-22 22 -19 18 -16 10 Z" fill="$scarf"/>'
    '<ellipse rx="9.5" ry="11.5" fill="$skin"/></g>';

final _workshop = _Scene(
  const ['#1B3262', '#223D75', '#2D4F92', '#5C84CF', '#C9D9F5'],
  '<path d="M150 206 L144 250 M186 206 L192 250" stroke="#1B3262" stroke-width="5"/><rect x="122" y="140" width="92" height="66" rx="5" fill="#1B3262"/>'
  // The target shows a security shield. The main club is Software Engineering, so the board shows code.
  '<path d="M150 158 L135 173 L150 188 M186 158 L201 173 L186 188 M174 154 L162 192" fill="none" stroke="#C9D9F5" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>'
  '${_man(246, 164, '#8A4B32', '#F0B557')}<path d="M232 196 L212 178" stroke="#F0B557" stroke-width="10" stroke-linecap="round"/><circle cx="210" cy="176" r="6" fill="#8A4B32"/>',
  back: '#152A54', front: '#1B3262',
);

const _cultural = _Scene(
  ['#5E1F10', '#7C2C18', '#9C3B23', '#DE7F5C', '#F8D8CA'],
  '<path d="M195 112 L132 262 H258 Z" fill="#FFF6EF"/><ellipse cx="195" cy="256" rx="62" ry="10" fill="#DE7F5C"/>'
  '<path d="M176 256 V192 C176 176 184 169 195 169 C206 169 214 176 214 192 V256 Z" fill="#1A6349"/>'
  '<path d="M179 158 C176 134 187 127 195 127 C203 127 214 134 211 158 C214 166 217 170 218 178 C204 186 186 186 172 178 C173 170 176 166 179 158 Z" fill="#0E4331"/>'
  '<ellipse cx="195" cy="148" rx="9.5" ry="11.5" fill="#C98A66"/><path d="M179 196 L170 214 L186 212" fill="none" stroke="#1A6349" stroke-width="9" stroke-linecap="round" stroke-linejoin="round"/>'
  '<path d="M180 203 L206 199 L210 215 L184 219 Z" fill="#FFFFFF"/><path d="M232 256 V178 L219 166" fill="none" stroke="#5E1F10" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>'
  '<circle cx="217" cy="164" r="7" fill="#5E1F10"/><path d="M220 257 H244" stroke="#5E1F10" stroke-width="5" stroke-linecap="round"/>',
  back: '#6B2413', front: '#4A170B',
);

final _exhibition = _Scene(
  const ['#3B2260', '#4A2C73', '#563680', '#9A78C4', '#E4D8F0'],
  '<path d="M176 206 L166 258 M206 206 L216 258" stroke="#3B2260" stroke-width="5" stroke-linecap="round"/>'
  '<rect x="142" y="134" width="98" height="74" rx="5" fill="#563680"/><rect x="150" y="142" width="82" height="58" fill="#F6F0FB"/>'
  '<circle cx="212" cy="158" r="8" fill="#9A78C4"/><path d="M150 200 L176 166 L194 188 L204 178 L232 200 Z" fill="#9A78C4"/>'
  '${_woman(134, 176, '#C98A66', '#8A203F', '#CC5F7C')}<path d="M147 222 L164 206" stroke="#CC5F7C" stroke-width="9" stroke-linecap="round"/><circle cx="166" cy="204" r="6" fill="#C98A66"/>'
  '${_man(258, 184, '#8A4B32', '#25427A')}',
  back: '#452A6B', front: '#2C1848',
);

final _volunteering = _Scene(
  const ['#0E4331', '#14533E', '#1A6349', '#57A783', '#CDE7D8'],
  '<path d="M105 256 C140 238 250 238 285 256 V320 H105 Z" fill="#1A6349"/>'
  '<path d="M184 250 V178" stroke="#0E4331" stroke-width="6" stroke-linecap="round"/><path d="M184 214 C184 188 160 178 138 182 C140 206 158 216 184 214 Z" fill="#57A783"/>'
  '<path d="M184 196 C184 164 206 150 230 154 C230 182 210 198 184 196 Z" fill="#1A6349"/>'
  '${_man(250, 180, '#8A4B32', '#25427A')}<path d="M238 214 L218 222" stroke="#25427A" stroke-width="10" stroke-linecap="round"/>'
  '<path d="M196 216 H216 V236 H200 Z M200 222 L186 214" fill="#5C84CF" stroke="#5C84CF" stroke-width="4" stroke-linejoin="round"/><circle cx="216" cy="222" r="6" fill="#8A4B32"/>'
  '${_woman(128, 192, '#C98A66', '#0E4331', '#9C3B23')}',
  back: '#124B38', front: '#0A3325',
);

final _sports = _Scene(
  const ['#073A42', '#0A4852', '#0E5661', '#4E9AA6', '#C8E6E9'],
  '${_man(142, 168, '#C98A66', '#8A203F')}<path d="M156 202 L176 188" stroke="#8A203F" stroke-width="10" stroke-linecap="round"/><path d="M176 188 L183 178" stroke="#073A42" stroke-width="6" stroke-linecap="round"/><circle cx="188" cy="168" r="13" fill="#0E5661"/>'
  '${_man(256, 172, '#8A4B32', '#25427A')}<path d="M243 206 L230 196" stroke="#25427A" stroke-width="10" stroke-linecap="round"/><circle cx="226" cy="190" r="11" fill="#DE7F5C"/>'
  '<circle cx="207" cy="146" r="6" fill="#FFFFFF"/><path d="M114 236 H276 V246 H114 Z" fill="#0E5661"/><path d="M195 236 V220 M130 246 V276 M260 246 V276" stroke="#073A42" stroke-width="5"/>',
  back: '#09444D', front: '#052C33',
);

final _competition = _Scene(
  const ['#5C122A', '#741A35', '#8A203F', '#CC5F7C', '#F6D2DA'],
  '${_man(142, 188, '#C98A66', '#25427A')}${_woman(248, 194, '#8A4B32', '#303B57', '#5C84CF')}${_man(195, 164, '#8A4B32', '#1A6349')}'
  '<path d="M181 196 L176 150 M209 196 L214 150" stroke="#1A6349" stroke-width="9" stroke-linecap="round"/><circle cx="176" cy="146" r="6" fill="#8A4B32"/><circle cx="214" cy="146" r="6" fill="#8A4B32"/>'
  '<path d="M181 122 H209 C209 138 203 144 198 146 V152 H206 V158 H184 V152 H192 V146 C187 144 181 138 181 122 Z" fill="#F0B557"/><path d="M181 126 H174 C174 136 180 138 184 138 M209 126 H216 C216 136 210 138 206 138" fill="none" stroke="#F0B557" stroke-width="4"/>'
  '<path d="M168 224 H222 V300 H168 Z" fill="#8A203F"/><path d="M114 244 H168 V300 H114 Z M222 250 H276 V300 H222 Z" fill="#CC5F7C"/>',
  back: '#671630', front: '#460C1F',
);

final _lecture = _Scene(
  const ['#1F273B', '#283149', '#303B57', '#7F8CAB', '#DADFEA'],
  '<rect x="128" y="134" width="92" height="66" rx="5" fill="#303B57"/><path d="M142 154 H190 M142 170 H206 M142 186 H176" stroke="#DADFEA" stroke-width="6" stroke-linecap="round"/>'
  '${_woman(248, 168, '#C98A66', '#25427A', '#5C84CF')}<path d="M224 218 H274 L268 286 H230 Z" fill="#8A4B32"/><path d="M218 212 H280 V222 H218 Z" fill="#6B3825"/>'
  '<path d="M236 212 L230 194" stroke="#14171F" stroke-width="3" stroke-linecap="round"/><circle cx="229" cy="192" r="4.5" fill="#14171F"/>',
  back: '#252E45', front: '#171D2D',
);
