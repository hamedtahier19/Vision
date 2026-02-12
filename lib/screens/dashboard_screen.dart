import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../providers/app_state.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_widgets.dart';
import 'attendance_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    // ignore: unused_local_variable
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(context, appState, themeProvider),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  _buildStatsGrid(context),
                  const SizedBox(height: 24),
                  _buildSectionHeader(context, 'your_subjects'.tr()),
                  const SizedBox(height: 12),
                  _buildSubjectsList(appState),
                  const SizedBox(height: 24),
                  _buildSectionHeader(context, 'Recent Alerts'),
                  const SizedBox(height: 12),
                  _buildAlertsList(context),
                  const SizedBox(height: 100), // Bottom padding
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: AppTheme.secondaryGreen,
        icon: const Icon(Icons.add_task),
        label: Text('new_attendance'.tr()),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AppState appState,
    ThemeProvider themeProvider,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 32),
      decoration: const BoxDecoration(
        color: AppTheme.primaryBlue,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'welcome_back'.tr(),
                    style: TextStyle(
                      color: Colors.white.withAlpha(180),
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    appState.currentTeacher?.name ?? 'Dr. Teacher Name',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () => themeProvider.toggleTheme(),
                    icon: Icon(
                      themeProvider.isDarkMode
                          ? Icons.light_mode
                          : Icons.dark_mode,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pushNamed(context, '/reports'),
                    icon: const Icon(Icons.bar_chart, color: Colors.white),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now()),
            style: TextStyle(color: Colors.white.withAlpha(150), fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.1,
      children: [
        StatCard(
          label: 'total_students'.tr(),
          value: '240',
          icon: Icons.people_rounded,
          color: AppTheme.primaryBlue,
        ),
        StatCard(
          label: 'Today\'s Attendance',
          value: '92%',
          icon: Icons.check_circle_outline,
          color: AppTheme.secondaryGreen,
        ),
        StatCard(
          label: 'Absent Today',
          value: '18',
          icon: Icons.cancel_outlined,
          color: AppTheme.errorRed,
        ),
        StatCard(
          label: 'at_risk'.tr(),
          value: '5',
          icon: Icons.warning_amber_rounded,
          color: AppTheme.warningOrange,
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        TextButton(onPressed: () {}, child: const Text('View All')),
      ],
    );
  }

  Widget _buildSubjectsList(AppState appState) {
    if (appState.subjects.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text('No subjects added yet.'),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: appState.subjects.length,
      itemBuilder: (context, index) {
        final subject = appState.subjects[index];
        return CustomCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          onTap: () async {
            final sections = await appState.getSectionsForSubject(subject.id);
            if (sections.isNotEmpty && context.mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      AttendanceScreen(section: sections.first),
                ),
              );
            }
          },
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.book_rounded,
                  color: AppTheme.primaryBlue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const Text(
                      'Semester Fall 2023',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.grey),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlertsList(BuildContext context) {
    final alerts = [
      {
        'title': '3 reports pending submission',
        'icon': Icons.assignment_outlined,
        'color': Colors.blue,
      },
      {
        'title': 'Student Ahmed exceeded absence limit',
        'icon': Icons.error_outline,
        'color': Colors.red,
      },
    ];

    return Column(
      children: alerts
          .map(
            (alert) => CustomCard(
              padding: const EdgeInsets.all(12),
              color: (alert['color'] as Color).withAlpha(15),
              child: Row(
                children: [
                  Icon(
                    alert['icon'] as IconData,
                    color: alert['color'] as Color,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      alert['title'] as String,
                      style: TextStyle(
                        color: alert['color'] as Color,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
