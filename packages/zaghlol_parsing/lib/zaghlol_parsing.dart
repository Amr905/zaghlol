/// Public API of the `zaghlol_parsing` package.
library;

export 'categorize/alias_matcher.dart';
export 'categorize/categorizer.dart';
export 'categorize/jaro_winkler.dart';
export 'categorize/keyword_scorer.dart';
export 'categorize/llm_eligibility.dart';
export 'categorize/types.dart';
export 'custom/custom_template.dart';
export 'fees/fee_type.dart';
export 'generic/generic_parser.dart' show parseGeneric;
export 'guard/capture_guard.dart';
export 'guard/guard_config.dart';
export 'guard/guard_policy.dart';
export 'guard/guard_types.dart';
export 'guard/guard_user_config.dart';
export 'guard/sender_rate_limiter.dart';
export 'generic/generic_policy.dart';
export 'generic/shape_signature.dart';
export 'generic/generic_template.dart';
export 'normalize/amount_parser.dart';
export 'pipeline/parse_result.dart';
export 'pipeline/parsing_pipeline.dart';
export 'registry/fixture_runner.dart';
export 'registry/guard_export.dart';
export 'registry/portable_regex.dart';
export 'registry/regex_safety.dart';
export 'registry/registry_issue.dart';
export 'registry/registry_lint.dart';
export 'registry/registry_loader.dart';
export 'registry/registry_models.dart';
export 'registry/registry_schema.dart'
    show registrySchemaVersion, maxRegistryFileBytes;
export 'registry/template_extractor.dart';
export 'normalize/currency_markers.dart';
export 'ocr/receipt_parser.dart'
    show ReceiptHints, receiptFallbackTemplateId, receiptLabelTemplateId;
export 'merchant/merchant_cleaner.dart';
export 'normalize/text_normalizer.dart';
export 'chat/ask_grammar.dart' show categoryAliases;
export 'chat/ask_parser.dart' show parseAskQuestion, maxAskEntities;
export 'chat/ask_types.dart';
export 'chat/llm/client_scrub.dart' show ClientScrub, scrubTokenTexts;
export 'chat/llm/mask_models.dart';
export 'chat/llm/number_words.dart' show numberWordValues, planNumberWords;
export 'chat/llm/plan.dart';
export 'chat/llm/plan_schema.g.dart';
export 'chat/llm/plan_validator.dart'
    show PlanTemplate, PlanValidation, PlanValidator;
export 'chat/llm/reference_masker.dart' show ReferenceMasker;
export 'chat/llm/template_grammar.dart' show TemplateGrammar;
export 'voice/voice_categorizer.dart';
export 'voice/voice_parser.dart' show parseVoicePhrase;
export 'voice/voice_types.dart';
export 'statements/pdf/ocr_fragments.dart';
export 'statements/pdf/pdf_text_types.dart';
export 'statements/pdf/statement_columns.dart';
export 'statements/pdf/statement_dates.dart';
export 'statements/pdf/statement_rows.dart';
export 'statements/pdf/statement_table.dart';

/// Stable, testable package marker.
const String packageName = 'zaghlol_parsing';
