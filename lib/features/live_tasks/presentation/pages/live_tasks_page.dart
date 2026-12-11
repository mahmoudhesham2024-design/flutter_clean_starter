import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/responsive.dart';
import '../../domain/entities/task_item.dart';
import '../bloc/live_tasks_bloc.dart';
import '../bloc/live_tasks_event.dart';
import '../bloc/live_tasks_state.dart';
import '../widgets/add_task_dialog.dart';
import '../widgets/task_board_shimmer.dart';
import '../widgets/task_board_states.dart';
import '../widgets/task_card.dart';

/// Real-time responsive team task board synchronized via Cloud Firestore.
class LiveTasksPage extends StatelessWidget {
  const LiveTasksPage({super.key});

  Future<void> _openAddTaskDialog(BuildContext context) async {
    final bloc = context.read<LiveTasksBloc>();
    final result = await showDialog<AddTaskFormResult>(
      context: context,
      builder: (_) => const AddTaskDialog(),
    );

    if (result == null) return;

    bloc.add(
      LiveTaskAdded(
        title: result.title,
        description: result.description,
        assignee: result.assignee,
        priority: result.priority,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocListener<LiveTasksBloc, LiveTasksState>(
        listenWhen: (previous, current) =>
            current.actionErrorMessage != null &&
            current.actionErrorMessage != previous.actionErrorMessage,
        listener: (context, state) {
          final message = state.actionErrorMessage;
          if (message == null) return;
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(message)));
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text('لوحة مهام الفريق الحية'),
            actions: const [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: _LiveBadge(),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAddTaskDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('مهمة جديدة'),
          ),
          body: BlocBuilder<LiveTasksBloc, LiveTasksState>(
            builder: (context, state) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1280),
                    child: _buildBody(context, state),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, LiveTasksState state) {
    return switch (state.status) {
      LiveTasksStatus.initial || LiveTasksStatus.loading => ResponsiveLayout(
        mobile: (_) => const TaskBoardShimmer(columns: 1),
        tablet: (_) => const TaskBoardShimmer(columns: 2),
        desktop: (_) => const TaskBoardShimmer(columns: 3),
      ),
      LiveTasksStatus.error => TaskBoardErrorState(
        message: state.errorMessage ?? 'حدث خطأ أثناء الاتصال بـ Firestore.',
        onRetry: () {
          context.read<LiveTasksBloc>().add(
            const LiveTasksSubscriptionRequested(),
          );
        },
      ),
      LiveTasksStatus.empty => TaskBoardEmptyState(
        onAddTask: () => _openAddTaskDialog(context),
      ),
      LiveTasksStatus.loaded => _LiveBoardContent(state: state),
    };
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Chip(
      avatar: Icon(Icons.circle, size: 10, color: colorScheme.primary),
      label: const Text('مباشر • Firestore'),
    );
  }
}

class _LiveBoardContent extends StatelessWidget {
  const _LiveBoardContent({required this.state});

  final LiveTasksState state;

  @override
  Widget build(BuildContext context) {
    final columns = <Widget>[
      _StatusColumn(
        title: TaskStatus.pending.labelAr,
        icon: Icons.schedule_outlined,
        tasks: state.pendingTasks,
      ),
      _StatusColumn(
        title: TaskStatus.inProgress.labelAr,
        icon: Icons.bolt_outlined,
        tasks: state.inProgressTasks,
      ),
      _StatusColumn(
        title: TaskStatus.completed.labelAr,
        icon: Icons.check_circle_outline,
        tasks: state.completedTasks,
      ),
    ];

    return ResponsiveLayout(
      mobile: (_) => _ColumnGrid(columnCount: 1, sections: columns),
      tablet: (_) => _ColumnGrid(columnCount: 2, sections: columns),
      desktop: (_) => _ColumnGrid(columnCount: 3, sections: columns),
    );
  }
}

class _StatusColumn extends StatelessWidget {
  const _StatusColumn({
    required this.title,
    required this.icon,
    required this.tasks,
  });

  final String title;
  final IconData icon;
  final List<TaskItem> tasks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Badge(label: Text('${tasks.length}')),
            ],
          ),
          const SizedBox(height: 12),
          if (tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'لا توجد مهام في هذا العمود',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            )
          else
            for (var i = 0; i < tasks.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              TaskCard(
                task: tasks[i],
                onStatusChanged: (newStatus) {
                  context.read<LiveTasksBloc>().add(
                    LiveTaskStatusUpdated(
                      taskId: tasks[i].id,
                      status: newStatus,
                    ),
                  );
                },
                onDelete: () {
                  context.read<LiveTasksBloc>().add(
                    LiveTaskDeleted(tasks[i].id),
                  );
                },
              ),
            ],
        ],
      ),
    );
  }
}

class _ColumnGrid extends StatelessWidget {
  const _ColumnGrid({required this.columnCount, required this.sections});

  final int columnCount;
  final List<Widget> sections;

  @override
  Widget build(BuildContext context) {
    if (columnCount == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < sections.length; i++) ...[
            if (i > 0) const SizedBox(height: 16),
            sections[i],
          ],
        ],
      );
    }

    final rows = <Widget>[];
    for (var i = 0; i < sections.length; i += columnCount) {
      final rowChildren = <Widget>[];
      for (var col = 0; col < columnCount; col++) {
        if (col > 0) {
          rowChildren.add(const SizedBox(width: 16));
        }
        final index = i + col;
        if (index < sections.length) {
          rowChildren.add(Expanded(child: sections[index]));
        } else {
          rowChildren.add(const Expanded(child: SizedBox.shrink()));
        }
      }
      if (rows.isNotEmpty) {
        rows.add(const SizedBox(height: 16));
      }
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rowChildren,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}
