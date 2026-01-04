import 'dart:convert';
import 'dart:io';
import 'package:doctor_registration/core/api/xml_parder.dart';
import 'package:http/http.dart' as http;

class ApiClient {
  static const Duration timeoutDuration = Duration(seconds: 30);

  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'X-Requested-With': 'XMLHttpRequest',
  };

  static Future<Map<String, dynamic>> post({
    required String url,
    required Map<String, dynamic> body,
  }) async {
    try {
      print('═══════════════════════════════════════');
      print('POST Request to: $url');
      print('Request Body: ${jsonEncode(body)}');
      print('Request Headers: $headers');
      print('═══════════════════════════════════════');

      final response = await http
          .post(Uri.parse(url), headers: headers, body: jsonEncode(body))
          .timeout(
            timeoutDuration,
            onTimeout: () {
              throw Exception(
                'Request timeout. Please check your internet connection.',
              );
            },
          );

      print('Response Status Code: ${response.statusCode}');
      print('Response Content-Type: ${response.headers['content-type']}');
      print('Response Body Length: ${response.body.length}');
      print(
        'Response Body Preview: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}...',
      );

      // Check if response is successful
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final contentType = response.headers['content-type'] ?? '';

        // Check if response is XML
        if (contentType.contains('xml') ||
            response.body.trim().startsWith('<?xml')) {
          print('Parsing XML response...');
          final doctorData = XmlParser.parseDoctorFromXml(response.body);
          print('Parsed Doctor Data: $doctorData');

          return {
            'success': true,
            'data': {'d': doctorData},
            'statusCode': response.statusCode,
          };
        } else {
          // Try JSON parsing
          try {
            final jsonData = jsonDecode(response.body);
            return {
              'success': true,
              'data': jsonData,
              'statusCode': response.statusCode,
            };
          } catch (e) {
            print('JSON parsing failed: $e');
            // Return success with basic data
            return {
              'success': true,
              'data': {
                'd': {'Name': body['Name'], 'Email': body['Email']},
              },
              'statusCode': response.statusCode,
            };
          }
        }
      } else {
        print('Request failed with status ${response.statusCode}');
        return {
          'success': false,
          'error': 'Request failed with status: ${response.statusCode}',
          'statusCode': response.statusCode,
          'body': response.body,
        };
      }
    } on SocketException catch (e) {
      print('❌ SocketException: $e');
      return {
        'success': false,
        'error':
            'Cannot connect to server!\n\n'
            'Possible reasons:\n'
            '• No internet connection\n'
            '• API server is not accessible\n'
            '• Wrong network (use WiFi that can access ${Uri.parse(url).host})\n'
            '• Firewall blocking the connection\n\n'
            'The API works in Postman, so:\n'
            '1. Check your device internet\n'
            '2. Make sure you\'re on the same network\n'
            '3. Try restarting the app',
      };
    } on HttpException catch (e) {
      print('❌ HttpException: $e');
      return {'success': false, 'error': 'HTTP error: ${e.message}'};
    } on FormatException catch (e) {
      print('❌ FormatException: $e');
      return {'success': false, 'error': 'Invalid response format from server'};
    } catch (e, stackTrace) {
      print('❌ Unexpected error: $e');
      print('Stack trace: $stackTrace');
      return {'success': false, 'error': 'Error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> get({required String url}) async {
    try {
      print('═══════════════════════════════════════');
      print('GET Request to: $url');
      print('Request Headers: $headers');
      print('═══════════════════════════════════════');

      final response = await http
          .get(Uri.parse(url), headers: headers)
          .timeout(
            timeoutDuration,
            onTimeout: () {
              throw Exception(
                'Request timeout. Please check your internet connection.',
              );
            },
          );

      print('Response Status Code: ${response.statusCode}');
      print('Response Content-Type: ${response.headers['content-type']}');
      print('Response Body Length: ${response.body.length}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final contentType = response.headers['content-type'] ?? '';

        // Check if response is XML
        if (contentType.contains('xml') ||
            response.body.trim().startsWith('<?xml')) {
          print('Parsing XML response...');

          // Check if it's a feed (list) or single entry
          if (response.body.contains('<feed')) {
            final doctors = XmlParser.parseDoctorListFromXml(response.body);
            print('Parsed ${doctors.length} doctors');
            return {
              'success': true,
              'data': {
                'd': {'results': doctors},
              },
              'statusCode': response.statusCode,
            };
          } else {
            // Single entry
            final doctorData = XmlParser.parseDoctorFromXml(response.body);
            print('Parsed Doctor Data: $doctorData');
            return {
              'success': true,
              'data': {'d': doctorData},
              'statusCode': response.statusCode,
            };
          }
        } else {
          // Try JSON parsing
          try {
            final jsonData = jsonDecode(response.body);
            return {
              'success': true,
              'data': jsonData,
              'statusCode': response.statusCode,
            };
          } catch (e) {
            print('JSON parsing failed: $e');
            return {
              'success': true,
              'data': {
                'd': {'results': []},
              },
              'statusCode': response.statusCode,
            };
          }
        }
      } else {
        print('Request failed with status ${response.statusCode}');
        return {
          'success': false,
          'error': 'Request failed with status: ${response.statusCode}',
          'statusCode': response.statusCode,
          'body': response.body,
        };
      }
    } on SocketException catch (e) {
      print('❌ SocketException: $e');
      return {
        'success': false,
        'error':
            'Cannot connect to server!\n\n'
            'Possible reasons:\n'
            '• No internet connection\n'
            '• API server is not accessible\n'
            '• Wrong network\n'
            '• Firewall blocking the connection',
      };
    } on HttpException catch (e) {
      print('❌ HttpException: $e');
      return {'success': false, 'error': 'HTTP error: ${e.message}'};
    } on FormatException catch (e) {
      print('❌ FormatException: $e');
      return {'success': false, 'error': 'Invalid response format from server'};
    } catch (e, stackTrace) {
      print('❌ Unexpected error: $e');
      print('Stack trace: $stackTrace');
      return {'success': false, 'error': 'Error: ${e.toString()}'};
    }
  }
}
