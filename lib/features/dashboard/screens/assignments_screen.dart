import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/app_models.dart';
import '../../../data/repositories/student_repository.dart';
import '../../../shared/widgets/curved_header.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/status_views.dart';

/// Tasks & Assignments screen connected directly to Firestore `tasks` and
/// `taskSubmissions` via Cloud Functions (`submitTaskResponse`) with safe
/// Spark-plan fallback.
class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({super.key});

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  @override
  void initState() {
    super.initState();
    StudentRepository.instance.refreshTasks();
  }

  void _openTaskSubmitSheet(
    BuildContext context,
    AcademyTask task,
    TaskSubmission? existing,
  ) {
    final controller = TextEditingController(
      text: existing?.responseText ?? '',
    );
    final formKey = GlobalKey<FormState>();
    bool submitting = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(task.title, style: AppTextStyles.titleLarge),
                    const SizedBox(height: 6),
                    Text(
                      task.instructions.isNotEmpty
                          ? task.instructions
                          : task.description,
                      style: AppTextStyles.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: controller,
                      maxLines: 4,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Please enter your response'
                          : null,
                      decoration: const InputDecoration(
                        hintText: 'Write your task answer or summary...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    PrimaryButton(
                      label: existing != null
                          ? 'Update Submission'
                          : 'Submit Task (+${task.rewardPoints} pts)',
                      isLoading: submitting,
                      onPressed: () async {
                        if (!(formKey.currentState?.validate() ?? false)) {
                          return;
                        }
                        setModalState(() => submitting = true);
                        try {
                          await StudentRepository.instance.submitTask(
                            taskId: task.id,
                            responseText: controller.text,
                          );
                          if (!sheetCtx.mounted) return;
                          Navigator.of(sheetCtx).pop();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Task response submitted!'),
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e')),
                            );
                          }
                        } finally {
                          if (ctx.mounted) {
                            setModalState(() => submitting = false);
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = StudentRepository.instance;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: repo,
          builder: (context, _) {
            final useLive = repo.isFirebaseReady && repo.isSignedIn;
            final tasks = useLive ? repo.tasks : const <AcademyTask>[];
            final submissions =
                useLive ? repo.taskSubmissions : const <TaskSubmission>[];

            return Column(
              children: [
                const CurvedHeader(title: 'Tasks & Assignments'),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => repo.refreshTasks(),
                    child: tasks.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(height: 60),
                              EmptyStateView(
                                icon: Icons.assignment_turned_in_rounded,
                                title: 'No active tasks right now',
                                subtitle:
                                    'Tasks assigned by IPS(T) Academy faculty will appear here.',
                              ),
                            ],
                          )
                        : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                          itemCount: tasks.length,
                          itemBuilder: (context, index) {
                            final task = tasks[index];
                            final sub = submissions
                                .where((s) => s.taskId == task.id)
                                .cast<TaskSubmission?>()
                                .firstOrNull;
                            final status = sub?.status ?? 'Not Submitted';

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: AppColors.purpleAccent
                                              .withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: const Icon(
                                          Icons.description_rounded,
                                          color: AppColors.purpleAccent,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              task.title,
                                              style: AppTextStyles.titleMedium,
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              'Deadline: ${task.deadline.isEmpty ? 'Open' : task.deadline} • +${task.rewardPoints} pts',
                                              style: AppTextStyles.bodyMedium,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: status == 'Approved'
                                              ? AppColors.surfaceSoftGreen
                                              : AppColors.goldBadgeBg,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          status,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: status == 'Approved'
                                                ? AppColors.successDark
                                                : AppColors.goldBadgeText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (sub?.feedback.isNotEmpty == true) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      'Feedback: ${sub!.feedback}',
                                      style: AppTextStyles.caption,
                                    ),
                                  ],
                                  if (status != 'Approved') ...[
                                    const SizedBox(height: 10),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: () => _openTaskSubmitSheet(
                                          context,
                                          task,
                                          sub,
                                        ),
                                        child: Text(
                                          sub == null
                                              ? 'Submit Answer →'
                                              : 'Edit Submission →',
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
