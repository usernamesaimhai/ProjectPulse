import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/project_model.dart';
import '../providers/project_provider.dart';
import 'project_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _searchQuery = '';

  void _showAddProjectDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = Provider.of<ProjectProvider>(
      context,
      listen: false,
    ).accentColor;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        title: const Text('New Project'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Project Name',
                hintText: 'e.g., CyberLens FYP',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Tech stack or sprint goal...',
              ),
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
              backgroundColor: accent,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (titleController.text.trim().isNotEmpty) {
                await Provider.of<ProjectProvider>(
                  context,
                  listen: false,
                ).addProject(
                  titleController.text.trim(),
                  descController.text.trim(),
                );
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _openAllSprintsSheet(
    BuildContext context,
    ProjectProvider provider,
  ) async {
    final sprints = await provider.fetchAllSprintsOverview();
    if (!context.mounted) return;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (_, controller) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'All Sprints Overview',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: sprints.isEmpty
                    ? const Center(child: Text('No sprints created yet.'))
                    : ListView.builder(
                        controller: controller,
                        itemCount: sprints.length,
                        itemBuilder: (_, i) {
                          final s = sprints[i];
                          return ListTile(
                            leading: Icon(
                              Icons.flag,
                              color: provider.accentColor,
                            ),
                            title: Text(
                              s['title'].toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text('Project: ${s['project_title']}'),
                            trailing: Chip(
                              label: Text(
                                s['status'].toString(),
                                style: const TextStyle(fontSize: 11),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openTimeLogsSheet(
    BuildContext context,
    ProjectProvider provider,
  ) async {
    final logs = await provider.fetchAllTimeLogs();
    if (!context.mounted) return;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        builder: (_, controller) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Time Logs & Task Effort',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Total: ${provider.totalLoggedHours.toStringAsFixed(1)}h',
                    style: const TextStyle(
                      color: Color(0xFF10B981),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: logs.isEmpty
                    ? const Center(child: Text('No tasks or time logged yet.'))
                    : ListView.builder(
                        controller: controller,
                        itemCount: logs.length,
                        itemBuilder: (_, i) {
                          final row = logs[i];
                          final hrs =
                              (row['logged_hours'] as num?)?.toDouble() ?? 0.0;
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.timer_outlined,
                              color: Color(0xFF38BDF8),
                            ),
                            title: Text(
                              row['task_title'].toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${row['project_title']} • ${row['status']}',
                            ),
                            trailing: Text(
                              '${hrs.toStringAsFixed(1)}h',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF38BDF8),
                                fontSize: 15,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openReportsSheet(BuildContext context, ProjectProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Portfolio Effort & Velocity Report',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            if (provider.projects.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('Create a project to generate analytics.'),
              )
            else
              ...provider.projects.map((p) {
                final stats = provider.projectStats[p.id] ?? ProjectStats();
                final ratio = provider.totalLoggedHours == 0
                    ? 0.0
                    : stats.totalHours / provider.totalLoggedHours;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            p.title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${stats.totalHours.toStringAsFixed(1)}h (${(stats.progress * 100).toInt()}% done)',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: ratio,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(6),
                        backgroundColor: Colors.grey.withValues(alpha: 0.2),
                        color: provider.accentColor,
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  void _openAppearanceSheet(BuildContext context, ProjectProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accents = [
      const Color(0xFF6366F1), // Indigo
      const Color(0xFF0EA5E9), // Sky Blue
      const Color(0xFF10B981), // Emerald
      const Color(0xFFF59E0B), // Amber
      const Color(0xFFEC4899), // Rose
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Appearance',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text('Dark'),
                  icon: Icon(Icons.dark_mode),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text('Light'),
                  icon: Icon(Icons.light_mode),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text('System'),
                  icon: Icon(Icons.settings_suggest),
                ),
              ],
              selected: {provider.themeMode},
              onSelectionChanged: (set) {
                provider.setThemeMode(set.first);
                Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 18),
            const Text(
              'Accent Color',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Row(
              children: accents.map((color) {
                final selected =
                    provider.accentColor.toARGB32() == color.toARGB32();
                return GestureDetector(
                  onTap: () {
                    provider.setAccentColor(color);
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: selected
                          ? Border.all(color: Colors.white, width: 3)
                          : null,
                    ),
                    child: selected
                        ? const Icon(Icons.check, color: Colors.white, size: 18)
                        : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _openDataBackupSheet(BuildContext context, ProjectProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final restoreController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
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
            const Row(
              children: [
                Icon(Icons.storage, color: Color(0xFF10B981)),
                SizedBox(width: 8),
                Text(
                  'Data, Backup & Export',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'SQLite: ${provider.projects.length} projects • ${provider.totalActiveSprints} sprints • ${provider.totalAllTasks} tasks',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: provider.accentColor,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      final jsonStr = await provider.exportBackupJson();
                      await Clipboard.setData(ClipboardData(text: jsonStr));
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Full JSON Backup copied to clipboard! Save it anywhere.',
                            ),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.backup_outlined, size: 18),
                    label: const Text('Backup JSON'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final csvStr = await provider.exportTasksCsv();
                      await Clipboard.setData(ClipboardData(text: csvStr));
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'CSV Report copied to clipboard! Paste into Excel/Sheets.',
                            ),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.table_chart_outlined, size: 18),
                    label: const Text('Export CSV'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: restoreController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Restore from JSON Backup',
                hintText: 'Paste backup JSON here...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      if (restoreController.text.trim().isNotEmpty) {
                        try {
                          await provider.restoreBackupJson(
                            restoreController.text.trim(),
                          );
                          if (ctx.mounted) {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Backup restored!')),
                            );
                          }
                        } catch (e) {
                          if (ctx.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Invalid backup JSON: $e'),
                              ),
                            );
                          }
                        }
                      }
                    },
                    icon: const Icon(Icons.restore, size: 18),
                    label: const Text('Restore Data'),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                  ),
                  onPressed: () async {
                    await provider.clearAllData();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  icon: const Icon(Icons.delete_forever, size: 18),
                  label: const Text('Clear All'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openHelpGuideSheet(BuildContext context, Color accent) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        builder: (_, controller) => Padding(
          padding: const EdgeInsets.all(20),
          child: ListView(
            controller: controller,
            children: [
              Row(
                children: [
                  Icon(Icons.help_outline, color: accent, size: 24),
                  const SizedBox(width: 10),
                  const Text(
                    'Help & App Usage Guide',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _helpStepCard(
                accent,
                '1. Create & Manage Projects',
                'Tap "+ New Project" on the Dashboard to create a workspace. An initial "Sprint 1: MVP & Core" is automatically created for you.',
              ),
              _helpStepCard(
                accent,
                '2. Plan Sprints',
                'Tap any project card to open its Sprint Timeline. Use "+ New Sprint" to add Planned, Active, or Completed cycles.',
              ),
              _helpStepCard(
                accent,
                '3. Track Tasks on Kanban',
                'Tap a sprint to open the Kanban Board. Switch between To Do, In Progress, and Done tabs, and tap stage pills on any card to move tasks.',
              ),
              _helpStepCard(
                accent,
                '4. Log Work Effort',
                'Tap the "+Log" timer badge on any task card to add hours (+0.5h, +1h, +2h, or custom). Progress bars update automatically.',
              ),
              _helpStepCard(
                accent,
                '5. Backup & Restore Offline Data',
                'Because ProjectPulse stores everything locally in SQLite, open Data & Backup to copy a full JSON backup before switching phones.',
              ),
              const SizedBox(height: 8),
              const Text(
                'Quick Troubleshooting',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                '• Progress bar at 0%? Move at least one task to "Done" inside the Kanban board.\n'
                '• Want instant sample data? Tap "Load Demo Workspace" in the side menu.',
                style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _helpStepCard(Color accent, String title, String body) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: accent,
            ),
          ),
          const SizedBox(height: 4),
          Text(body, style: const TextStyle(fontSize: 13, height: 1.4)),
        ],
      ),
    );
  }

  void _openAboutDialog(BuildContext context, Color accent) {
    showAboutDialog(
      context: context,
      applicationName: 'ProjectPulse',
      applicationVersion: 'v1.2.0 (Offline SQLite Edition)',
      applicationIcon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(Icons.bolt, color: accent, size: 28),
      ),
      children: const [
        Text(
          'Local-first Agile project & sprint cockpit built with Flutter and SQLite.\n\nDeveloped by Mirza Saim Baig (Department of IT, NUML Multan).',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFE2E8F0);

    return Consumer<ProjectProvider>(
      builder: (context, provider, _) {
        final accent = provider.accentColor;
        final filteredProjects = provider.projects
            .where(
              (p) => p.title.toLowerCase().contains(_searchQuery.toLowerCase()),
            )
            .toList();

        return Scaffold(
          appBar: AppBar(
            backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
            elevation: 0,
            titleSpacing: 0,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.bolt, color: accent, size: 20),
                ),
                const SizedBox(width: 10),
                const Text(
                  'ProjectPulse',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: InkWell(
                  onTap: () => _openDataBackupSheet(context, provider),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.storage, size: 13, color: Color(0xFF10B981)),
                        SizedBox(width: 5),
                        Text(
                          'SQLite Local',
                          style: TextStyle(
                            color: Color(0xFF10B981),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          drawer: Drawer(
            backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
            child: SafeArea(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // 1. TOP: PROFILE & WORKSPACE SWITCHER
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      border: Border(bottom: BorderSide(color: borderColor)),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: accent,
                          child: const Text(
                            'SB',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Mirza Saim Baig',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                'saim.workspace@local.dev',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 14, 16, 4),
                    child: Text(
                      'MY WORKSPACES',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  if (provider.projects.isEmpty)
                    ListTile(
                      dense: true,
                      leading: Icon(Icons.add_circle_outline, color: accent),
                      title: const Text('Create First Project'),
                      onTap: () {
                        Navigator.pop(context);
                        _showAddProjectDialog(context);
                      },
                    )
                  else
                    ...provider.projects.map((p) {
                      final isSelected = p.id == provider.selectedProjectId;
                      return ListTile(
                        dense: true,
                        selected: isSelected,
                        selectedTileColor: accent.withValues(alpha: 0.14),
                        leading: Icon(
                          isSelected
                              ? Icons.folder_special
                              : Icons.folder_outlined,
                          color: isSelected ? accent : Colors.grey,
                          size: 20,
                        ),
                        title: Text(
                          p.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        onTap: () {
                          provider.selectProject(p.id!);
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProjectDetailScreen(project: p),
                            ),
                          );
                        },
                      );
                    }),

                  const Divider(),

                  // 2. MIDDLE: ANALYTICS & QUICK DEMO TOOLS
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Text(
                      'INSIGHTS & TOOLS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  ListTile(
                    dense: true,
                    leading: const Icon(
                      Icons.timer_outlined,
                      color: Color(0xFF38BDF8),
                    ),
                    title: const Text('Time Logs'),
                    subtitle: Text(
                      '${provider.totalLoggedHours.toStringAsFixed(1)}h across all tasks',
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      _openTimeLogsSheet(context, provider);
                    },
                  ),
                  ListTile(
                    dense: true,
                    leading: Icon(Icons.bar_chart_outlined, color: accent),
                    title: const Text('Effort Reports'),
                    subtitle: const Text('Portfolio velocity breakdown'),
                    onTap: () {
                      Navigator.pop(context);
                      _openReportsSheet(context, provider);
                    },
                  ),
                  ListTile(
                    dense: true,
                    leading: const Icon(
                      Icons.auto_awesome_outlined,
                      color: Color(0xFFF59E0B),
                    ),
                    title: const Text('Load Demo Workspace'),
                    subtitle: const Text('Populate sample project & tasks'),
                    onTap: () async {
                      Navigator.pop(context);
                      await provider.seedDemoWorkspace();
                    },
                  ),

                  const Divider(),

                  // 3. BOTTOM: SETTINGS & HELP
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Text(
                      'SETTINGS & SUPPORT',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.palette_outlined),
                    title: const Text('Appearance'),
                    subtitle: Text(
                      '${provider.themeMode.name.toUpperCase()} theme',
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      _openAppearanceSheet(context, provider);
                    },
                  ),
                  ListTile(
                    dense: true,
                    leading: const Icon(
                      Icons.backup_outlined,
                      color: Color(0xFF10B981),
                    ),
                    title: const Text('Data & Backup'),
                    subtitle: const Text('Export JSON/CSV, Restore, Reset'),
                    onTap: () {
                      Navigator.pop(context);
                      _openDataBackupSheet(context, provider);
                    },
                  ),
                  ListTile(
                    dense: true,
                    leading: Icon(Icons.help_outline, color: accent),
                    title: const Text('Help & App Guide'),
                    subtitle: const Text('How to use ProjectPulse'),
                    onTap: () {
                      Navigator.pop(context);
                      _openHelpGuideSheet(context, accent);
                    },
                  ),
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.info_outline),
                    title: const Text('About'),
                    onTap: () {
                      Navigator.pop(context);
                      _openAboutDialog(context, accent);
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Interactive Top KPI Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Projects',
                        value: '${provider.projects.length}',
                        icon: Icons.folder_special_outlined,
                        color: accent,
                        cardColor: cardColor,
                        borderColor: borderColor,
                        onTap: () => _openReportsSheet(context, provider),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Sprints',
                        value: '${provider.totalActiveSprints}',
                        icon: Icons.flag_outlined,
                        color: const Color(0xFFF59E0B),
                        cardColor: cardColor,
                        borderColor: borderColor,
                        onTap: () => _openAllSprintsSheet(context, provider),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Effort',
                        value:
                            '${provider.totalLoggedHours.toStringAsFixed(1)}h',
                        icon: Icons.timer_outlined,
                        color: const Color(0xFF10B981),
                        cardColor: cardColor,
                        borderColor: borderColor,
                        onTap: () => _openTimeLogsSheet(context, provider),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Search Bar
                if (provider.projects.isNotEmpty) ...[
                  TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'Search projects...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      filled: true,
                      fillColor: cardColor,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],

                const Text(
                  'Your Portfolios',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                if (filteredProjects.isEmpty)
                  InkWell(
                    onTap: () => _showAddProjectDialog(context),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.rocket_launch_outlined,
                            size: 38,
                            color: accent,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No Projects Yet',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Tap here or "+ New Project" below to start, or open the menu to load a demo workspace.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...filteredProjects.map((project) {
                    final stats =
                        provider.projectStats[project.id] ?? ProjectStats();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildProjectCard(
                        context,
                        project,
                        stats,
                        cardColor,
                        borderColor,
                        accent,
                      ),
                    );
                  }),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showAddProjectDialog(context),
            backgroundColor: accent,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text(
              'New Project',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color cardColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 22),
                const Icon(Icons.open_in_new, size: 13, color: Colors.grey),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectCard(
    BuildContext context,
    ProjectModel project,
    ProjectStats stats,
    Color cardColor,
    Color borderColor,
    Color accent,
  ) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProjectDetailScreen(project: project),
          ),
        );
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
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
                Expanded(
                  child: Text(
                    project.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${(stats.progress * 100).toInt()}% Done',
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            if (project.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                project.description,
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: stats.progress,
                backgroundColor: Colors.grey.withValues(alpha: 0.2),
                color: accent,
                minHeight: 7,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${stats.completedTasks} / ${stats.totalTasks} Tasks  •  ${stats.sprintCount} Sprints',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  '${stats.totalHours.toStringAsFixed(1)}h Logged',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF38BDF8),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
