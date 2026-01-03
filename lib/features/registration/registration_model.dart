class RegistrationModel {
  final String name;
  final String nameUpper;
  final String phoneNo;
  final String whatsappNo;
  final String countryCode;
  final String email;
  final String gender;
  final String age;
  final String ageUnit;

  RegistrationModel({
    required this.name,
    required this.nameUpper,
    required this.phoneNo,
    required this.whatsappNo,
    required this.countryCode,
    required this.email,
    required this.gender,
    required this.age,
    required this.ageUnit,
  });

  Map<String, dynamic> toJson() {
    return {
      'Name': name,
      'NameUpper': nameUpper,
      'PhoneNo': phoneNo,
      'WhatsappNo': whatsappNo,
      'CountryCode': countryCode,
      'Email': email,
      'Gender': gender,
      'Age': age,
      'AgeUnit': ageUnit,
    };
  }
}

class RegistrationResponse {
  final String? id;
  final String? name;
  final String? email;
  final String? message;
  final bool success;

  RegistrationResponse({
    this.id,
    this.name,
    this.email,
    this.message,
    required this.success,
  });

  factory RegistrationResponse.fromJson(Map<String, dynamic> json) {
    try {
      final data = json['d'] ?? json;
      return RegistrationResponse(
        success: true,
        id: data['Id']?.toString() ?? '',
        name: data['Name']?.toString() ?? '',
        email: data['Email']?.toString() ?? '',
        message: 'Registration successful',
      );
    } catch (e) {
      return RegistrationResponse(
        success: false,
        message: 'Failed to parse response',
      );
    }
  }
}
