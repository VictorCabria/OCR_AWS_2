import 'dart:io';
import 'package:flutter/material.dart';
import '../models/extracted_fields.dart';

class ResultsScreen extends StatefulWidget {
  final ExtractedFields extractedFields;
  final String imagePath;

  const ResultsScreen({
    super.key,
    required this.extractedFields,
    required this.imagePath,
  });

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  bool _isEditing = false;
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    final fieldItems = widget.extractedFields.getFieldItems();
    for (var item in fieldItems) {
      _controllers[item.label] = TextEditingController(text: item.value);
    }
  }

  @override
  void dispose() {
    _controllers.values.forEach((controller) => controller.dispose());
    super.dispose();
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  void _saveChanges() {
    // Aquí implementarías la lógica para guardar los cambios
    setState(() {
      _isEditing = false;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Cambios guardados exitosamente'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _exportData() {
    // Implementar exportación de datos
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exportar Datos'),
        content: const Text('¿En qué formato deseas exportar los datos?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Exportar como JSON
            },
            child: const Text('JSON'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Exportar como CSV
            },
            child: const Text('CSV'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fieldItems = widget.extractedFields.getFieldItems();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campos Extraídos'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _toggleEdit,
            icon: Icon(_isEditing ? Icons.check : Icons.edit),
            tooltip: _isEditing ? 'Guardar' : 'Editar',
          ),
          IconButton(
            onPressed: _exportData,
            icon: const Icon(Icons.download),
            tooltip: 'Exportar',
          ),
        ],
      ),
      body: Column(
        children: [
          // Imagen del documento
          Container(
            height: 200,
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(widget.imagePath),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Información de confianza
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getConfidenceColor().withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _getConfidenceColor(),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.analytics,
                  color: _getConfidenceColor(),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Confianza: ${(widget.extractedFields.confidence * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: _getConfidenceColor(),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  'Extraído: ${_formatDateTime(widget.extractedFields.extractedAt)}',
                  style: TextStyle(
                    color: _getConfidenceColor(),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Lista de campos extraídos
          Expanded(
            child: fieldItems.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.document_scanner,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No se encontraron campos',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Intenta con una imagen más clara',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: fieldItems.length,
                    itemBuilder: (context, index) {
                      final item = fieldItems[index];
                      return _buildFieldCard(item);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: _isEditing
          ? FloatingActionButton.extended(
              onPressed: _saveChanges,
              backgroundColor: Colors.green,
              icon: const Icon(Icons.save, color: Colors.white),
              label: const Text(
                'Guardar',
                style: TextStyle(color: Colors.white),
              ),
            )
          : null,
    );
  }

  Widget _buildFieldCard(FieldItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getFieldIcon(item.label),
                  color: Colors.blue[600],
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getConfidenceColor(item.confidence).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${(item.confidence * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                      color: _getConfidenceColor(item.confidence),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _isEditing
                ? TextField(
                    controller: _controllers[item.label],
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  )
                : Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Text(
                      item.value,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  IconData _getFieldIcon(String label) {
    switch (label.toLowerCase()) {
      case 'nombre':
        return Icons.person;
      case 'apellido':
        return Icons.person_outline;
      case 'número de documento':
      case 'cedula':
        return Icons.badge;
      case 'teléfono':
        return Icons.phone;
      case 'email':
        return Icons.email;
      case 'dirección':
        return Icons.location_on;
      case 'fecha de nacimiento':
        return Icons.cake;
      case 'fecha de expedición':
        return Icons.calendar_today;
      case 'lugar de expedición':
        return Icons.place;
      case 'nacionalidad':
        return Icons.flag;
      case 'profesión':
        return Icons.work;
      case 'estado civil':
        return Icons.favorite;
      case 'género':
        return Icons.person_pin;
      case 'rh':
        return Icons.bloodtype;
      case 'fecha de vencimiento':
        return Icons.schedule;
      default:
        return Icons.text_fields;
    }
  }

  Color _getConfidenceColor([double? confidence]) {
    final conf = confidence ?? widget.extractedFields.confidence;
    if (conf >= 0.8) return Colors.green;
    if (conf >= 0.6) return Colors.orange;
    return Colors.red;
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
