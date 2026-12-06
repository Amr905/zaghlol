// T-417: negative proof 3 and FU-530, through the real LlmAskFlow with a fake
// transport on an encrypted database. Synthetic data only.
//
//  NEGATIVE PROOF 3 (tech spec 4.4 #3): the typed forms of the three chart
//    questions (Egyptian, MSA, English, Arabic-Indic digits) are answered by
//    the local engine first: AskLlmLocal, 0 sends, no mask-source load, even
//    with the helper on, consent given and quota left.
//  FU-530: a typed question no local intent matches, with a goal's name in it,
//    reaches the transport with the name masked like other entities. With the
//    goal names left out of MaskSources the same question sends the name.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/backend/backend_client.dart'
    show AbortSignal, AskPlanResponse;
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/db/daos/accounts_dao.dart';
import 'package:zaghlol/core/db/daos/settings_dao.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/llm/llm_consent.dart';
import 'package:zaghlol/core/llm/llm_feature.dart';
import 'package:zaghlol/core/llm/llm_gateway_client.dart';
import 'package:zaghlol/core/llm/llm_quota_snapshot.dart';
import 'package:zaghlol/core/settings/settings_repository.dart';
import 'package:zaghlol/features/ask/application/ask_engine.dart';
import 'package:zaghlol/features/ask/application/llm_ask_flow.dart';
import 'package:zaghlol/features/ask/data/llm_ask_client.dart';
import 'package:zaghlol/features/ask/data/mask_sources_drift.dart';
import 'package:zaghlol/features/ask/domain/ask_models.dart';
import 'package:zaghlol/features/ask/domain/llm_answer_models.dart';
import 'package:zaghlol/features/insights/data/chart_repository.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';
import 'package:zaghlol_parsing/zaghlol_parsing.dart';

import '../../../core/db/financial_fixtures.dart';

/// The fake transport: records what would be sent, never answers.
final class _Transport implements LlmAskClient {
  final List<String> sent = [];
  @override
  Future<AskPlanResponse> plan({
    required MaskResult masked,
    required LlmLang lang,
    required LlmTerms terms,
    AbortSignal? stop,
    bool forceNewKey = false,
  }) async {
    sent.add(masked.sentText);
    throw LlmOffline();
  }
}

const _terms = LlmTerms(provider: 'openai-luna', v: askLlmConsentVersion);

void main() {
  late EncryptedDb edb;
  late _Transport transport;
  late LlmAskFlow Function(
    Future<MaskSources> Function() sources, {
    AskEntities entities,
  })
  flowOf;
  var sourceLoads = 0;

  setUpAll(initDateFormatting);

  setUp(() async {
    edb = await EncryptedDb.open(background: false);
    transport = _Transport();
    sourceLoads = 0;
    await AccountsDao(edb.db).insert(account('acc1'));
    final repo = SettingsRepository(SettingsDao(edb.db), nowMs: () => 1);
    final consent = LlmConsentStore(repo, nowMs: () => 2);
    await consent.grant(LlmFeature.ask, _terms.provider, _terms.v);
    flowOf = (sources, {entities = AskEntities.none}) {
      final engine = AskEngine(
        charts: ChartRepository(edb.db),
        accounts: () async => [],
        cycleBudgets: () async => {},
        schedule: () async => PaydaySchedule.single(25),
        entities: () async => entities,
        today: () => CivilDate(2026, 12, 6),
        forecastEnabled: () => true,
      );
      return LlmAskFlow(
        local: engine.ask,
        sources: () async {
          sourceLoads++;
          return sources();
        },
        client: transport,
        execute: (plan, map) async =>
            const LlmSafeSpendAnswer(daysRemaining: 3, figures: []),
        consent: consent,
        quota: LlmQuotaStore(repo),
        prompter: const DecliningConsentPrompter(),
        isFlagOn: () => true,
        terms: () => _terms,
        now: () => DateTime.utc(2026, 12, 6, 10),
      );
    };
  });
  tearDown(() => edb.close());

  group('NEGATIVE PROOF 3: typed chart questions are answered locally', () {
    const typed = {
      // Egyptian, the three chips' own wording.
      'Egyptian pace': 'ليه ماشي أسرع الشهر ده؟',
      'Egyptian month end': 'هيفضل معايا كام آخر الشهر؟',
      'Egyptian top day': 'إيه أكتر يوم صرفت فيه؟',
      // Modern Standard Arabic.
      'MSA month end': 'كم سيتبقى لدي في نهاية الشهر؟',
      'MSA top day': 'ما هو أغلى يوم صرفت فيه في الشهر الماضي؟',
      // English.
      'English pace': 'why am I spending faster this month',
      'English month end': 'how much will I have left at month end',
      'English top day': 'which day did I spend the most last month',
      // Arabic-Indic digits.
      'digits month': 'إيه أكتر يوم صرفت فيه في أكتوبر ٢٠٢٦؟',
      'digits last days': 'إيه أكتر يوم صرفت فيه في آخر ٣٠ يوم؟',
    };

    for (final e in typed.entries) {
      test(e.key, () async {
        final flow = flowOf(() async => throw StateError('no source load'));
        final states = await flow.ask(e.value).toList();
        expect(states.single, isA<AskLlmLocal>());
        expect(
          (states.single as AskLlmLocal).answer,
          isNot(isA<AskFallbackAnswer>()),
        );
        expect(transport.sent, isEmpty);
        expect(sourceLoads, 0);
      });
    }
  });

  group('FU-530: goal names are masked before anything is sent', () {
    const goalName = 'Bonanza';
    // No local intent: the engine says "not understood", the flow masks it.
    const question = 'tell me a story about Bonanza and zebras';

    Future<void> addGoal(String id, String name, {String status = 'active'}) =>
        edb.db
            .into(edb.db.goals)
            .insert(
              GoalsCompanion.insert(
                id: id,
                name: name,
                icon: 'flag',
                unit: 'money',
                currency: const Value('EGP'),
                targetMinor: const Value(1000000),
                status: status,
                createdAt: 1,
                updatedAt: 1,
              ),
            );

    Future<MaskSources> load() => MaskSourcesDrift.load(
      edb.db,
      accounts: () async => [],
      registry: const [],
    );

    test('the goal name reaches the transport as a placeholder', () async {
      await addGoal('g1', goalName);
      await flowOf(load).ask(question).toList();
      expect(transport.sent, hasLength(1));
      expect(transport.sent.single, isNot(contains(goalName)));
      expect(transport.sent.single, contains('⟦MERCHANT_1⟧'));
      expect(transport.sent.single, contains('zebras'));
    });

    test('an archived or reached goal is masked too', () async {
      await addGoal('g2', 'Atlantis', status: 'archived');
      await flowOf(load).ask('is Atlantis near the zebras').toList();
      expect(transport.sent.single, isNot(contains('Atlantis')));
    });

    test('control: with the goal names left out the name is sent', () async {
      await addGoal('g1', goalName);
      Future<MaskSources> withoutGoals() async {
        final s = await load();
        return StaticMaskSources(
          accounts: s.accounts,
          institutions: s.institutions,
          merchants: [
            for (final m in s.merchants)
              if (!m.id.startsWith('goal:')) m,
          ],
        );
      }

      await flowOf(withoutGoals).ask(question).toList();
      expect(transport.sent.single, contains(goalName));
    });
  });
}
