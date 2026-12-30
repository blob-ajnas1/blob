import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/learning.dart';
import '../../data/task_content_pack.dart';
import '../../state/learning_controller.dart';
import '../../state/session_controller.dart';
import '../learning/games_task_screen.dart';
import '../learning/quiz_task_screen.dart';
import '../learning/video_task_screen.dart';
import '../widgets/common.dart';
import '../widgets/mockup_art.dart';

/// "Today" — the student's daily home.
///
/// Order follows the spec: live learner count, then the three daily tasks,
/// then progress tracking (challenge day + points). Everything is education
/// framed; the marketplace does not appear anywhere on this screen.
class EduHomeScreen extends StatelessWidget {
  const EduHomeScreen({super.key});

  static const _pack = TaskContentPack.education;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final learning = context.watch<LearningController>();
    final user = session.user;
    if (user == null) return const SizedBox.shrink();

    final progress = learning.progressFor(user.id);
    final challengeDay = learning.challengeDay(user.id);
    final points = learning.totalPoints(user.id);
    final rank = learning.rankOf(user.id);
    final profile = learning.profileFor(user.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            _StudentHeader(
              userName: user.name,
              currentClass: profile?.currentClass,
              activeToday: learning.activeToday(),
              totalLearners: learning.totalLearners(),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _TodayCard(progress: progress, challengeDay: challengeDay),
            ),
            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 18,
                    margin: const EdgeInsetsDirectional.only(end: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Expanded(
                    child: SectionHeader(session.t('edu_today_tasks')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            for (final type in DailyTaskType.values)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: _TaskCard(
                  type: type,
                  done: progress.progressFor(type),
                  complete: progress.isComplete(type),
                  subtitle: _subtitleFor(type),
                  onTap: () => _openTask(context, type),
                ),
              ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SectionHeader(session.t('edu_your_progress')),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _MetricTile(
                      icon: Icons.local_fire_department_rounded,
                      color: AppColors.streak,
                      value: session
                          .t('edu_day_value')
                          .replaceAll('{day}', '$challengeDay'),
                      label: session.t('edu_challenge_day'),
                      footnote: learning.currentStreak(user.id) > 1
                          ? session.t('edu_streak_count').replaceAll(
                              '{count}',
                              '${learning.currentStreak(user.id)}',
                            )
                          : session.t('edu_keep_going'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricTile(
                      icon: Icons.stars_rounded,
                      color: AppColors.warning,
                      value: '$points',
                      label: session.t('edu_points_earned'),
                      footnote: rank == null
                          ? session.t('edu_not_ranked')
                          : session
                                .t('edu_rank_overall')
                                .replaceAll('{rank}', '$rank'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _StreakStrip(days: learning.recentDays(user.id)),
            ),
          ],
        ),
      ),
    );
  }

  String _subtitleFor(DailyTaskType type) => switch (type) {
    DailyTaskType.video => _pack.video.title,
    DailyTaskType.games => _pack.mathSubtitle,
    DailyTaskType.quiz => _pack.quizSubject,
  };

  void _openTask(BuildContext context, DailyTaskType type) {
    final screen = switch (type) {
      DailyTaskType.video => const VideoTaskScreen(pack: _pack),
      DailyTaskType.games => const GamesTaskScreen(pack: _pack),
      DailyTaskType.quiz => const QuizTaskScreen(pack: _pack),
    };
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}

/// Blue header with the live learner count.
///
/// Both figures come from real records rather than being invented, so an early
/// install honestly reads "1". Fabricating a number would be a lie the user
/// cannot audit.
class _StudentHeader extends StatelessWidget {
  const _StudentHeader({
    required this.userName,
    required this.currentClass,
    required this.activeToday,
    required this.totalLearners,
  });

  final String userName;
  final String? currentClass;
  final int activeToday;
  final int totalLearners;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final name = userName.trim();
    final firstName = name.isEmpty
        ? session.t('greeting_friend')
        : name.split(RegExp(r'\s+')).first;
    final className = currentClass?.trim();

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StudentMonogramAvatar(name: firstName, size: 42),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${session.t('edu_hi')}, $firstName',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      className == null || className.isEmpty
                          ? session.t('role_name_student')
                          : '${session.t('role_name_student')} · $className',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 7,
                      width: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      session.t('edu_live'),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 60% Midnight ink focus card
                Expanded(
                  flex: 6,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      children: [
                        const Positioned.fill(child: StudentHeroSurface()),
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                session.t('edu_hero_title'),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 20,
                                  height: 1.14,
                                  letterSpacing: -0.4,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textOnPrimary,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Container(
                                width: 42,
                                height: 3,
                                decoration: BoxDecoration(
                                  color: AppColors.brandGold,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // 40% Cobalt live learner pulse stack
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$activeToday',
                                style: const TextStyle(
                                  fontSize: 24,
                                  height: 1.0,
                                  letterSpacing: -0.6,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textOnPrimary,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                session.t('edu_active_learners'),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  height: 1.15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textOnPrimary.withValues(
                                    alpha: 0.85,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$totalLearners',
                                style: TextStyle(
                                  fontSize: 22,
                                  height: 1.0,
                                  letterSpacing: -0.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                session.t('edu_total_learners'),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10,
                                  height: 1.15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.progress, required this.challengeDay});

  final DailyProgress progress;
  final int challengeDay;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final done = progress.completedCount;
    final all = progress.allComplete;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: all
              ? AppColors.success
              : AppColors.primary.withValues(alpha: 0.35),
          width: all ? 1.6 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: all ? AppColors.success : AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  all ? Icons.verified_rounded : Icons.emoji_events_rounded,
                  size: 19,
                  color: AppColors.textOnPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  session
                      .t(all ? 'edu_day_complete' : 'edu_challenge_day_value')
                      .replaceAll('{day}', '$challengeDay'),
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  session
                      .t('edu_tasks_done_count')
                      .replaceAll('{done}', '$done')
                      .replaceAll('{total}', '${DailyTaskType.values.length}'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < DailyTaskType.values.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: i < done
                          ? (all ? AppColors.success : AppColors.primaryLight)
                          : AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  session.t(all ? 'edu_all_tasks_done' : 'edu_finish_tasks'),
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.type,
    required this.done,
    required this.complete,
    required this.subtitle,
    required this.onTap,
  });

  final DailyTaskType type;
  final int done;
  final bool complete;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: ValueKey('student-task-${type.name}'),
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: complete ? AppColors.success : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: complete
                      ? AppColors.success.withValues(alpha: 0.12)
                      : AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  complete ? Icons.check_rounded : type.icon,
                  color: complete ? AppColors.success : AppColors.primary,
                  size: 23,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.t('edu_task_${type.name}'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          type == DailyTaskType.video
                              ? Icons.schedule_rounded
                              : type == DailyTaskType.games
                              ? Icons.sports_esports_rounded
                              : Icons.quiz_rounded,
                          size: 13,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '$done/${type.target} ${session.t('edu_unit_${type.name}')}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: (done / type.target).clamp(0.0, 1.0),
                        minHeight: 5,
                        backgroundColor: AppColors.background,
                        valueColor: AlwaysStoppedAnimation(
                          complete ? AppColors.success : AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 13,
                          color: AppColors.warning,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${type.points}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: AppColors.warning,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
    required this.footnote,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;
  final String footnote;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            footnote,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Seven-day strip. Three filled pips means all tasks done that day, which
/// makes a broken streak visible at a glance.
class _StreakStrip extends StatelessWidget {
  const _StreakStrip({required this.days});

  final List<({String dayKey, DateTime date, int completed})> days;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            session.t('edu_last_week'),
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final day in days)
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        height: 30,
                        width: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: day.completed == 3
                              ? AppColors.primary
                              : day.completed > 0
                              ? AppColors.primarySoft
                              : AppColors.background,
                          border: Border.all(
                            color: day.completed > 0
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Text(
                          '${day.date.day}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: day.completed == 3
                                ? AppColors.textOnPrimary
                                : day.completed > 0
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        session.t('edu_weekday_${day.date.weekday}'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
