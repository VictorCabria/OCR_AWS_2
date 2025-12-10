import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';
import 'package:convert/convert.dart';
import '../models/extracted_fields.dart';
import '../config/aws_config.dart';

class AWSTextractRealService {
  // Implementación real de AWS Textract con autenticación correcta
  
  static Future<ExtractedFields> extractFieldsFromImage(String imagePath) async {
    try {
      // Leer la imagen
      File imageFile = File(imagePath);
      Uint8List imageBytes = await imageFile.readAsBytes();
      
      // Crear el payload
      Map<String, dynamic> payload = {
        'Document': {
          'Bytes': base64Encode(imageBytes)
        },
        'FeatureTypes': ['FORMS', 'TABLES']
      };

      // Crear headers con autenticación AWS correcta
      Map<String, String> headers = await _createAWSAuthHeaders(
        'POST',
        '/',
        jsonEncode(payload),
        'application/x-amz-json-1.1'
      );

      // Hacer la petición
      final response = await http.post(
        Uri.parse('https://textract.${AWSConfig.region}.amazonaws.com/'),
        headers: headers,
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> responseData = jsonDecode(response.body);
        return _parseTextractResponse(responseData);
      } else {
        print(response.body);
        throw Exception('Error en AWS Textract: ${response.statusCode} - ${response.body}');
        
      }
    } catch (e) {
      throw Exception('Error procesando imagen: $e');
    }
  }

  // Crear headers de autenticación AWS correctos
  static Future<Map<String, String>> _createAWSAuthHeaders(
    String method,
    String uri,
    String payload,
    String contentType,
  ) async {
    final now = DateTime.now().toUtc();
    // Crear DateTime sin milisegundos/microsegundos
    final cleanNow = DateTime.utc(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
      now.second,
    );
    final dateStr = _formatDate(cleanNow, 'yyyyMMddTHHmmssZ');
    final dateStamp = _formatDate(cleanNow, 'yyyyMMdd');
    
    final host = 'textract.${AWSConfig.region}.amazonaws.com';
    final service = 'textract';
    final region = AWSConfig.region;
    
    // Crear canonical request
    final canonicalUri = uri;
    final canonicalQueryString = '';
    final canonicalHeaders = 'content-type:$contentType\nhost:$host\nx-amz-date:$dateStr\nx-amz-target:Textract.AnalyzeDocument\n';
    final signedHeaders = 'content-type;host;x-amz-date;x-amz-target';
    final payloadHash = sha256.convert(utf8.encode(payload)).toString();
    
    final canonicalRequest = '$method\n$canonicalUri\n$canonicalQueryString\n$canonicalHeaders\n$signedHeaders\n$payloadHash';
    
    // Crear string to sign
    final algorithm = 'AWS4-HMAC-SHA256';
    final credentialScope = '$dateStamp/$region/$service/aws4_request';
    final stringToSign = '$algorithm\n$dateStr\n$credentialScope\n${sha256.convert(utf8.encode(canonicalRequest)).toString()}';
    
    // Crear signing key
    final signingKey = _getSignatureKey(AWSConfig.secretAccessKey, dateStamp, region, service);
    
    // Crear signature
    final signature = _hmacSha256(signingKey, stringToSign);
    
    // Crear authorization header
    final authorizationHeader = '$algorithm Credential=${AWSConfig.accessKeyId}/$credentialScope, SignedHeaders=$signedHeaders, Signature=$signature';
    
    return {
      'Content-Type': contentType,
      'Host': host,
      'X-Amz-Date': dateStr,
      'X-Amz-Target': 'Textract.AnalyzeDocument',
      'Authorization': authorizationHeader,
    };
  }

  // Crear signing key
  static String _getSignatureKey(String key, String dateStamp, String regionName, String serviceName) {
    final kDate = _hmacSha256('AWS4$key', dateStamp);
    final kRegion = _hmacSha256(kDate, regionName);
    final kService = _hmacSha256(kRegion, serviceName);
    final kSigning = _hmacSha256(kService, 'aws4_request');
    return kSigning;
  }

  // HMAC SHA256
  static String _hmacSha256(String key, String data) {
    final keyBytes = utf8.encode(key);
    final dataBytes = utf8.encode(data);
    final hmac = Hmac(sha256, keyBytes);
    final digest = hmac.convert(dataBytes);
    return hex.encode(digest.bytes);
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

  // Formatear fecha según ISO 8601 basic format (SIN milisegundos/microsegundos)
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

  // Métodos auxiliares para extraer claves y valores
  static String? _getKeyFromBlock(Map<String, dynamic> block, List<dynamic> allBlocks) {
    // Implementación simplificada
    return null;
  }

  static String? _getValueFromBlock(Map<String, dynamic> block, List<dynamic> allBlocks) {
    // Implementación simplificada
    return null;
  }
}
