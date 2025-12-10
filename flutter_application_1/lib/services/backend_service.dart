import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import '../models/extracted_fields.dart';

class BackendService {
  // URL del backend (usar IP real de la máquina)
  static const String baseUrl = 'http://192.168.1.14:3000';
  
  // Endpoint para procesar imágenes
  static const String processImageEndpoint = '$baseUrl/api/process-image';
  
  // Endpoint de salud
  static const String healthEndpoint = '$baseUrl/api/health';

  // Verificar si el backend está funcionando
  static Future<bool> checkBackendHealth() async {
    try {
      final response = await http.get(
        Uri.parse(healthEndpoint),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('❌ Error conectando con backend: $e');
      return false;
    }
  }

  // Procesar imagen con AWS Textract a través del backend
  static Future<ExtractedFields> processImage(String imagePath) async {
    try {
      print('📤 Enviando imagen al backend...');
      
      // Verificar que el archivo existe
      File imageFile = File(imagePath);
      if (!await imageFile.exists()) {
        throw Exception('El archivo de imagen no existe');
      }

      // Crear multipart request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(processImageEndpoint),
      );

      // Añadir la imagen al request
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          imagePath,
          filename: path.basename(imagePath),
        ),
      );

      // Headers
      request.headers.addAll({
        'Content-Type': 'multipart/form-data',
      });

      print('🔍 Enviando petición al backend...');
      
      // Enviar request
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print('📊 Status Code: ${response.statusCode}');
      print('📝 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['success'] == true) {
          print('✅ Imagen procesada exitosamente');
          return _parseBackendResponse(data['data']);
        } else {
          throw Exception('Error del backend: ${data['message']}');
        }
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception('Error del servidor: ${errorData['message']}');
      }
    } catch (e) {
      print('❌ Error procesando imagen: $e');
      throw Exception('Error procesando imagen: $e');
    }
  }

  // Parsear respuesta del backend
  static ExtractedFields _parseBackendResponse(Map<String, dynamic> data) {
    final extractedFields = data['extractedFields'] as Map<String, dynamic>;
    
    return ExtractedFields(
      // Información personal
      nombre: _safeString(extractedFields['nombre']),
      apellido: _safeString(extractedFields['apellido']),
      numeroDocumento: _safeString(extractedFields['numeroDocumento']),
      telefono: _safeString(extractedFields['telefono']),
      email: _safeString(extractedFields['email']),
      fechaNacimiento: _safeString(extractedFields['fechaNacimiento']),
      direccion: _safeString(extractedFields['direccion']),
      
      // Nuevos campos del backend
      fechas: _safeStringList(extractedFields['fechas']),
      montos: _safeStringList(extractedFields['montos']),
      numeros: _safeStringList(extractedFields['numeros']),
      porcentajes: _safeStringList(extractedFields['porcentajes']),
      codigoPostal: _safeStringList(extractedFields['codigoPostal']),
      empresa: _safeString(extractedFields['empresa']),
      cargo: _safeString(extractedFields['cargo']),
      referencia: _safeStringList(extractedFields['referencia']),
      urls: _safeStringList(extractedFields['urls']),
      idioma: _safeString(extractedFields['idioma']),
      telefonosAdicionales: _safeStringList(extractedFields['telefonosAdicionales']),
      emailsAdicionales: _safeStringList(extractedFields['emailsAdicionales']),
      total: _safeStringList(extractedFields['total']),
      subtotal: _safeStringList(extractedFields['subtotal']),
      iva: _safeStringList(extractedFields['iva']),
      
      confidence: 0.85,
      extractedAt: DateTime.now(),
    );
  }

  // Función auxiliar para convertir cualquier tipo a String de forma segura
  static String? _safeString(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }
  
  // Función auxiliar para convertir listas de forma segura
  static List<String>? _safeStringList(dynamic value) {
    if (value == null) return null;
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    return null;
  }
}
