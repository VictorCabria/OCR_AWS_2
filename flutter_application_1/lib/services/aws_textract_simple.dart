import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';
import 'package:convert/convert.dart';
import '../models/extracted_fields.dart';
import '../config/aws_config.dart';

class AWSTextractSimpleService {
  static Future<ExtractedFields> extractFieldsFromImage(String imagePath) async {
    try {
      File imageFile = File(imagePath);
      Uint8List imageBytes = await imageFile.readAsBytes();
      String base64Image = base64Encode(imageBytes);

      // Crear el payload para AWS Textract
      Map<String, dynamic> payload = {
        'Document': {
          'Bytes': base64Image
        },
        'FeatureTypes': ['FORMS', 'TABLES']
      };

      // Crear headers con autenticación AWS Signature V4
      Map<String, String> headers = _createAWSAuthHeaders(
        AWSConfig.accessKeyId,
        AWSConfig.secretAccessKey,
        AWSConfig.region,
        'textract',
        jsonEncode(payload),
      );

      // Realizar la petición HTTP POST a AWS Textract
      final response = await http.post(
        Uri.parse('https://textract.${AWSConfig.region}.amazonaws.com/'),
        headers: headers,
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> responseData = jsonDecode(response.body);
        return _parseTextractResponse(responseData);
      } else {
        throw Exception('Error en AWS Textract: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error procesando imagen: $e');
    }
  }

  // Crear headers de autenticación AWS Signature Version 4
  static Map<String, String> _createAWSAuthHeaders(
    String accessKey,
    String secretKey,
    String region,
    String service,
    String requestBody,
  ) {
    DateTime now = DateTime.now().toUtc();
    String dateStamp = _formatDate(now, 'yyyyMMdd');
    String amzDate = _formatDate(now, 'yyyyMMddTHHmmssZ');
    String algorithm = 'AWS4-HMAC-SHA256';

    // Paso 1: Crear la Canonical Request
    String httpMethod = 'POST';
    String canonicalUri = '/';
    String canonicalQueryString = '';
    String canonicalHeaders = 'content-type:application/x-amz-json-1.1\n'
        'host:textract.$region.amazonaws.com\n'
        'x-amz-date:$amzDate\n'
        'x-amz-target:Textract.AnalyzeDocument\n';
    String signedHeaders = 'content-type;host;x-amz-date;x-amz-target';
    String hashedRequestBody = sha256.convert(utf8.encode(requestBody)).toString();

    String canonicalRequest = '$httpMethod\n$canonicalUri\n$canonicalQueryString\n'
        '$canonicalHeaders\n$signedHeaders\n$hashedRequestBody';

    // Paso 2: Crear la String to Sign
    String credentialScope = '$dateStamp/$region/$service/aws4_request';
    String hashedCanonicalRequest = sha256.convert(utf8.encode(canonicalRequest)).toString();
    String stringToSign = '$algorithm\n$amzDate\n$credentialScope\n$hashedCanonicalRequest';

    // Paso 3: Calcular la Signature
    List<int> kSecret = utf8.encode('AWS4$secretKey');
    List<int> kDate = _hmacSha256(kSecret, dateStamp);
    List<int> kRegion = _hmacSha256(kDate, region);
    List<int> kService = _hmacSha256(kRegion, service);
    List<int> kSigning = _hmacSha256(kService, 'aws4_request');
    String signature = hex.encode(_hmacSha256(kSigning, stringToSign));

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

  static List<int> _hmacSha256(List<int> key, String data) {
    final hmac = Hmac(sha256, key);
    return hmac.convert(utf8.encode(data)).bytes;
  }

  static String _formatDate(DateTime dateTime, String format) {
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

  // Parsear respuesta de Textract
  static ExtractedFields _parseTextractResponse(Map<String, dynamic> response) {
    List<dynamic> blocks = response['Blocks'] ?? [];
    String fullText = '';
    Map<String, String> formFields = {};
    
    // Extraer texto y campos de formulario
    for (var block in blocks) {
      if (block['BlockType'] == 'LINE') {
        fullText += '${block['Text']} ';
      } else if (block['BlockType'] == 'KEY_VALUE_SET') {
        String? key = _getKeyFromBlock(block, blocks);
        String? value = _getValueFromBlock(block, blocks);
        if (key != null && value != null) {
          formFields[key.toLowerCase()] = value;
        }
      }
    }

    // Extraer campos específicos
    return _extractFieldsFromText(fullText, formFields);
  }

  // Métodos auxiliares para extraer claves y valores de KEY_VALUE_SET
  static String? _getKeyFromBlock(Map<String, dynamic> block, List<dynamic> allBlocks) {
    if (block['BlockType'] == 'KEY_VALUE_SET' && block['EntityTypes'] != null && block['EntityTypes'].contains('KEY')) {
      List<dynamic> relationship = block['Relationships'] ?? [];
      for (var rel in relationship) {
        if (rel['Type'] == 'CHILD') {
          String text = '';
          for (var id in rel['Ids']) {
            var childBlock = allBlocks.firstWhere((b) => b['Id'] == id, orElse: () => null);
            if (childBlock != null && childBlock['BlockType'] == 'WORD') {
              text += '${childBlock['Text']} ';
            }
          }
          return text.trim();
        }
      }
    }
    return null;
  }

  static String? _getValueFromBlock(Map<String, dynamic> block, List<dynamic> allBlocks) {
    if (block['BlockType'] == 'KEY_VALUE_SET' && block['EntityTypes'] != null && block['EntityTypes'].contains('VALUE')) {
      List<dynamic> relationship = block['Relationships'] ?? [];
      for (var rel in relationship) {
        if (rel['Type'] == 'CHILD') {
          String text = '';
          for (var id in rel['Ids']) {
            var childBlock = allBlocks.firstWhere((b) => b['Id'] == id, orElse: () => null);
            if (childBlock != null && childBlock['BlockType'] == 'WORD') {
              text += '${childBlock['Text']} ';
            }
          }
          return text.trim();
        }
      }
    }
    return null;
  }

  // Extraer campos específicos del texto
  static ExtractedFields _extractFieldsFromText(String text, Map<String, String> formFields) {
    Map<String, String> extractedFields = {};
    
    // Patrones para extraer información específica
    Map<String, RegExp> patterns = {
      'nombre': RegExp(r'(?:nombre|name|nombres?)\s*:?\s*([a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+)', caseSensitive: false),
      'apellido': RegExp(r'(?:apellido|lastname|surname|apellidos?)\s*:?\s*([a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+)', caseSensitive: false),
      'numeroDocumento': RegExp(r'(?:cedula|cedula|documento|id|identificacion)\s*:?\s*(\d+)', caseSensitive: false),
      'telefono': RegExp(r'(?:telefono|phone|tel|celular)\s*:?\s*(\d{7,15})', caseSensitive: false),
      'email': RegExp(r'([a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,})', caseSensitive: false),
      'fechaNacimiento': RegExp(r'(?:fecha\s*nacimiento|birth|nacimiento)\s*:?\s*(\d{1,2}[/-]\d{1,2}[/-]\d{2,4})', caseSensitive: false),
      'direccion': RegExp(r'(?:direccion|address|domicilio)\s*:?\s*([a-zA-Z0-9\s#-]+)', caseSensitive: false),
    };

    patterns.forEach((key, pattern) {
      Match? match = pattern.firstMatch(text);
      if (match != null) {
        extractedFields[key] = match.group(1)?.trim() ?? '';
      }
    });

    // Combinar con campos de formulario
    formFields.forEach((key, value) {
      if (!extractedFields.containsKey(key)) {
        extractedFields[key] = value;
      }
    });

    return ExtractedFields(
      nombre: extractedFields['nombre'],
      apellido: extractedFields['apellido'],
      numeroDocumento: extractedFields['numeroDocumento'],
      telefono: extractedFields['telefono'],
      email: extractedFields['email'],
      fechaNacimiento: extractedFields['fechaNacimiento'],
      direccion: extractedFields['direccion'],
      confidence: 0.85,
      extractedAt: DateTime.now(),
    );
  }
}

