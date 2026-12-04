// T-391: the words for a fee type (FR-FEE-01). Types are data; an unknown
// one reads as "Other fees".

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/db/daos/fee_notes_dao.dart' show FeeTypeCode;

String feeTypeLabel(AppLocalizations l, String type) => switch (type) {
  FeeTypeCode.fx => l.insightsFeesTypeFx,
  FeeTypeCode.atm => l.insightsFeesTypeAtm,
  FeeTypeCode.transfer => l.insightsFeesTypeTransfer,
  FeeTypeCode.wallet => l.insightsFeesTypeWallet,
  FeeTypeCode.card => l.insightsFeesTypeCard,
  FeeTypeCode.late => l.insightsFeesTypeLate,
  _ => l.insightsFeesTypeOther,
};
