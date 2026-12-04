// T-104 (FR-ONB-11): which onboarding steps the user skipped. `setup_progress`
// holds `skip_<step>` when a step was skipped and `done_<step>` once it was
// finished later; a step is "left" while it is skipped and not done.

const List<String> setupStepSlugs = [
  'sms',
  'notifications',
  'cards',
  'shortcuts',
  'app_lock',
];

String skippedSlug(String step) => 'skip_$step';
String doneSlug(String step) => 'done_$step';

/// The steps still to finish, in onboarding order.
List<String> stepsLeft(Set<String> progress) => [
  for (final s in setupStepSlugs)
    if (progress.contains(skippedSlug(s)) && !progress.contains(doneSlug(s))) s,
];

/// T-396 (FR-ONB-13, A-78): the steps the Home checklist card shows. Payday
/// and backup are not steps.
enum SetupStep { sms, notifications, shortcuts, cards, lock }

/// The card's steps for a platform, in onboarding order.
List<SetupStep> setupStepsFor({required bool ios}) => ios
    ? const [SetupStep.shortcuts, SetupStep.cards, SetupStep.lock]
    : const [
        SetupStep.sms,
        SetupStep.notifications,
        SetupStep.cards,
        SetupStep.lock,
      ];

/// Slug in `setup_suggestions_handled` once the user dismissed the card.
const String finishSetupDismissedSlug = 'finish_setup';

/// The open steps of [steps]. [progress] is `setup_progress`; a permission
/// step is open while skipped and not done; [lockOn] and [cardsPending] come
/// from app lock and the account review.
List<SetupStep> openSetupSteps(
  List<SetupStep> steps, {
  required Set<String> progress,
  required bool lockOn,
  required bool cardsPending,
}) {
  bool skipped(String slug) =>
      progress.contains(skippedSlug(slug)) &&
      !progress.contains(doneSlug(slug));
  return [
    for (final s in steps)
      if (switch (s) {
        SetupStep.sms => skipped('sms'),
        SetupStep.notifications => skipped('notifications'),
        SetupStep.shortcuts => skipped('shortcuts'),
        SetupStep.cards => cardsPending,
        SetupStep.lock => !lockOn,
      })
        s,
  ];
}
