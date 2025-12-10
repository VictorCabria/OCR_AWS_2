# 🚀 Guía Visual: Configurar AWS Textract

## 📋 Pasos Detallados

### **PASO 1: Crear Cuenta AWS** ⏱️ 5 minutos

1. **Ir a [aws.amazon.com](https://aws.amazon.com)**
2. **Clic en "Crear una cuenta AWS"** (esquina superior derecha)
3. **Completar formulario**:
   ```
   Email: tu-email@ejemplo.com
   Contraseña: [segura]
   Nombre: Tu Nombre
   Teléfono: +1234567890
   País: Colombia
   ```
4. **Verificación de identidad**:
   - Tarjeta de crédito (NO se cobra nada)
   - Código SMS
5. **Seleccionar plan "Básico"** (gratuito)

### **PASO 2: Configurar IAM** ⏱️ 10 minutos

#### 2.1 Ir a IAM Console
1. En AWS Console, busca **"IAM"** en la barra de búsqueda
2. Clic en **"IAM"** (Identity and Access Management)

#### 2.2 Crear Usuario
1. Clic en **"Users"** (izquierda)
2. Clic en **"Create user"**
3. **Nombre**: `textract-user`
4. **Access type**: ✅ **Programmatic access**
5. Clic **"Next"**

#### 2.3 Asignar Permisos
1. Seleccionar **"Attach policies directly"**
2. Buscar: `AmazonTextractFullAccess`
3. ✅ Marcar la casilla
4. Opcional: Buscar `AmazonS3ReadOnlyAccess` y marcarla
5. Clic **"Next"** → **"Create user"**

#### 2.4 Crear Access Keys
1. Clic en el usuario `textract-user` creado
2. Pestaña **"Security credentials"**
3. Clic **"Create access key"**
4. Tipo: **"Application running outside AWS"**
5. **¡IMPORTANTE!** Copiar y guardar:
   ```
   Access Key ID: AKIA...
   Secret Access Key: wJalr...
   ```

### **PASO 3: Configurar tu App** ⏱️ 2 minutos

#### 3.1 Editar Configuración
Abrir archivo: `lib/config/aws_config.dart`

```dart
class AWSConfig {
  // ⚠️ REEMPLAZA CON TUS CREDENCIALES REALES
  static const String accessKeyId = 'AKIA...'; // Tu Access Key ID
  static const String secretAccessKey = 'wJalr...'; // Tu Secret Key
  static const String region = 'us-east-1';
}
```

#### 3.2 Probar la Aplicación
```bash
flutter run
```

## 💰 **Costos y Límites**

### **Capa Gratuita (3 meses)**
- ✅ **1,000 páginas/mes** - Detectar texto
- ✅ **100 páginas/mes** - Analizar documentos
- ✅ **Sin costo inicial**

### **Después de la Capa Gratuita**
- 📄 **$0.0015 por página** - Detectar texto
- 📄 **$0.015 por página** - Analizar documentos

### **Ejemplo de Costos**
- **100 documentos/mes**: ~$0.15 USD
- **1,000 documentos/mes**: ~$1.50 USD
- **10,000 documentos/mes**: ~$15 USD

## 🔧 **Solución de Problemas**

### **Error: "Access Denied"**
- ✅ Verificar que el usuario IAM tenga `AmazonTextractFullAccess`
- ✅ Comprobar que las credenciales sean correctas
- ✅ Verificar que la región sea `us-east-1`

### **Error: "Invalid credentials"**
- ✅ Verificar que Access Key ID y Secret Key sean correctos
- ✅ Verificar que no haya espacios extra
- ✅ Regenerar credenciales si es necesario

### **Error: "Region not supported"**
- ✅ Cambiar región a `us-east-1`
- ✅ Verificar que Textract esté disponible en tu región

## 📊 **Monitoreo de Costos**

### **AWS Cost Explorer**
1. AWS Console → **Billing** → **Cost Explorer**
2. Filtrar por servicio: **"Textract"**
3. Ver costos por día/mes

### **CloudWatch Logs**
1. AWS Console → **CloudWatch** → **Logs**
2. Crear log group para Textract
3. Monitorear errores y rendimiento

## 🔒 **Seguridad**

### **Mejores Prácticas**
- ✅ **Nunca subir credenciales a repositorios públicos**
- ✅ **Usar variables de entorno en producción**
- ✅ **Rotar access keys regularmente**
- ✅ **Implementar IAM roles en lugar de access keys**

### **Variables de Entorno (Recomendado)**
```dart
// En lugar de hardcodear credenciales
static const String accessKeyId = String.fromEnvironment('AWS_ACCESS_KEY_ID');
static const String secretAccessKey = String.fromEnvironment('AWS_SECRET_ACCESS_KEY');
```

## 📞 **Soporte**

### **Recursos AWS**
- 📚 [Documentación Textract](https://docs.aws.amazon.com/textract/)
- 💬 [Foro AWS](https://repost.aws/)
- 🆘 [Soporte AWS](https://aws.amazon.com/support/)

### **Comunidad**
- Stack Overflow: `amazon-textract`
- GitHub: Issues del proyecto
- Discord: Servidores de Flutter

---

## ✅ **Checklist de Configuración**

- [ ] Cuenta AWS creada
- [ ] Usuario IAM creado con permisos Textract
- [ ] Access Keys generadas y guardadas
- [ ] Credenciales actualizadas en `aws_config.dart`
- [ ] Aplicación probada con `flutter run`
- [ ] Primera extracción de documento exitosa

**¡Listo!** Con estos pasos tendrás AWS Textract funcionando correctamente. 🎉
