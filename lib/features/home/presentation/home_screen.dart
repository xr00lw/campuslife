import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import 'widgets/deadlines_section.dart';
import 'widgets/home_header.dart';
import 'widgets/stats_row.dart';
import 'widgets/today_classes_section.dart';

/// Dashboard: greeting, stats, today's classes and upcoming deadlines.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HomeHeader(),
              SizedBox(height: AppSpacing.md),
              StatsRow(),
              SizedBox(height: AppSpacing.lg),
              TodayClassesSection(),
              SizedBox(height: AppSpacing.md),
              DeadlinesSection(),
            ],
          ),
        ),
      ),
    );
  }
}
