import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../student/domain/models/student_models.dart';
import '../../domain/repositories/institution_repository.dart';

class MockInstitutionRepository implements InstitutionRepository {
  final SharedPreferences _prefs;

  MockInstitutionRepository(this._prefs);

  static const String _globalCertsKey = 'scx_global_certificates';

  List<CertificateModel> _loadAllCertificates() {
    final jsonStr = _prefs.getString(_globalCertsKey);
    if (jsonStr == null) return [];
    try {
      final decoded = jsonDecode(jsonStr) as List;
      return decoded.map((e) => CertificateModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  void _saveAllCertificates(List<CertificateModel> list) {
    _prefs.setString(_globalCertsKey, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  @override
  Future<List<CertificateModel>> getPendingRequests(String institutionName) async {
    final allCerts = _loadAllCertificates();
    return allCerts.where((cert) =>
        cert.institution.toLowerCase().trim() == institutionName.toLowerCase().trim() &&
        cert.status == CertificateStatus.pending).toList();
  }

  @override
  Future<List<CertificateModel>> getVerificationHistory(String institutionName) async {
    final allCerts = _loadAllCertificates();
    return allCerts.where((cert) =>
        cert.institution.toLowerCase().trim() == institutionName.toLowerCase().trim() &&
        cert.status != CertificateStatus.pending).toList();
  }

  @override
  Future<void> processVerification(
    String certificateId,
    CertificateStatus status, {
    String? remarks,
  }) async {
    // Artificial network delay to experience premium loader
    await Future.delayed(const Duration(milliseconds: 1200));

    final allCerts = _loadAllCertificates();
    final index = allCerts.indexWhere((cert) => cert.id == certificateId);
    
    if (index != -1) {
      final cert = allCerts[index];
      
      String? hash;
      String? txId;
      String? timestamp;

      if (status == CertificateStatus.verified) {
        // 1. Calculate SHA-256 Hash of certificate details
        final inputBytes = utf8.encode('${cert.studentId}:${cert.credentialId}:${cert.title}:${DateTime.now().millisecondsSinceEpoch}');
        hash = sha256.convert(inputBytes).toString();

        // 2. Generate simulated transaction ID
        final txInputBytes = utf8.encode(hash + DateTime.now().toIso8601String());
        txId = '0x' + sha256.convert(txInputBytes).toString().substring(0, 40);
        
        timestamp = DateTime.now().toIso8601String();
      }

      final updatedCert = CertificateModel(
        id: cert.id,
        studentId: cert.studentId,
        studentName: cert.studentName,
        title: cert.title,
        institution: cert.institution,
        issueDate: cert.issueDate,
        credentialId: cert.credentialId,
        status: status,
        fileUrl: cert.fileUrl,
        blockchainHash: hash ?? cert.blockchainHash,
        blockchainTxId: txId ?? cert.blockchainTxId,
        blockchainTimestamp: timestamp ?? cert.blockchainTimestamp,
        remarks: remarks ?? cert.remarks,
      );

      allCerts[index] = updatedCert;
      _saveAllCertificates(allCerts);
    } else {
      throw Exception('Certificate request not found.');
    }
  }
}
