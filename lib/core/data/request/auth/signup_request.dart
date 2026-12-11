class SignupRequestModel {
  final String fullName;
  final String phoneNumber;
  final String password;
  final String roleName;

  SignupRequestModel({
    required this.fullName,
    required this.phoneNumber,
    required this.password,
    required this.roleName,
  });

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'password': password,
      'roleName': roleName,
    };
  }
}
