class SignupRequestModel {
  final String fullName;
  final String phoneNumber;
  final String password;
  final String roleName;

  /// Required: the backend answers "يرجى اختيار الدولة" without it.
  final int countryId;

  SignupRequestModel({
    required this.fullName,
    required this.phoneNumber,
    required this.password,
    required this.roleName,
    required this.countryId,
  });

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'password': password,
      'roleName': roleName,
      'countryId': countryId,
    };
  }
}
