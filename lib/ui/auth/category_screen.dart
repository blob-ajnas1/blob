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

/// Step 2 — choose Student or Job Seeker.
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
    const palette = AgriPalette();

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        automaticallyImplyLeading: false,
        leadingWidth: 64,
        leading: Navigator.of(context).canPop()
            ? Padding(
                padding: const EdgeInsetsDirectional.only(start: 16),
                child: IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: palette.primary,
                    side: BorderSide(color: palette.border),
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
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 17,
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
              color: palette.primary,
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
                padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 24),
                children: [
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: BlobMark(size: 40),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    session.t('about_question'),
                    style: TextStyle(
                      fontSize: 28,
                      height: 1.12,
                      letterSpacing: -0.6,
                      fontWeight: FontWeight.w800,
                      color: palette.primaryDark,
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
                  const SizedBox(height: 28),
                  for (final category in UserCategory.values) ...[
                    _CategoryCard(
                      category: category,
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
                color: palette.background,
                border: Border(top: BorderSide(color: palette.border)),
              ),
              child: ElevatedButton(
                onPressed: _continue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: palette.primary,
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

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.label,
    required this.subtitle,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final UserCategory category;
  final String label;
  final String subtitle;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const palette = AgriPalette();
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? palette.primarySoft : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? palette.primary : palette.border,
                width: selected ? 1.8 : 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: selected ? palette.primary : palette.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    category.icon,
                    size: 24,
                    color: selected ? AppColors.textOnPrimary : palette.primary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 16.5,
                          letterSpacing: -0.2,
                          fontWeight: FontWeight.w800,
                          color: palette.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.35,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Divider(height: 22, color: palette.border),
                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.4,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? palette.primary : palette.border,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
