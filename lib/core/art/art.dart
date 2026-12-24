import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/events/domain/event.dart';
import '../../features/external_events/domain/external_event.dart' show ExternalType;
import '../theme/tokens.dart';
import 'pictures.dart';
import 'scenes.dart';
import 'vector.dart';

/// The one shape of the identity: an arch, like a campus gate. Use it for event
/// pictures, the selected day, the account button, progress and results only.
BorderRadius archRadius(double width, {double foot = Corner.foot}) => BorderRadius.vertical(top: Radius.circular(width / 2), bottom: Radius.circular(foot));

class Arch extends StatelessWidget {
  const Arch({super.key, required this.width, required this.height, required this.child, this.foot = Corner.foot});
  final double width, height, foot;
  final Widget child;
  @override
  Widget build(BuildContext context) => SizedBox(width: width, height: height, child: ClipRRect(borderRadius: archRadius(width, foot: foot), child: child));
}

String artSource(EventType t) => switch (t) {
      EventType.workshop => ArtSource.workshop, EventType.exhibition => ArtSource.exhibition, EventType.cultural => ArtSource.cultural,
      EventType.volunteering => ArtSource.volunteering, EventType.sports => ArtSource.sports, EventType.competition => ArtSource.competition,
      EventType.lecture || EventType.other => ArtSource.lecture,
    };

EventType externalArt(ExternalType t) => switch (t) {
      ExternalType.competition || ExternalType.hackathon => EventType.competition, ExternalType.workshop => EventType.workshop, ExternalType.conference => EventType.lecture,
    };

/// The small picture of an event. Decoration: screen readers skip it.
class EventArt extends StatelessWidget {
  const EventArt(this.type, {super.key, this.cover, this.width = 56, this.height = 68});
  EventArt.of(Event e, {super.key, this.width = 56, this.height = 68}) : type = e.type, cover = e.coverUrl;
  final EventType type;
  final String? cover;
  final double width, height;
  @override
  Widget build(BuildContext context) => Arch(width: width, height: height, child: _Photo(cover, orElse: VectorDrawing(artSource(type), box: const Size(160, 200))));
}

/// The large picture. A club's own cover replaces the drawing.
class EventScene extends StatelessWidget {
  const EventScene(this.type, {super.key, this.cover, this.base});
  final EventType type;
  final String? cover;

  /// The colour the front row blends into.
  final Color? base;
  @override
  Widget build(BuildContext context) => _Photo(cover,
      orElse: VectorDrawing(sceneSource(type, base: base == null ? null : '#${(base!.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}'), box: const Size(390, 320)));
}

/// A step on the way to a hall: the founder's photo, or a drawing until there is one.
class PlaceArt extends StatelessWidget {
  const PlaceArt(this.kind, {super.key, this.photo, this.width = 56, this.height = 66, this.foot = 10});
  final PlaceKind kind;
  final String? photo;
  final double width, height, foot;
  @override
  Widget build(BuildContext context) => Arch(width: width, height: height, foot: foot,
      child: _Photo(photo, orElse: VectorDrawing(switch (kind) {
        PlaceKind.gate => PlaceSource.gate, PlaceKind.path => PlaceSource.path, PlaceKind.building => PlaceSource.library, PlaceKind.stairs => PlaceSource.stairs, PlaceKind.door => PlaceSource.door,
      }, box: const Size(300, 300))));
}

enum PlaceKind { gate, path, building, stairs, door }

class _Photo extends StatelessWidget {
  const _Photo(this.url, {required this.orElse});
  final String? url;
  final Widget orElse;
  @override
  Widget build(BuildContext context) => url == null
      ? orElse
      : ExcludeSemantics(child: CachedNetworkImage(imageUrl: url!, fit: BoxFit.cover, width: double.infinity, height: double.infinity, placeholder: (_, _) => orElse, errorWidget: (_, _, _) => orElse));
}
