import 'package:xml/xml.dart';

class XmlParser {
  /// Parse SAP OData XML response to extract doctor data
  static Map<String, dynamic> parseDoctorFromXml(String xmlString) {
    try {
      final document = XmlDocument.parse(xmlString);

      // Find the properties element
      final properties = document.findAllElements('m:properties').first;

      // Extract data from XML
      final data = <String, dynamic>{};

      for (final element in properties.children.whereType<XmlElement>()) {
        final key = element.name.local;
        final value = element.innerText;

        // Convert key from d:Name format to Name
        final cleanKey = key.startsWith('d:') ? key.substring(2) : key;
        data[cleanKey] = value;
      }

      return data;
    } catch (e) {
      print('Error parsing XML: $e');
      return {};
    }
  }

  /// Parse SAP OData XML feed (list of doctors)
  static List<Map<String, dynamic>> parseDoctorListFromXml(String xmlString) {
    try {
      final document = XmlDocument.parse(xmlString);
      final entries = document.findAllElements('entry');

      final doctors = <Map<String, dynamic>>[];

      for (final entry in entries) {
        final properties = entry.findElements('m:properties').first;
        final data = <String, dynamic>{};

        for (final element in properties.children.whereType<XmlElement>()) {
          final key = element.name.local;
          final value = element.innerText;
          data[key] = value;
        }

        doctors.add(data);
      }

      return doctors;
    } catch (e) {
      print('Error parsing XML list: $e');
      return [];
    }
  }

  /// Extract ID from XML response
  static String extractIdFromXml(String xmlString) {
    try {
      final document = XmlDocument.parse(xmlString);

      // Try to find d:ID element
      final idElements = document.findAllElements('d:ID');
      if (idElements.isNotEmpty) {
        return idElements.first.innerText;
      }

      // Try to find ID in the id element
      final idTags = document.findAllElements('id');
      if (idTags.isNotEmpty) {
        final idText = idTags.first.innerText;
        final guidMatch = RegExp(r"guid'([^']+)'").firstMatch(idText);
        if (guidMatch != null) {
          return guidMatch.group(1) ?? '';
        }
      }

      return '';
    } catch (e) {
      print('Error extracting ID: $e');
      return '';
    }
  }
}
