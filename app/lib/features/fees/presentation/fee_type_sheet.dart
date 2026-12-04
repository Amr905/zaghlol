// T-391 (FR-FEE-04): the sheet that picks a fee type. Returns the type code,
// or null when dismissed.

import 'package:flutter/material.dart';

import '../../../core/db/daos/fee_notes_dao.dart' show FeeTypeCode;
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/z_tokens.dart';
import '../../../core/ui/z_components.dart';
import 'fee_labels.dart';

Future<String?> pickFeeType(BuildContext context, {String? current}) {
  final l = AppLocalizations.of(context);
  return showZSheet<String>(
    context: context,
    title: l.transactionsDetailFeeTypePick,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final t in FeeTypeCode.values)
          ZListRow(
            key: Key('fee-type-$t'),
            title: feeTypeLabel(l, t),
            trailing: t == current
                ? Icon(Icons.check, color: ZColors.of(ctx).primary)
                : null,
            onTap: () => Navigator.of(ctx).pop(t),
          ),
      ],
    ),
  );
}
