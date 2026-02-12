import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_widgets.dart';
import 'package:provider/provider.dart';
import 'student_profile_screen.dart';

class AttendanceScreen extends StatefulWidget {
  final Section section;
  const AttendanceScreen({super.key, required this.section});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  Map<String, AttendanceStatus> attendanceStatus = {};
  List<Student> students = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    final appState = Provider.of<AppState>(context, listen: false);
    students = await appState.getStudentsForSection(widget.section.id);
    for (var student in students) {
      attendanceStatus[student.id] = AttendanceStatus.present;
    }
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.section.name),
        actions: [
          IconButton(
            onPressed: _saveAttendance,
            icon: const Icon(Icons.check_circle_rounded),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : students.isEmpty
          ? const Center(child: Text('No students in this section'))
          : Padding(
              padding: const EdgeInsets.only(top: 16.0),
              child: ListView.builder(
                itemCount: students.length,
                itemBuilder: (context, index) {
                  final student = students[index];
                  return _buildStudentCard(student);
                },
              ),
            ),
      bottomNavigationBar: _buildBottomActions(),
    );
  }

  Widget _buildStudentCard(Student student) {
    final status = attendanceStatus[student.id];

    return CustomCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => StudentProfileScreen(student: student),
          ),
        );
      },
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppTheme.primaryBlue.withAlpha(20),
            child: Text(
              student.fullName[0],
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryBlue,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.fullName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'ID: ${student.studentNumber}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          _buildStatusToggle(student.id, status!),
        ],
      ),
    );
  }

  Widget _buildStatusToggle(String studentId, AttendanceStatus currentStatus) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppTheme.darkBg
            : Colors.grey[100],
        borderRadius: BorderRadius.circular(30),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _statusButton(
            studentId,
            AttendanceStatus.present,
            'P',
            AppTheme.secondaryGreen,
            currentStatus,
          ),
          _statusButton(
            studentId,
            AttendanceStatus.late,
            'L',
            AppTheme.warningOrange,
            currentStatus,
          ),
          _statusButton(
            studentId,
            AttendanceStatus.absent,
            'A',
            AppTheme.errorRed,
            currentStatus,
          ),
        ],
      ),
    );
  }

  Widget _statusButton(
    String studentId,
    AttendanceStatus status,
    String label,
    Color color,
    AttendanceStatus currentStatus,
  ) {
    final isSelected = currentStatus == status;
    return GestureDetector(
      onTap: () => setState(() => attendanceStatus[studentId] = status),
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _saveAttendance,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: Text('save'.tr(), style: const TextStyle(fontSize: 18)),
      ),
    );
  }

  void _saveAttendance() async {
    final appState = Provider.of<AppState>(context, listen: false);
    final sessionId = DateTime.now().millisecondsSinceEpoch.toString();

    final records = attendanceStatus.entries.map((e) {
      return AttendanceRecord(
        id: '${sessionId}_${e.key}',
        sessionId: sessionId,
        studentId: e.key,
        status: e.value,
        timestamp: DateTime.now(),
      );
    }).toList();

    await appState.saveAttendance(records);
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('success_save'.tr())));
      Navigator.pop(context);
    }
  }
}
