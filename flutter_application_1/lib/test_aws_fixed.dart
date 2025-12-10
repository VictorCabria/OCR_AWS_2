import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';
import 'package:convert/convert.dart';
import 'config/aws_config.dart';

void main() async {
  print('🔍 Probando conexión AWS Textract CORREGIDA...');
  
  try {
    await testAWSTextractConnection();
  } catch (e) {
    print('❌ Error: $e');
  }
}

Future<void> testAWSTextractConnection() async {
  // Crear un payload simple para test
  Map<String, dynamic> payload = {
    'Document': {
      'Bytes': 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==' // 1x1 pixel PNG
    },
    'FeatureTypes': ['FORMS']
  };

  // Crear headers de autenticación
  Map<String, String> headers = createAWSAuthHeaders(
    AWSConfig.accessKeyId,
    AWSConfig.secretAccessKey,
    AWSConfig.region,
    'textract',
    jsonEncode(payload),
  );

  print('📤 Enviando petición a AWS Textract...');
  print('🔑 Access Key: ${AWSConfig.accessKeyId.substring(0, 8)}...');
  print('🌍 Región: ${AWSConfig.region}');
  print('📅 Fecha: ${headers['X-Amz-Date']}');
  print('🎯 Target: ${headers['X-Amz-Target']}');

  // Realizar petición
  final response = await http.post(
    Uri.parse('https://textract.${AWSConfig.region}.amazonaws.com/'),
    headers: headers,
    body: jsonEncode(payload),
  );

  print('📊 Status Code: ${response.statusCode}');
  print('📝 Response Body: ${response.body}');
  
  if (response.statusCode == 200) {
    print('✅ ¡Conexión AWS exitosa!');
  } else {
    print('❌ Error en AWS: ${response.statusCode}');
    print('📄 Detalles: ${response.body}');
  }
}

Map<String, String> createAWSAuthHeaders(
  String accessKey,
  String secretKey,
  String region,
  String service,
  String requestBody,
) {
  DateTime now = DateTime.now().toUtc();
  String dateStamp = formatDate(now, 'yyyyMMdd');
  String amzDate = formatDate(now, 'yyyyMMddTHHmmssZ');
  String algorithm = 'AWS4-HMAC-SHA256';

  // Paso 1: Crear la Canonical Request CORREGIDA
  String httpMethod = 'POST';
  String canonicalUri = '/';
  String canonicalQueryString = '';
  
  // CORREGIR: Headers deben estar en orden alfabético
  String canonicalHeaders = 'content-type:application/x-amz-json-1.1\n'
      'host:textract.$region.amazonaws.com\n'
      'x-amz-date:$amzDate\n'
      'x-amz-target:Textract.AnalyzeDocument\n';
  String signedHeaders = 'content-type;host;x-amz-date;x-amz-target';
  String hashedRequestBody = sha256.convert(utf8.encode(requestBody)).toString();

  String canonicalRequest = '$httpMethod\n$canonicalUri\n$canonicalQueryString\n'
      '$canonicalHeaders\n$signedHeaders\n$hashedRequestBody';

  print('🔍 Canonical Request CORREGIDO:');
  print(canonicalRequest);
  print('---');

  // Paso 2: Crear la String to Sign
  String credentialScope = '$dateStamp/$region/$service/aws4_request';
  String hashedCanonicalRequest = sha256.convert(utf8.encode(canonicalRequest)).toString();
  String stringToSign = '$algorithm\n$amzDate\n$credentialScope\n$hashedCanonicalRequest';

  print('🔍 String to Sign:');
  print(stringToSign);
  print('---');

  // Paso 3: Calcular la Signature
  List<int> kSecret = utf8.encode('AWS4$secretKey');
  List<int> kDate = hmacSha256(kSecret, dateStamp);
  List<int> kRegion = hmacSha256(kDate, region);
  List<int> kService = hmacSha256(kRegion, service);
  List<int> kSigning = hmacSha256(kService, 'aws4_request');
  String signature = hex.encode(hmacSha256(kSigning, stringToSign));

  print('🔍 Signature: $signature');

  // Paso 4: Añadir la Signature a la solicitud
  String authorizationHeader = '$algorithm '
      'Credential=$accessKey/$credentialScope, '
      'SignedHeaders=$signedHeaders, '
      'Signature=$signature';

  return {
    'Content-Type': 'application/x-amz-json-1.1',
    'X-Amz-Date': amzDate,
    'X-Amz-Target': 'Textract.AnalyzeDocument',
    'Authorization': authorizationHeader,
  };
}

List<int> hmacSha256(List<int> key, String data) {
  final hmac = Hmac(sha256, key);
  return hmac.convert(utf8.encode(data)).bytes;
}

String formatDate(DateTime dateTime, String format) {
  String year = dateTime.year.toString().padLeft(4, '0');
  String month = dateTime.month.toString().padLeft(2, '0');
  String day = dateTime.day.toString().padLeft(2, '0');
  String hour = dateTime.hour.toString().padLeft(2, '0');
  String minute = dateTime.minute.toString().padLeft(2, '0');
  String second = dateTime.second.toString().padLeft(2, '0');

  if (format == 'yyyyMMdd') {
    return '$year$month$day';
  } else if (format == 'yyyyMMddTHHmmssZ') {
    return '${year}${month}${day}T${hour}${minute}${second}Z';
  }
  return '';
}
