class ApiUrls {
  static const String baseUrl = 'http://199.192.26.248:8000';
  static const String sapPath =
      '/sap/opu/odata/sap/ZCDS_C_TEST_REGISTER_NEW_CDS';

  static const String registration =
      '$baseUrl$sapPath/ZCDS_C_TEST_REGISTER_NEW';
  static const String doctorsList = '$baseUrl$sapPath/ZCDS_C_TEST_REGISTER_NEW';

  static String doctorDetail(String guid) {
    return '$baseUrl$sapPath/ZCDS_C_TEST_REGISTER_NEW(guid\'$guid\')';
  }
}
