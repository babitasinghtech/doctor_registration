class DoctorModel {
  final String id;
  final String name;
  final String email;
  final String gender;
  final String phoneNo;
  final String? whatsappNo;
  final String? age;
  final String? practisingFromMonth;
  final String? practisingFromYear;
  final String? countryCode;

  DoctorModel({
    required this.id,
    required this.name,
    required this.email,
    required this.gender,
    required this.phoneNo,
    this.whatsappNo,
    this.age,
    this.practisingFromMonth,
    this.practisingFromYear,
    this.countryCode,
  });

  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    return DoctorModel(
      id: json['Id']?.toString() ?? '',
      name: json['Name']?.toString() ?? '',
      email: json['Email']?.toString() ?? '',
      gender: json['Gender']?.toString() ?? '',
      phoneNo: json['PhoneNo']?.toString() ?? '',
      whatsappNo: json['WhatsappNo']?.toString(),
      age: json['Age']?.toString(),
      practisingFromMonth: json['PractisingFromMonth']?.toString(),
      practisingFromYear: json['PractisingFromYear']?.toString(),
      countryCode: json['CountryCode']?.toString(),
    );
  }

  String get genderDisplay {
    switch (gender.toUpperCase()) {
      case 'M':
        return 'Male';
      case 'F':
        return 'Female';
      default:
        return 'Other';
    }
  }

  String get practisingFrom {
    if (practisingFromMonth != null && practisingFromYear != null) {
      return '$practisingFromMonth/$practisingFromYear';
    }
    return 'N/A';
  }
}
