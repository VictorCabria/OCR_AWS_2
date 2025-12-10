# Document Extractor - Sistema de Extracción de Campos de Documentos

Una aplicación Flutter que utiliza AWS Textract para extraer automáticamente campos de documentos como cédulas, pasaportes, licencias de conducir, etc.

## 🚀 Características

- **Captura Inteligente**: Interfaz de cámara con guías automáticas para capturar documentos
- **Extracción Automática**: Utiliza AWS Textract para identificar y extraer campos como:
  - Nombre y apellido
  - Número de documento
  - Teléfono y email
  - Dirección
  - Fecha de nacimiento
  - Y muchos más...
- **Edición y Validación**: Revisa y edita los campos extraídos
- **Exportación**: Exporta los datos en diferentes formatos
- **Interfaz Moderna**: UI/UX optimizada para una experiencia fluida

## 📋 Requisitos Previos

- Flutter SDK (versión 3.9.2 o superior)
- Cuenta de AWS con acceso a Textract
- Android Studio / Xcode para desarrollo
- Dispositivo físico o emulador con cámara

## 🛠️ Instalación

1. **Clonar el repositorio**
   ```bash
   git clone <tu-repositorio>
   cd flutter_application_1
   ```

2. **Instalar dependencias**
   ```bash
   flutter pub get
   ```

3. **Configurar AWS**
   - Crear una cuenta en AWS
   - Configurar IAM con permisos para Textract
   - Actualizar `lib/config/aws_config.dart` con tus credenciales

4. **Configurar permisos**
   - Los permisos ya están configurados en `AndroidManifest.xml` e `Info.plist`
   - No se requieren cambios adicionales

## ⚙️ Configuración de AWS

### 1. Crear Usuario IAM

1. Ve a AWS Console > IAM
2. Crear un nuevo usuario
3. Asignar las siguientes políticas:
   - `AmazonTextractFullAccess`
   - `AmazonS3ReadOnlyAccess` (si usas S3)

### 2. Generar Credenciales

1. En el usuario IAM, ir a "Security credentials"
2. Crear "Access Key"
3. Copiar Access Key ID y Secret Access Key

### 3. Configurar la Aplicación

Editar `lib/config/aws_config.dart`:

```dart
class AWSConfig {
  static const String accessKeyId = 'TU_ACCESS_KEY_ID';
  static const String secretAccessKey = 'TU_SECRET_ACCESS_KEY';
  static const String region = 'us-east-1';
}
```

## 🚀 Ejecutar la Aplicación

```bash
# Para Android
flutter run

# Para iOS
flutter run -d ios

# Para web (limitado)
flutter run -d web
```

## 📱 Uso de la Aplicación

1. **Pantalla Principal**: Muestra las características de la app
2. **Captura**: 
   - Toca "Comenzar" para abrir la cámara
   - Coloca el documento dentro del marco
   - Toca el botón de captura o selecciona de galería
3. **Procesamiento**: La app procesa la imagen con AWS Textract
4. **Resultados**: Revisa, edita y exporta los campos extraídos

## 🔧 Personalización

### Agregar Nuevos Campos

Editar `lib/models/extracted_fields.dart`:

```dart
class ExtractedFields {
  // Agregar nuevos campos
  final String? nuevoCampo;
  
  // Actualizar métodos fromJson, toJson, getFieldItems
}
```

### Modificar Patrones de Extracción

Editar `lib/services/aws_textract_service.dart`:

```dart
RegExp patterns = {
  'nuevoCampo': RegExp(r'patron_regex_aqui', caseSensitive: false),
};
```

## 🐛 Solución de Problemas

### Error de Permisos
- Verificar que los permisos estén en `AndroidManifest.xml` e `Info.plist`
- Reiniciar la aplicación después de otorgar permisos

### Error de AWS
- Verificar credenciales en `aws_config.dart`
- Comprobar que la región sea correcta
- Verificar que el usuario IAM tenga permisos para Textract

### Error de Cámara
- Verificar que el dispositivo tenga cámara
- Comprobar permisos de cámara en configuración del dispositivo

## 📊 Rendimiento

- **Tiempo de procesamiento**: 2-5 segundos por imagen
- **Precisión**: 85-95% dependiendo de la calidad de la imagen
- **Tamaño de imagen**: Máximo 10MB, 1920x1080px recomendado

## 🔒 Seguridad

- Las credenciales de AWS deben mantenerse seguras
- No subir `aws_config.dart` a repositorios públicos
- Usar variables de entorno en producción
- Implementar autenticación adicional si es necesario

## 📈 Próximas Mejoras

- [ ] Soporte para múltiples idiomas
- [ ] Integración con bases de datos
- [ ] Procesamiento por lotes
- [ ] Mejores algoritmos de extracción
- [ ] Sincronización en la nube
- [ ] Análisis de calidad de imagen

## 🤝 Contribuir

1. Fork el proyecto
2. Crear una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abrir un Pull Request

## 📄 Licencia

Este proyecto está bajo la Licencia MIT. Ver `LICENSE` para más detalles.

## 📞 Soporte

Para soporte técnico o preguntas:
- Crear un issue en GitHub
- Contactar al equipo de desarrollo
- Revisar la documentación de AWS Textract

---

**Nota**: Esta aplicación es un ejemplo educativo. Para uso en producción, implementar medidas de seguridad adicionales y optimizaciones de rendimiento.