import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../models/extracted_fields.dart';
import '../config/aws_config.dart';

class AWSTextractService {
  // Usar configuración desde AWSConfig
  static String get _accessKeyId => AWSConfig.accessKeyId;
  static String get _secretAccessKey => AWSConfig.secretAccessKey;
  static String get _region => AWSConfig.region;
  static const String _service = 'textract';
  static String get _endpoint => 'https://textract.$_region.amazonaws.com/';

  // Método para extraer texto de una imagen usando AWS Textract
  static Future<ExtractedFields> extractFieldsFromImage(String imagePath) async {
    try {
      // Leer la imagen
      File imageFile = File(imagePath);
      Uint8List imageBytes = await imageFile.readAsBytes();
      
      // Convertir a base64
      String base64Image = base64Encode(imageBytes);
      
      // Crear el payload para AWS Textract - API AnalyzeDocument
      Map<String, dynamic> payload = {
        'Document': {
          'Bytes': base64Image
        },
        'FeatureTypes': ['FORMS', 'TABLES'] // Mejor extracción de campos
      };

      // Crear headers con autenticación AWS
      Map<String, String> headers = await _createAuthHeaders(payload);
      headers['Content-Type'] = 'application/x-amz-json-1.1';
      headers['X-Amz-Target'] = 'Textract.AnalyzeDocument';

      // Hacer la petición a AWS Textract
      final response = await http.post(
        Uri.parse(_endpoint),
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

  // Método para extraer campos específicos usando AWS Textract Forms
  static Future<ExtractedFields> extractFormFieldsFromImage(String imagePath) async {
    try {
      File imageFile = File(imagePath);
      Uint8List imageBytes = await imageFile.readAsBytes();
      String base64Image = base64Encode(imageBytes);
      
      Map<String, dynamic> payload = {
        'Document': {
          'Bytes': base64Image
        }
      };

      Map<String, String> headers = await _createAuthHeaders(payload);
      headers['Content-Type'] = 'application/x-amz-json-1.1';
      headers['X-Amz-Target'] = 'Textract.AnalyzeDocument';
      headers['X-Amz-Content-Sha256'] = 'UNSIGNED-PAYLOAD';

      final response = await http.post(
        Uri.parse(_endpoint),
        headers: headers,
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> responseData = jsonDecode(response.body);
        return _parseFormResponse(responseData);
      } else {
        throw Exception('Error en AWS Textract Forms: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error procesando formulario: $e');
    }
  }

  // Crear headers de autenticación AWS
  static Future<Map<String, String>> _createAuthHeaders(Map<String, dynamic> payload) async {
    // Generar fecha en formato ISO 8601 basic format requerido por AWS
    DateTime now = DateTime.now().toUtc();
    String dateStamp = _formatDate(now, 'yyyyMMdd');
    String amzDate = _formatDate(now, 'yyyyMMddTHHmmssZ');
    
    return {
      'Authorization': 'AWS4-HMAC-SHA256 Credential=$_accessKeyId/$dateStamp/$_region/$_service/aws4_request',
      'X-Amz-Date': amzDate,
    };
  }

  // Formatear fecha según ISO 8601 basic format (SIN milisegundos/microsegundos)
  static String _formatDate(DateTime dateTime, String format) {
    // Crear un DateTime sin milisegundos/microsegundos
    DateTime cleanDateTime = DateTime.utc(
      dateTime.year,
      dateTime.month,
      dateTime.day,
      dateTime.hour,
      dateTime.minute,
      dateTime.second,
    );
    
    String year = cleanDateTime.year.toString().padLeft(4, '0');
    String month = cleanDateTime.month.toString().padLeft(2, '0');
    String day = cleanDateTime.day.toString().padLeft(2, '0');
    String hour = cleanDateTime.hour.toString().padLeft(2, '0');
    String minute = cleanDateTime.minute.toString().padLeft(2, '0');
    String second = cleanDateTime.second.toString().padLeft(2, '0');

    if (format == 'yyyyMMdd') {
      return '$year$month$day';
    } else if (format == 'yyyyMMddTHHmmssZ') {
      return '${year}${month}${day}T${hour}${minute}${second}Z';
    }
    return '';
  }

  // Parsear respuesta de detección de texto
  static ExtractedFields _parseTextractResponse(Map<String, dynamic> response) {
    List<dynamic> blocks = response['Blocks'] ?? [];
    String fullText = '';
    
    // Extraer todo el texto
    for (var block in blocks) {
      if (block['BlockType'] == 'LINE') {
        fullText += '${block['Text']} ';
      }
    }

    // Intentar extraer campos específicos usando patrones
    return _extractFieldsFromText(fullText);
  }

  // Parsear respuesta de formularios
  static ExtractedFields _parseFormResponse(Map<String, dynamic> response) {
    List<dynamic> blocks = response['Blocks'] ?? [];
    Map<String, String> formFields = {};
    
    // Extraer campos de formulario
    for (var block in blocks) {
      if (block['BlockType'] == 'KEY_VALUE_SET') {
        String? key = _getKeyFromBlock(block, blocks);
        String? value = _getValueFromBlock(block, blocks);
        if (key != null && value != null) {
          formFields[key.toLowerCase()] = value;
        }
      }
    }

    return _mapFormFieldsToExtractedFields(formFields);
  }

  // Extraer campos específicos del texto usando patrones
  static ExtractedFields _extractFieldsFromText(String text) {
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

    return ExtractedFields(
      nombre: extractedFields['nombre'],
      apellido: extractedFields['apellido'],
      numeroDocumento: extractedFields['numeroDocumento'],
      telefono: extractedFields['telefono'],
      email: extractedFields['email'],
      fechaNacimiento: extractedFields['fechaNacimiento'],
      direccion: extractedFields['direccion'],
      confidence: 0.8, // Confianza estimada
      extractedAt: DateTime.now(),
    );
  }

  // Mapear campos de formulario a ExtractedFields
  static ExtractedFields _mapFormFieldsToExtractedFields(Map<String, String> formFields) {
    return ExtractedFields(
      nombre: formFields['nombre'] ?? formFields['name'] ?? formFields['first_name'],
      apellido: formFields['apellido'] ?? formFields['lastname'] ?? formFields['last_name'],
      numeroDocumento: formFields['cedula'] ?? formFields['documento'] ?? formFields['id'],
      telefono: formFields['telefono'] ?? formFields['phone'] ?? formFields['telephone'],
      email: formFields['email'] ?? formFields['correo'],
      direccion: formFields['direccion'] ?? formFields['address'] ?? formFields['domicilio'],
      fechaNacimiento: formFields['fecha_nacimiento'] ?? formFields['birth_date'],
      confidence: 0.9, // Mayor confianza en formularios estructurados
      extractedAt: DateTime.now(),
    );
  }

  // Métodos auxiliares para extraer claves y valores de bloques
  static String? _getKeyFromBlock(Map<String, dynamic> block, List<dynamic> allBlocks) {
    // Implementación simplificada - en una app real usarías la estructura completa de AWS
    return null;
  }

  static String? _getValueFromBlock(Map<String, dynamic> block, List<dynamic> allBlocks) {
    // Implementación simplificada - en una app real usarías la estructura completa de AWS
    return null;
  }
}
