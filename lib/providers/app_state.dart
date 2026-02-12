import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/database_helper.dart';

class AppState extends ChangeNotifier {
  Teacher? _currentTeacher;
  List<Subject> _subjects = [];
  bool _isLoading = true;

  Teacher? get currentTeacher => _currentTeacher;
  List<Subject> get subjects => _subjects;
  bool get isLoading => _isLoading;

  AppState() {
    _initData();
  }

  Future<void> _initData() async {
    _isLoading = true;
    notifyListeners();

    _subjects = await DatabaseHelper.instance.getSubjects();

    // If database is empty, seed it with initial mock data as per requirements
    if (_subjects.isEmpty) {
      await _seedInitialData();
      _subjects = await DatabaseHelper.instance.getSubjects();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _seedInitialData() async {
    final mockSubjects = [
      Subject(id: '1', name: 'Mathematics (CS101)', teacherId: 't1'),
      Subject(id: '2', name: 'Software Engineering', teacherId: 't1'),
      Subject(id: '3', name: 'Database Systems', teacherId: 't1'),
    ];

    for (var s in mockSubjects) {
      await DatabaseHelper.instance.insertSubject(s);

      // Add a default section for each subject
      final section = Section(
        id: 'sec_${s.id}',
        subjectId: s.id,
        name: 'Section A',
      );
      await DatabaseHelper.instance.insertSection(section);

      // Add some students to the first section
      if (s.id == '1') {
        final students = [
          Student(
            id: 'st1',
            fullName: 'Ahmed Mohammed',
            studentNumber: '2021001',
            sectionId: section.id,
          ),
          Student(
            id: 'st2',
            fullName: 'Sara Ahmed',
            studentNumber: '2021002',
            sectionId: section.id,
          ),
          Student(
            id: 'st3',
            fullName: 'Khalid Abdullah',
            studentNumber: '2021003',
            sectionId: section.id,
          ),
        ];
        for (var student in students) {
          await DatabaseHelper.instance.insertStudent(student);
        }
      }
    }
  }

  Future<List<Section>> getSectionsForSubject(String subjectId) async {
    return await DatabaseHelper.instance.getSections(subjectId);
  }

  Future<List<Student>> getStudentsForSection(String sectionId) async {
    return await DatabaseHelper.instance.getStudents(sectionId);
  }

  Future<void> login(String email, String password) async {
    // Basic mock login
    _currentTeacher = Teacher(
      id: 't1',
      name: 'Dr. Faisal Al-Sabah',
      email: email,
      universityName: 'Kuwait University',
    );
    notifyListeners();
  }

  Future<void> saveAttendance(List<AttendanceRecord> records) async {
    for (var record in records) {
      await DatabaseHelper.instance.insertAttendance(record);
    }
    notifyListeners();
  }

  Future<List<AttendanceRecord>> getAttendanceHistory(String studentId) async {
    return await DatabaseHelper.instance.getAttendanceForStudent(studentId);
  }
}
