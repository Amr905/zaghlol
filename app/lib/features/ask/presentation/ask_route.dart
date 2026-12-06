// T-417 (CHARTS-PLUS §4.5): opening Ask over a chart. Pushes S-50 on the same
// navigator as S-21 (the bottom bar stays), then asks the bound question on
// the app-wide chat, so the Zaghlol tab shows the same bubbles (one session).
// The question is answered on the phone: see `AskChatController._answer`.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/chart_ask_binding.dart';
import 'ask_chat_controller.dart';
import 'ask_screen.dart';

/// Pushes the Ask screen over [context]'s page and asks [binding]; [label] is
/// only the user's bubble. Completes when the screen is popped.
Future<void> openAskFromChart(
  BuildContext context,
  ChartAskBinding binding,
  String label,
) {
  // m-3: a second tap while the first push is open (or the chat is thinking)
  // is ignored.
  final nav = Navigator.of(context);
  if (_pushing[nav] ?? false) return Future<void>.value();
  _pushing[nav] = true;
  return nav
      .push(
        MaterialPageRoute<void>(
          builder: (_) => _AskFromChart(binding: binding, label: label),
        ),
      )
      .whenComplete(() => _pushing[nav] = false);
}

// Per navigator, so a test or tab that never pops can't block another.
final _pushing = Expando<bool>('askFromChartPushing');

class _AskFromChart extends ConsumerStatefulWidget {
  const _AskFromChart({required this.binding, required this.label});
  final ChartAskBinding binding;
  final String label;

  @override
  ConsumerState<_AskFromChart> createState() => _AskFromChartState();
}

class _AskFromChartState extends ConsumerState<_AskFromChart> {
  @override
  void initState() {
    super.initState();
    // After the first frame, so the bubble animates into a mounted screen.
    // Asked once: a rebuild never repeats it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(askChatProvider.notifier)
          .sendBound(widget.label, widget.binding);
    });
  }

  @override
  Widget build(BuildContext context) => const AskScreen(showBack: true);
}
