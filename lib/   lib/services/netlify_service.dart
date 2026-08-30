import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:archive/archive.dart';

class NetlifyService {
  static const String baseUrl = 'https://api.netlify.com/api/v1';

  static Future<Map<String, dynamic>> deploySite({
    required String token,
    required String htmlContent,
  }) async {
    final archive = Archive();
    final bytes = utf8.encode(htmlContent);
    archive.addFile(ArchiveFile('index.html', bytes.length, bytes));
    final zipData = ZipEncoder().encode(archive);

    final response = await http.post(
      Uri.parse('$baseUrl/sites'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/zip',
      },
      body: Uint8List.fromList(zipData!),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('فشل النشر: ${response.statusCode} - ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> renameSite({
    required String token,
    required String siteId,
    required String newName,
  }) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/sites/$siteId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'name': newName}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('الاسم محجوز أو غير صالح، جرّب اسم آخر');
    }
  }
}
