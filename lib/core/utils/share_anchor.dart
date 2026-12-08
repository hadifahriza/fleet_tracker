/// Where on screen the share sheet should point, in logical pixels. iPads
/// need it; other platforms ignore it. A record rather than Flutter's `Rect`
/// so the domain stays pure Dart.
typedef ShareAnchor = ({double left, double top, double width, double height});
