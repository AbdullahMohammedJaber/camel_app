import 'package:camel_market/core/data/response/auth/user_response.dart';
import 'package:camel_market/core/server/servise.dart';

/// Response model for Auth/GetMyVerificationData.
///
/// ```json
/// "data": {
///   "frontIdentityImage": null,
///   "backIdentityImage": null,
///   "selfieWithIdentityImage": null,
///   "status": 5,
///   "rejectReason": null,
///   "canEdit": true,
///   "submittedAt": null,
///   ...
/// }
/// ```
class VerificationData {
  final String? frontIdentityImage;
  final String? backIdentityImage;
  final String? selfieWithIdentityImage;
  final int? status;
  final String? rejectReason;
  final bool? canEdit;
  final String? submittedAt;
  final String? companyName;
  final String? commercialLicense;
  final String? articlesOfAssociation;
  final String? beneficialOwnersDocument;

  const VerificationData({
    this.frontIdentityImage,
    this.backIdentityImage,
    this.selfieWithIdentityImage,
    this.status,
    this.rejectReason,
    this.canEdit,
    this.submittedAt,
    this.companyName,
    this.commercialLicense,
    this.articlesOfAssociation,
    this.beneficialOwnersDocument,
  });

  /// "Verification/abc.jpg" → "https://api.camel.market/Verification/abc.jpg"
  static String? fileUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http')) return path;
    final base =
        ApiService.url.endsWith('/')
            ? ApiService.url.substring(0, ApiService.url.length - 1)
            : ApiService.url;
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return '$base/$cleanPath';
  }

  factory VerificationData.fromJson(Map<String, dynamic> json) =>
      VerificationData(
        frontIdentityImage: _readString(json['frontIdentityImage']),
        backIdentityImage: _readString(json['backIdentityImage']),
        selfieWithIdentityImage: _readString(json['selfieWithIdentityImage']),
        status: _readInt(json['status']),
        rejectReason: _readString(json['rejectReason']),
        canEdit: json['canEdit'] is bool ? json['canEdit'] as bool : null,
        submittedAt: _readString(json['submittedAt']),
        companyName: _readString(json['companyName']),
        commercialLicense: _readString(json['commercialLicense']),
        articlesOfAssociation: _readString(json['articlesOfAssociation']),
        beneficialOwnersDocument: _readString(json['beneficialOwnersDocument']),
      );

  UserVerificationStatus get verificationState =>
      UserVerificationStatus.fromValue(status);

  bool get isActive => verificationState == UserVerificationStatus.active;

  /// The identity files were not submitted yet (any of them empty).
  bool get hasNoFiles =>
      frontIdentityImage == null ||
      backIdentityImage == null ||
      selfieWithIdentityImage == null;

  /// Maps to the user model so the existing status screens can be reused.
  Data toUserData() => Data(
    verificationStatus: status,
    isverify: isActive,
    canEditVerification: canEdit,
    verificationRejectionReason: rejectReason,
  );

  static String? _readString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static int? _readInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }
}
