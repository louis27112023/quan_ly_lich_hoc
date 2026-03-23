import 'dart:io';
import 'package:http/http.dart' as http;

void main() async {
  try {
    print('Starting robust download of sqlite3.wasm...');
    final url = Uri.parse('https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-2.4.6/sqlite3.wasm');
    
    final response = await http.get(url);
    
    if (response.statusCode == 200) {
      final file = File('web/sqlite3.wasm');
      await file.writeAsBytes(response.bodyBytes);
      print('SUCCESS! Downloaded web/sqlite3.wasm (${response.bodyBytes.length} bytes)');
    } else {
      print('FAILED: HTTP status ${response.statusCode}');
    }
  } catch (e) {
    print('CRITICAL ERROR during download: $e');
  }
}
