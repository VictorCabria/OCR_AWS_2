import 'dart:convert';
import 'package:http/http.dart' as http;
import 'config/aws_config.dart';

void main() async {
  print('🔍 Probando AWS con método simple...');
  
  try {
    // Test con AWS S3 (más simple, no requiere firma compleja)
    await testAWSS3();
  } catch (e) {
    print('❌ Error: $e');
  }
}

Future<void> testAWSS3() async {
  print('📤 Probando acceso a S3...');
  print('🔑 Access Key: ${AWSConfig.accessKeyId}');
  print('🌍 Región: ${AWSConfig.region}');
  
  // Intentar listar buckets (método simple)
  String url = 'https://s3.${AWSConfig.region}.amazonaws.com/';
  
  try {
    final response = await http.get(Uri.parse(url));
    print('📊 Status Code: ${response.statusCode}');
    print('📝 Response Body: ${response.body}');
    
    if (response.statusCode == 200 || response.statusCode == 403) {
      print('✅ ¡Conexión AWS básica funciona!');
      print('📄 El error 403 es normal sin autenticación completa');
    } else {
      print('❌ Error inesperado: ${response.statusCode}');
    }
  } catch (e) {
    print('❌ Error de conexión: $e');
  }
}
