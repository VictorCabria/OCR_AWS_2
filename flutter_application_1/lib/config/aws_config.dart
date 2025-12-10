// Configuración de AWS para el proyecto
// IMPORTANTE: Reemplaza estos valores con tus credenciales reales de AWS

class AWSConfig {
  // Credenciales de AWS (NO subir a repositorio público)
  // ⚠️ REEMPLAZA ESTOS VALORES CON TUS CREDENCIALES REALES
  static const String accessKeyId = 'YOUR_AWS_ACCESS_KEY_ID'; // Tu Access Key ID
  static const String secretAccessKey = 'YOUR_AWS_SECRET_ACCESS_KEY'; // Tu Secret Access Key
  static const String region = 'us-east-1'; // Región recomendada
  
  // Configuración de servicios
  static const String textractEndpoint = 'https://textract.$region.amazonaws.com/';
  static const String s3BucketName = 'your-document-extractor-bucket';
  
  // Configuración de la aplicación
  static const String appName = 'Document Extractor';
  static const String appVersion = '1.0.0';
  
  // Límites de procesamiento
  static const int maxImageSizeMB = 10;
  static const int maxImageWidth = 1920;
  static const int maxImageHeight = 1080;
  
  // Configuración de confianza
  static const double minConfidenceThreshold = 0.6;
  static const double highConfidenceThreshold = 0.8;
}

// Instrucciones para configurar AWS:
/*
1. Crear una cuenta en AWS (https://aws.amazon.com/)
2. Ir a IAM (Identity and Access Management)
3. Crear un usuario con permisos para Textract
4. Generar Access Key y Secret Key
5. Reemplazar los valores en este archivo
6. Configurar Textract en la región deseada

Permisos necesarios para el usuario IAM:
- textract:DetectDocumentText
- textract:AnalyzeDocument
- s3:GetObject (si usas S3 para almacenar imágenes)
- s3:PutObject (si usas S3 para almacenar imágenes)

Regiones recomendadas:
- us-east-1 (N. Virginia)
- us-west-2 (Oregon)
- eu-west-1 (Irlanda)
- ap-southeast-1 (Singapur)
*/
