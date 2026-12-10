import 'package:flutter/material.dart';

class LifeoraTemplate {
  const LifeoraTemplate({
    required this.name,
    required this.category,
    required this.description,
    required this.icon,
  });

  final String name;
  final String category;
  final String description;
  final IconData icon;
}

const List<LifeoraTemplate> lifeoraTemplates = [
  LifeoraTemplate(name: 'The Perfect Day', category: 'Daily', description: 'A balanced outline for your day.', icon: Icons.wb_sunny_outlined),
  LifeoraTemplate(name: 'Time Block Planner', category: 'Daily', description: 'Give focused time to important activities.', icon: Icons.view_timeline_outlined),
  LifeoraTemplate(name: 'Top 3 Priorities', category: 'Daily', description: 'Keep your attention on three key priorities.', icon: Icons.filter_3_rounded),
  LifeoraTemplate(name: 'The Weekly Reset', category: 'Weekly', description: 'Review, organise and prepare for the week.', icon: Icons.restart_alt_rounded),
  LifeoraTemplate(name: 'Weekly Time Map', category: 'Weekly', description: 'See how your week is planned.', icon: Icons.calendar_view_week_rounded),
  LifeoraTemplate(name: 'Monthly Vision', category: 'Monthly', description: 'Set a clear direction for the month.', icon: Icons.visibility_outlined),
  LifeoraTemplate(name: 'Monthly Review', category: 'Monthly', description: 'Reflect on progress and lessons learned.', icon: Icons.assessment_outlined),
  LifeoraTemplate(name: 'Student Success', category: 'Education', description: 'Organise classes, homework and revision.', icon: Icons.school_outlined),
  LifeoraTemplate(name: 'Exam Countdown', category: 'Education', description: 'Plan preparation around an exam date.', icon: Icons.hourglass_bottom_rounded),
  LifeoraTemplate(name: 'Subject Revision Planner', category: 'Education', description: 'Structure revision by subject and topic.', icon: Icons.menu_book_outlined),
  LifeoraTemplate(name: 'Deep Work Session', category: 'Productivity', description: 'Set up a distraction-light focus session.', icon: Icons.center_focus_strong_rounded),
  LifeoraTemplate(name: 'Project Launchpad', category: 'Projects', description: 'Turn a project idea into actionable steps.', icon: Icons.rocket_launch_outlined),
  LifeoraTemplate(name: 'Project Milestones', category: 'Projects', description: 'Track important project checkpoints.', icon: Icons.flag_outlined),
  LifeoraTemplate(name: 'Goal Architect', category: 'Goals', description: 'Break a goal into practical actions.', icon: Icons.account_tree_outlined),
  LifeoraTemplate(name: '90-Day Growth Plan', category: 'Goals', description: 'Plan a focused three-month growth cycle.', icon: Icons.trending_up_rounded),
  LifeoraTemplate(name: 'Morning Ritual', category: 'Routines', description: 'Create a calm and consistent morning routine.', icon: Icons.wb_twilight_rounded),
  LifeoraTemplate(name: 'Evening Wind-Down', category: 'Routines', description: 'Build a simple end-of-day routine.', icon: Icons.nightlight_outlined),
  LifeoraTemplate(name: 'Balanced Living', category: 'Personal', description: 'Make room for different parts of life.', icon: Icons.balance_rounded),
  LifeoraTemplate(name: 'Gratitude & Reflection', category: 'Personal', description: 'Capture positive moments and reflections.', icon: Icons.favorite_border_rounded),
  LifeoraTemplate(name: 'Personal Budget Planner', category: 'Finance', description: 'Organise a simple personal spending plan.', icon: Icons.account_balance_wallet_outlined),
];
