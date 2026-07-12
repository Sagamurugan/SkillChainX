enum CertificateStatus {
  pending,
  verified,
  rejected;

  String get displayName {
    switch (this) {
      case CertificateStatus.pending:
        return 'Pending Review';
      case CertificateStatus.verified:
        return 'Blockchain Verified';
      case CertificateStatus.rejected:
        return 'Rejected';
    }
  }
}

class CertificateModel {
  final String id;
  final String studentId;
  final String studentName;
  final String title;
  final String institution;
  final String issueDate;
  final String credentialId;
  final CertificateStatus status;
  final String? fileUrl;
  final String? blockchainHash;
  final String? blockchainTxId;
  final String? blockchainTimestamp;
  final String? remarks;

  CertificateModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.title,
    required this.institution,
    required this.issueDate,
    required this.credentialId,
    required this.status,
    this.fileUrl,
    this.blockchainHash,
    this.blockchainTxId,
    this.blockchainTimestamp,
    this.remarks,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'title': title,
      'institution': institution,
      'issueDate': issueDate,
      'credentialId': credentialId,
      'status': status.name,
      'fileUrl': fileUrl,
      'blockchainHash': blockchainHash,
      'blockchainTxId': blockchainTxId,
      'blockchainTimestamp': blockchainTimestamp,
      'remarks': remarks,
    };
  }

  factory CertificateModel.fromJson(Map<String, dynamic> json) {
    return CertificateModel(
      id: json['id'] as String,
      studentId: json['studentId'] as String? ?? 'std_01',
      studentName: json['studentName'] as String? ?? 'Alex Rivera',
      title: json['title'] as String,
      institution: json['institution'] as String,
      issueDate: json['issueDate'] as String,
      credentialId: json['credentialId'] as String,
      status: CertificateStatus.values.byName(json['status'] as String),
      fileUrl: json['fileUrl'] as String?,
      blockchainHash: json['blockchainHash'] as String?,
      blockchainTxId: json['blockchainTxId'] as String?,
      blockchainTimestamp: json['blockchainTimestamp'] as String?,
      remarks: json['remarks'] as String?,
    );
  }
}

class ProjectModel {
  final String id;
  final String title;
  final String description;
  final List<String> skills;
  final String? githubUrl;
  final String? liveUrl;
  final String? imageUrl;

  ProjectModel({
    required this.id,
    required this.title,
    required this.description,
    required this.skills,
    this.githubUrl,
    this.liveUrl,
    this.imageUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'skills': skills,
      'githubUrl': githubUrl,
      'liveUrl': liveUrl,
      'imageUrl': imageUrl,
    };
  }

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      skills: List<String>.from(json['skills'] as List),
      githubUrl: json['githubUrl'] as String?,
      liveUrl: json['liveUrl'] as String?,
      imageUrl: json['imageUrl'] as String?,
    );
  }
}

class InternshipModel {
  final String id;
  final String companyName;
  final String role;
  final String duration;
  final String description;
  final CertificateStatus status;
  final String? blockchainHash;
  final String? blockchainTxId;

  InternshipModel({
    required this.id,
    required this.companyName,
    required this.role,
    required this.duration,
    required this.description,
    required this.status,
    this.blockchainHash,
    this.blockchainTxId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'companyName': companyName,
      'role': role,
      'duration': duration,
      'description': description,
      'status': status.name,
      'blockchainHash': blockchainHash,
      'blockchainTxId': blockchainTxId,
    };
  }

  factory InternshipModel.fromJson(Map<String, dynamic> json) {
    return InternshipModel(
      id: json['id'] as String,
      companyName: json['companyName'] as String,
      role: json['role'] as String,
      duration: json['duration'] as String,
      description: json['description'] as String,
      status: CertificateStatus.values.byName(json['status'] as String),
      blockchainHash: json['blockchainHash'] as String?,
      blockchainTxId: json['blockchainTxId'] as String?,
    );
  }
}

class HackathonModel {
  final String id;
  final String name;
  final String projectName;
  final String description;
  final String achievement;
  final CertificateStatus status;
  final String? blockchainHash;
  final String? blockchainTxId;

  HackathonModel({
    required this.id,
    required this.name,
    required this.projectName,
    required this.description,
    required this.achievement,
    required this.status,
    this.blockchainHash,
    this.blockchainTxId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'projectName': projectName,
      'description': description,
      'achievement': achievement,
      'status': status.name,
      'blockchainHash': blockchainHash,
      'blockchainTxId': blockchainTxId,
    };
  }

  factory HackathonModel.fromJson(Map<String, dynamic> json) {
    return HackathonModel(
      id: json['id'] as String,
      name: json['name'] as String,
      projectName: json['projectName'] as String,
      description: json['description'] as String,
      achievement: json['achievement'] as String,
      status: CertificateStatus.values.byName(json['status'] as String),
      blockchainHash: json['blockchainHash'] as String?,
      blockchainTxId: json['blockchainTxId'] as String?,
    );
  }
}

enum MilestoneType {
  certificate,
  project,
  internship,
  hackathon;

  String get displayName {
    switch (this) {
      case MilestoneType.certificate:
        return 'Certificate Verified';
      case MilestoneType.project:
        return 'Project Built';
      case MilestoneType.internship:
        return 'Internship Completed';
      case MilestoneType.hackathon:
        return 'Hackathon Participation';
    }
  }
}

class TimelineMilestone {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final MilestoneType type;

  TimelineMilestone({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.type,
  });
}
