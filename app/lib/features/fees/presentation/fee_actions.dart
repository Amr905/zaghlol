// T-391 (FR-FEE-04): the user's fee choices from S-12. Each goes through
// FeesRepository (never SQL in a widget), then refreshes what reads fees.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../transactions/presentation/detail/txn_detail_providers.dart';
import '../data/fees_providers.dart';
import 'fee_type_sheet.dart';

Future<void> _finish(
  BuildContext context,
  WidgetRef ref,
  String id,
  Future<bool> Function() write,
  String Function(AppLocalizations) done,
) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  var ok = false;
  try {
    ok = await write();
  } on Object {
    ok = false;
  }
  ref.read(feesBumpProvider.notifier).bump();
  ref.invalidate(txnDetailProvider(id));
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(content: Text(ok ? done(l) : l.commonErrorSaveFailed)),
    );
}

/// "Mark as a fee": asks for the type, then marks the expense.
Future<void> markAsFeeFlow(
  BuildContext context,
  WidgetRef ref,
  String id,
) async {
  final type = await pickFeeType(context);
  if (type == null || !context.mounted) return;
  final repo = await ref.read(feesRepositoryProvider.future);
  if (!context.mounted) return;
  await _finish(
    context,
    ref,
    id,
    () => repo.markAsFee(id, type),
    (l) => l.transactionsDetailFeeMarked,
  );
}

/// "Change fee type" on a fee row or a fee note.
Future<void> changeFeeTypeFlow(
  BuildContext context,
  WidgetRef ref,
  String id,
  String current,
) async {
  final type = await pickFeeType(context, current: current);
  if (type == null || type == current || !context.mounted) return;
  final repo = await ref.read(feesRepositoryProvider.future);
  if (!context.mounted) return;
  await _finish(
    context,
    ref,
    id,
    () => repo.setType(id, type),
    (l) => l.transactionsDetailFeeMarked,
  );
}

/// "Not a fee": a fee row becomes a plain expense again, a note is removed.
Future<void> unmarkFeeFlow(
  BuildContext context,
  WidgetRef ref,
  String id, {
  required bool isRow,
}) async {
  final repo = await ref.read(feesRepositoryProvider.future);
  if (!context.mounted) return;
  await _finish(
    context,
    ref,
    id,
    () => isRow ? repo.unmarkFee(id) : repo.removeNote(id),
    (l) => l.transactionsDetailFeeUnmarked,
  );
}
