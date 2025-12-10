# 🚀 Guía de Configuración AWS Textract

## 📋 Pasos para Configurar AWS Textract

### 1. **Crear Cuenta AWS** (5 minutos)

1. Ve a [aws.amazon.com](https://aws.amazon.com)
2. Clic en "Crear una cuenta AWS"
3. Completa el formulario con tu información
4. Verifica tu identidad con tarjeta de crédito (no se cobra nada)
5. Selecciona el plan "Básico" (gratuito)

### 2. **Configurar IAM** (10 minutos)

1. **Ir a IAM Console**:
   - Busca "IAM" en la consola AWS
   - Clic en "Users" > "Create user"

2. **Crear Usuario**:
   - Nombre: `textract-user`
   - Access type: "Programmatic access"

3. **Asignar Permisos**:
   - Seleccionar "Attach policies directly"
   - Buscar y seleccionar: `AmazonTextractFullAccess`
   - Opcional: `AmazonS3ReadOnlyAccess`

4. **Crear Access Keys**:
   - Clic en el usuario creado
   - Pestaña "Security credentials"
   - "Create access key"
   - Tipo: "Application running outside AWS"
   - **¡IMPORTANTE!** Copia y guarda:
     - Access Key ID
     - Secret Access Key

### 3. **Configurar la Aplicación** (2 minutos)

Editar `lib/config/aws_config.dart`:

```dart
class AWSConfig {
  static const String accessKeyId = 'AKIA...'; // Tu Access Key ID
  static const String secretAccessKey = '...'; // Tu Secret Access Key
  static const String region = 'us-east-1'; // Región recomendada
}
```

### 4. **Probar la Configuración**

```bash
# Instalar dependencias
flutter pub get

# Ejecutar la aplicación
flutter run
```

## 💰 Costos y Límites

### **Capa Gratuita (3 meses)**
- ✅ **1,000 páginas/mes** - Detectar texto
- ✅ **100 páginas/mes** - Analizar documentos (formularios)
- ✅ **Sin costo inicial**

### **Después de la Capa Gratuita**
- 📄 **$0.0015 por página** - Detectar texto
- 📄 **$0.015 por página** - Analizar documentos
- 📄 **$0.025 por página** - Analizar ID (pasaportes, licencias)

### **Ejemplo de Costos**
- **100 documentos/mes**: ~$0.15 USD
- **1,000 documentos/mes**: ~$1.50 USD
- **10,000 documentos/mes**: ~$15 USD

## 🔧 Configuración Avanzada

### **Regiones Recomendadas**
- `us-east-1` (N. Virginia) - Más barato
- `us-west-2` (Oregon) - Buena latencia
- `eu-west-1` (Irlanda) - Para Europa
- `ap-southeast-1` (Singapur) - Para Asia

### **Optimizar Costos**
1. **Usar la API correcta**:
   - `DetectDocumentText` para texto simple
   - `AnalyzeDocument` para formularios estructurados

2. **Comprimir imágenes**:
   - Reducir tamaño antes de enviar
   - Máximo 10MB por imagen

3. **Implementar cache**:
   - Evitar procesar la misma imagen dos veces

## 🚨 Solución de Problemas

### **Error: "Access Denied"**
- Verificar que el usuario IAM tenga permisos para Textract
- Comprobar que las credenciales sean correctas

### **Error: "Invalid Region"**
- Verificar que la región esté disponible para Textract
- Cambiar a `us-east-1` si hay problemas

### **Error: "Image too large"**
- Reducir el tamaño de la imagen
- Comprimir antes de enviar

### **Error: "Rate limit exceeded"**
- AWS tiene límites de requests por segundo
- Implementar retry con backoff exponencial

## 📊 Monitoreo y Costos

### **AWS Cost Explorer**
1. Ve a AWS Console > Billing
2. Clic en "Cost Explorer"
3. Filtrar por servicio "Textract"
4. Ver costos por día/mes

### **CloudWatch Logs**
1. Ve a CloudWatch > Logs
2. Crear log group para Textract
3. Monitorear errores y rendimiento

## 🔒 Seguridad

### **Mejores Prácticas**
- ✅ Nunca subir credenciales a repositorios públicos
- ✅ Usar variables de entorno en producción
- ✅ Rotar access keys regularmente
- ✅ Implementar IAM roles en lugar de access keys

### **Variables de Entorno (Recomendado)**
```dart
// En lugar de hardcodear credenciales
static const String accessKeyId = String.fromEnvironment('AWS_ACCESS_KEY_ID');
static const String secretAccessKey = String.fromEnvironment('AWS_SECRET_ACCESS_KEY');
```

## 📞 Soporte

### **Recursos AWS**
- [Documentación Textract](https://docs.aws.amazon.com/textract/)
- [Foro AWS](https://repost.aws/)
- [Soporte AWS](https://aws.amazon.com/support/)

### **Comunidad**
- Stack Overflow: `amazon-textract`
- GitHub: Issues del proyecto
- Discord: Servidores de Flutter

---

**¡Listo!** Con esta configuración tendrás un sistema completo de extracción de documentos usando AWS Textract. 🎉
