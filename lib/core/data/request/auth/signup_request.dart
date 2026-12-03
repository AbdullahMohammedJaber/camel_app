import 'dart:io';

class SignupRequestModel {
  final String fullName;
  final String phoneNumber;
  final String password;
  final String roleName;
  final File frontIdentityImage;
  final File backIdentityImage;
  final File selfieWithIdentityImage;

  SignupRequestModel({
    required this.fullName,
    required this.phoneNumber,
    required this.password,
    required this.roleName,
    required this.frontIdentityImage,
    required this.backIdentityImage,
    required this.selfieWithIdentityImage,
  });

  Map<String, dynamic> toQueryParameters() {
    return {
      'FullName': fullName,
      'PhoneNumber': phoneNumber,
      'Password': password,
      'RoleName': roleName,
    };
  }

  Map<String, File> toFiles() {
    return {
      'FrontIdentityImage': frontIdentityImage,
      'BackIdentityImage': backIdentityImage,
      'SelfieWithIdentityImage': selfieWithIdentityImage,
    };
  }
}
