import 'package:flutter/widgets.dart';

/// The smallest width with room for a customer list beside a ledger.
const _twoColumnWidth = 720.0;

/// Leaves out phones held sideways, which are wide enough but too short.
const _tabletShortestSide = 600.0;

/// Whether to use the space of a tablet for two columns.
bool hasRoomForTwoColumns(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return size.width >= _twoColumnWidth &&
      size.shortestSide >= _tabletShortestSide;
}
