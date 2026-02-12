enum AttendanceStatus { present, absent, late }

class AttendanceRecord {
  final String id;
  final String sessionId;
  final String studentId;
  final AttendanceStatus status;
  final String? note;
  final DateTime timestamp;

  AttendanceRecord({
    required this.id,
    required this.sessionId,
    required this.studentId,
    required this.status,
    this.note,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sessionId': sessionId,
      'studentId': studentId,
      'status': status.index,
      'note': note,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) {
    return AttendanceRecord(
      id: map['id'],
      sessionId: map['sessionId'],
      studentId: map['studentId'],
      status: AttendanceStatus.values[map['status']],
      note: map['note'],
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}

class Student {
  final String id;
  final String fullName;
  final String studentNumber;
  final String sectionId;

  Student({
    required this.id,
    required this.fullName,
    required this.studentNumber,
    required this.sectionId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'studentNumber': studentNumber,
      'sectionId': sectionId,
    };
  }

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'],
      fullName: map['fullName'],
      studentNumber: map['studentNumber'],
      sectionId: map['sectionId'],
    );
  }
}

class Section {
  final String id;
  final String subjectId;
  final String name;

  Section({required this.id, required this.subjectId, required this.name});

  Map<String, dynamic> toMap() {
    return {'id': id, 'subjectId': subjectId, 'name': name};
  }

  factory Section.fromMap(Map<String, dynamic> map) {
    return Section(
      id: map['id'],
      subjectId: map['subjectId'],
      name: map['name'],
    );
  }
}

class Subject {
  final String id;
  final String teacherId;
  final String name;

  Subject({required this.id, required this.teacherId, required this.name});

  Map<String, dynamic> toMap() {
    return {'id': id, 'teacherId': teacherId, 'name': name};
  }

  factory Subject.fromMap(Map<String, dynamic> map) {
    return Subject(
      id: map['id'],
      teacherId: map['teacherId'],
      name: map['name'],
    );
  }
}

class Teacher {
  final String id;
  final String name;
  final String universityName;
  final String email;

  Teacher({
    required this.id,
    required this.name,
    required this.universityName,
    required this.email,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'universityName': universityName,
      'email': email,
    };
  }

  factory Teacher.fromMap(Map<String, dynamic> map) {
    return Teacher(
      id: map['id'],
      name: map['name'],
      universityName: map['universityName'],
      email: map['email'],
    );
  }
}
