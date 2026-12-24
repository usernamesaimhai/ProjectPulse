import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/sprint_model.dart';
import '../models/task_model.dart';
import '../providers/project_provider.dart';

class KanbanBoardScreen extends StatefulWidget {
  final int projectId;
  final SprintModel sprint;

  const KanbanBoardScreen({
    super.key,
    required this.projectId,
    required this.sprint,
  });

  @override
  State<KanbanBoardScreen> createState() => _KanbanBoardScreenState();
}

class _KanbanBoardScreenState extends State<KanbanBoardScreen> {
  String _selectedTab = 'To Do';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted && widget.sprint.id != null) {
        Provider.of<ProjectProvider>(
          context,
          listen: false,
        ).fetchTasksForSprint(widget.sprint.id!);
      }
    });
  }

  void _showAddTaskDialog() {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    String priority = 'Medium';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          title: const Text('New Sprint Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Task Title',
                  hintText: 'e.g., Build REST API endpoint',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: priority,
                decoration: const InputDecoration(labelText: 'Priority'),
                items: ['Low', 'Medium', 'High']
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setDialogState(() => priority = val);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (titleController.text.trim().isNotEmpty &&
                    widget.sprint.id != null) {
                  Provider.of<ProjectProvider>(context, listen: false).addTask(
                    projectId: widget.projectId,
                    sprintId: widget.sprint.id!,
                    title: titleController.text.trim(),
                    description: descController.text.trim(),
                    priority: priority,
                  );
                  setState(() => _selectedTab = 'To Do');
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Add Task'),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogHoursSheet(TaskModel task) {
    final customController = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Log Effort: ${task.title}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Currently logged: ${task.loggedHours.toStringAsFixed(1)} hrs',
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 16),
            Row(
              children: [0.5, 1.0, 2.0, 4.0].map((hrs) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: OutlinedButton(
                      onPressed: () {
                        Provider.of<ProjectProvider>(
                          context,
                          listen: false,
                        ).logTaskHours(
                          projectId: widget.projectId,
                          sprintId: widget.sprint.id!,
                          taskId: task.id!,
                          hoursToAdd: hrs,
                        );
                        Navigator.pop(ctx);
                      },
                      child: Text('+${hrs}h'),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: customController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Custom hours (e.g., 1.5)',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6366F1),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final parsed = double.tryParse(
                      customController.text.trim(),
                    );
                    if (parsed != null && parsed > 0) {
                      Provider.of<ProjectProvider>(
                        context,
                        listen: false,
                      ).logTaskHours(
                        projectId: widget.projectId,
                        sprintId: widget.sprint.id!,
                        taskId: task.id!,
                        hoursToAdd: parsed,
                      );
                      Navigator.pop(ctx);
                    }
                  },
                  child: const Text('Log'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sprintId = widget.sprint.id!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFE2E8F0);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
        elevation: 0,
        title: Text(
          widget.sprint.title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
      body: Consumer<ProjectProvider>(
        builder: (context, provider, _) {
          final allTasks = provider.getTasks(sprintId);
          final todoCount = allTasks.where((t) => t.status == 'To Do').length;
          final progressCount = allTasks
              .where((t) => t.status == 'In Progress')
              .length;
          final doneCount = allTasks.where((t) => t.status == 'Done').length;

          final visibleTasks = allTasks
              .where((t) => t.status == _selectedTab)
              .toList();

          return Column(
            children: [
              // Clean Mobile Segmented Stage Bar
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                color: isDark ? const Color(0xFF0F172A) : Colors.white,
                child: Row(
                  children: [
                    _buildStageTab('To Do', todoCount, const Color(0xFF94A3B8)),
                    const SizedBox(width: 8),
                    _buildStageTab(
                      'In Progress',
                      progressCount,
                      const Color(0xFFF59E0B),
                    ),
                    const SizedBox(width: 8),
                    _buildStageTab('Done', doneCount, const Color(0xFF10B981)),
                  ],
                ),
              ),
              Expanded(
                child: visibleTasks.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.inbox_outlined,
                                size: 44,
                                color: Colors.grey.withValues(alpha: 0.6),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No tasks in "$_selectedTab"',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Tap "+ New Task" below to add work items to this sprint.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                        itemCount: visibleTasks.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, index) => _buildTaskCard(
                          visibleTasks[index],
                          cardColor,
                          borderColor,
                        ),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTaskDialog,
        backgroundColor: const Color(0xFF6366F1),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_task),
        label: const Text(
          'New Task',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildStageTab(String label, int count, Color accent) {
    final isSelected = _selectedTab == label;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTab = label),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? accent.withValues(alpha: 0.2)
                : Colors.grey.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? accent : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? accent : Colors.grey,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? accent : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(TaskModel task, Color cardColor, Color borderColor) {
    final priorityColor = task.priority == 'High'
        ? const Color(0xFFF87171)
        : (task.priority == 'Medium'
              ? const Color(0xFFF59E0B)
              : const Color(0xFF10B981));

    final allStages = ['To Do', 'In Progress', 'Done'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: priorityColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${task.priority} Priority',
                  style: TextStyle(
                    color: priorityColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () => _showLogHoursSheet(task),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF38BDF8).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.timer_outlined,
                        size: 14,
                        color: Color(0xFF38BDF8),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${task.loggedHours.toStringAsFixed(1)}h  +Log',
                        style: const TextStyle(
                          color: Color(0xFF38BDF8),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () {
                  Provider.of<ProjectProvider>(
                    context,
                    listen: false,
                  ).deleteTask(
                    projectId: widget.projectId,
                    sprintId: widget.sprint.id!,
                    taskId: task.id!,
                  );
                },
                child: const Icon(
                  Icons.delete_outline,
                  size: 19,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            task.title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          if (task.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              task.description,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ],
          const SizedBox(height: 14),
          const Text(
            'Move Stage:',
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
          const SizedBox(height: 6),
          Row(
            children: allStages.map((stage) {
              final isCurrent = task.status == stage;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: InkWell(
                    onTap: isCurrent
                        ? null
                        : () {
                            Provider.of<ProjectProvider>(
                              context,
                              listen: false,
                            ).updateTaskStatus(
                              projectId: widget.projectId,
                              sprintId: widget.sprint.id!,
                              taskId: task.id!,
                              newStatus: stage,
                            );
                          },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? const Color(0xFF6366F1)
                            : Colors.grey.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        stage,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isCurrent ? Colors.white : Colors.grey,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
