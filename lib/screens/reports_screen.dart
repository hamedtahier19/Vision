import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_widgets.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reports & Export')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildExportSection(context),
            const SizedBox(height: 32),
            Text(
              'Historical Reports',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildHistoryList(context),
          ],
        ),
      ),
    );
  }

  Widget _buildExportSection(BuildContext context) {
    return Column(
      children: [
        _buildExportOption(
          context,
          'Full Subject Report',
          'Export detailed PDF for all sections',
          Icons.picture_as_pdf_rounded,
          AppTheme.errorRed,
        ),
        const SizedBox(height: 16),
        _buildExportOption(
          context,
          'Excel Export (All Students)',
          'Generate spreadsheet for final grading',
          Icons.table_chart_rounded,
          AppTheme.secondaryGreen,
        ),
        const SizedBox(height: 16),
        _buildExportOption(
          context,
          'Attendance Trend Summary',
          'Analytical report of semester progress',
          Icons.analytics_rounded,
          AppTheme.accentCyan,
        ),
      ],
    );
  }

  Widget _buildExportOption(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return CustomCard(
      onTap: () {},
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          const Icon(Icons.download_rounded, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildHistoryList(BuildContext context) {
    final history = [
      {
        'date': 'Oct 25, 2023',
        'title': 'CS101 - Section A',
        'count': '28 Present',
      },
      {
        'date': 'Oct 23, 2023',
        'title': 'CS201 - Section B',
        'count': '25 Present',
      },
      {
        'date': 'Oct 20, 2023',
        'title': 'CS301 - Section A',
        'count': '27 Present',
      },
    ];

    return Column(
      children: history
          .map(
            (item) => CustomCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['date']!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        item['title']!,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    item['count']!,
                    style: const TextStyle(
                      color: AppTheme.secondaryGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
