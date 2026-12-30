import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/learning.dart';
import '../../state/session_controller.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';
import '../widgets/mockup_art.dart';
import 'role_selection_screen.dart';
import 'student_details_screen.dart';

/// Step 2 — dual-world track selector previewing both Student (Cobalt) and
/// Marketplace (Emerald) color languages side-by-side.
class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  UserCategory? _selected;

  void _continue() {
    final category = _selected;
    if (category == null) {
      showSnack(
        context,
        context.read<SessionController>().t('category_choose_prompt'),
        error: true,
      );
      return;
    }
    if (category.needsAcademicProfile) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const StudentDetailsScreen()),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              const RoleSelectionScreen(category: UserCategory.jobSeeker),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    const agri = AgriPalette();

    return Scaffold(
      backgroundColor: agri.background,
      appBar: AppBar(
        backgroundColor: agri.background,
        automaticallyImplyLeading: false,
        leadingWidth: 64,
        leading: Navigator.of(context).canPop()
            ? Padding(
                padding: const EdgeInsetsDirectional.only(start: 16),
                child: IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: agri.primary,
                    side: BorderSide(color: agri.border),
                  ),
                  icon: const Icon(Icons.arrow_back_rounded, size: 20),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                ),
              )
            : null,
        title: Text(
          session.t('about_you'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: agri.primary,
            fontSize: 16.5,
            letterSpacing: -0.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 20),
            child: OnboardingStepDots(
              currentStep: 2,
              totalSteps: 3,
              color: agri.primary,
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 24),
                children: [
                  const Row(
                    children: [
                      BlobMark(size: 36),
                      SizedBox(width: 10),
                      Text(
                        'STEP 02',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    session.t('about_question'),
                    style: TextStyle(
                      fontSize: 30,
                      height: 1.08,
                      letterSpacing: -0.8,
                      fontWeight: FontWeight.w800,
                      color: agri.primary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    session.t('about_description'),
                    style: const TextStyle(
                      fontSize: 14.5,
                      height: 1.45,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 26),
                  for (final category in UserCategory.values) ...[
                    _TrackPreviewCard(
                      category: category,
                      badgeLabel: category == UserCategory.student
                          ? 'FOCUS STUDIO'
                          : 'FIELD & TRADE',
                      label: session.t(
                        category == UserCategory.student
                            ? 'category_student'
                            : 'category_job_seeker',
                      ),
                      subtitle: session.t(
                        category == UserCategory.student
                            ? 'category_student_subtitle'
                            : 'category_job_seeker_subtitle',
                      ),
                      description: session.t(
                        category == UserCategory.student
                            ? 'category_student_description'
                            : 'category_job_seeker_description',
                      ),
                      selected: _selected == category,
                      onTap: () => setState(() => _selected = category),
                    ),
                    const SizedBox(height: 14),
                  ],
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 18),
              decoration: BoxDecoration(
                color: agri.background,
                border: Border(top: BorderSide(color: agri.border)),
              ),
              child: ElevatedButton(
                onPressed: _continue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selected == UserCategory.student
                      ? const EduPalette().primary
                      : agri.primary,
                  foregroundColor: AppColors.textOnPrimary,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        session.t('continue_label'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded, size: 19),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackPreviewCard extends StatelessWidget {
  const _TrackPreviewCard({
    required this.category,
    required this.badgeLabel,
    required this.label,
    required this.subtitle,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final UserCategory category;
  final String badgeLabel;
  final String label;
  final String subtitle;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isStudent = category == UserCategory.student;
    final accent = isStudent ? const Color(0xFF1F6FD0) : const Color(0xFF1B8A3A);
    final ink = isStudent ? const Color(0xFF0A192F) : const Color(0xFF0D2418);
    final wash = isStudent ? const Color(0xFFEDF3FC) : const Color(0xFFEAF2EC);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? ink : AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: const EdgeInsetsDirectional.fromSTEB(18, 18, 18, 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected ? ink : const AgriPalette().border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? accent
                            : wash,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        badgeLabel,
                        style: TextStyle(
                          fontSize: 9.5,
                          letterSpacing: 1.0,
                          fontWeight: FontWeight.w800,
                          color: selected ? Colors.white : accent,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: selected ? AppColors.brandGold : const AgriPalette().border,
                      size: 22,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white.withValues(alpha: 0.12)
                            : wash,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        category.icon,
                        size: 22,
                        color: selected ? Colors.white : ink,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 19,
                              letterSpacing: -0.3,
                              fontWeight: FontWeight.w800,
                              color: selected ? Colors.white : ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.3,
                              color: selected
                                  ? Colors.white.withValues(alpha: 0.78)
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  height: 1,
                  color: selected
                      ? Colors.white.withValues(alpha: 0.14)
                      : const AgriPalette().border,
                ),
                const SizedBox(height: 12),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: selected
                        ? Colors.white.withValues(alpha: 0.72)
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
