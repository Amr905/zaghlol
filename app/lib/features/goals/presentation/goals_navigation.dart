// T-387: how the goals screens open each other. Plain routes on the current
// navigator; the one thing owned by the app shell (a transaction's detail) is
// a provider seam the shell overrides.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'goal_detail_screen.dart';
import 'goals_screen.dart';

/// Opens S-12 for a transaction id. The shell overrides it.
final goalTransactionOpenerProvider =
    Provider<void Function(BuildContext context, String txnId)?>((_) => null);

Future<void> openGoals(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const GoalsScreen()));

Future<void> openGoalDetail(BuildContext context, String goalId) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => GoalDetailScreen(goalId: goalId)),
    );

void unawaitedOpenGoal(BuildContext context, String goalId) =>
    unawaited(openGoalDetail(context, goalId));
