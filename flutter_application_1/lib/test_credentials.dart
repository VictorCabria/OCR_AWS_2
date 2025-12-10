import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';
import 'package:convert/convert.dart';
import 'config/aws_config.dart';

void main() async {
  print('🔍 Verificando credenciales AWS...');
  
  try {
    // Test con AWS STS (más simple que Textract)
    await testAWSCredentials();
  } catch (e) {
    print('❌ Error: $e');
  }
}

Future<void> testAWSCredentials() async {
  // Crear payload para AWS STS GetCallerIdentity (más simple)
  Map<String, dynamic> payload = {};

  // Crear headers de autenticación
  Map<String, String> headers = createAWSAuthHeaders(
    AWSConfig.accessKeyId,
    AWSConfig.secretAccessKey,
    AWSConfig.region,
    'sts',
    jsonEncode(payload),
  );

  print('📤 Enviando petición a AWS STS...');
  print('🔑 Access Key: ${AWSConfig.accessKeyId}');
  print('🔑 Secret Key: ${AWSConfig.secretAccessKey.substring(0, 8)}...');
  print('🌍 Región: ${AWSConfig.region}');

  // Realizar petición a STS
  final response = await http.post(
    Uri.parse('https://sts.${AWSConfig.region}.amazonaws.com/'),
    headers: headers,
    body: jsonEncode(payload),
  );

  print('📊 Status Code: ${response.statusCode}');
  print('📝 Response Body: ${response.body}');
  
  if (response.statusCode == 200) {
    print('✅ ¡Credenciales AWS válidas!');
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

  // Paso 1: Crear la Canonical Request
  String httpMethod = 'POST';
  String canonicalUri = '/';
  String canonicalQueryString = '';
  String canonicalHeaders = 'content-type:application/x-amz-json-1.1\n'
      'host:$service.$region.amazonaws.com\n'
      'x-amz-date:$amzDate\n';
  String signedHeaders = 'content-type;host;x-amz-date';
  String hashedRequestBody = sha256.convert(utf8.encode(requestBody)).toString();

  String canonicalRequest = '$httpMethod\n$canonicalUri\n$canonicalQueryString\n'
      '$canonicalHeaders\n$signedHeaders\n$hashedRequestBody';

  print('🔍 Canonical Request:');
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
