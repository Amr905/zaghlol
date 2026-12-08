// T-395: the entry points of S-28. [openRecap] is what the notification's
// deep link (T-397) and the Home banner call.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/recap_view_providers.dart';
import 'recap_list_screen.dart';
import 'recap_viewer.dart';

/// Opens the recap of the cycle that starts on [period] (`YYYY-MM-DD`); with
/// none, or one that is unknown, the newest recap not seen yet, else the
/// newest. With no recap at all it opens the (empty) list. A period with
/// several currencies opens on the primary currency's recap (FR-RCP-06).
Future<void> openRecap(BuildContext context, {String? period}) async {
  final container = ProviderScope.containerOf(context);
  // The story covers the tab bar and the Add button: root navigator.
  final navigator = Navigator.of(context, rootNavigator: true);
  List<RecapPeriod> list;
  try {
    list = await container.read(recapPeriodsProvider.future);
  } on Object {
    list = const [];
  }
  if (list.isEmpty) {
    await navigator.push<void>(
      MaterialPageRoute(builder: (_) => const RecapListScreen()),
    );
    return;
  }
  final picked = list.firstWhere(
    (p) => p.periodStart == period,
    orElse: () => list.firstWhere((p) => !p.seen, orElse: () => list.first),
  );
  await navigator.push<void>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => RecapViewerScreen(periodStart: picked.periodStart),
    ),
  );
}

/// Opens the list of recaps (the Trends row).
Future<void> openRecapList(BuildContext context) => Navigator.of(
  context,
  rootNavigator: true,
).push<void>(MaterialPageRoute(builder: (_) => const RecapListScreen()));
