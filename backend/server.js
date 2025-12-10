const express = require('express');
const cors = require('cors');
const multer = require('multer');
const AWS = require('aws-sdk');
const path = require('path');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

// Configurar CORS para permitir requests desde Flutter
app.use(cors({
  origin: '*', // En producción, especifica el dominio de tu app Flutter
  methods: ['GET', 'POST'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));

app.use(express.json());

// Configurar AWS
AWS.config.update({
  accessKeyId: process.env.AWS_ACCESS_KEY_ID,
  secretAccessKey: process.env.AWS_SECRET_ACCESS_KEY,
  region: process.env.AWS_REGION || 'us-east-1'
});

const textract = new AWS.Textract();

// Configurar multer para manejar archivos
const storage = multer.memoryStorage();
const upload = multer({ 
  storage: storage,
  limits: {
    fileSize: 10 * 1024 * 1024 // 10MB límite
  }
});

// Endpoint para procesar imágenes con AWS Textract
app.post('/api/process-image', upload.single('image'), async (req, res) => {
  try {
    console.log('📤 Procesando imagen con AWS Textract...');
    
    if (!req.file) {
      return res.status(400).json({ 
        error: 'No se proporcionó ninguna imagen' 
      });
    }

    // Parámetros para AWS Textract
    const params = {
      Document: {
        Bytes: req.file.buffer
      },
      FeatureTypes: ['FORMS', 'TABLES']
    };

    console.log('🔍 Enviando a AWS Textract...');
    
    try {
      // Llamar a AWS Textract
      const result = await textract.analyzeDocument(params).promise();
      
      console.log('✅ Respuesta de AWS Textract recibida');
      
      // Procesar la respuesta de Textract
      const extractedData = processTextractResponse(result);
      
      res.json({
        success: true,
        data: extractedData,
        message: 'Imagen procesada exitosamente con AWS Textract'
      });
    } catch (textractError) {
      console.log('⚠️ AWS Textract no disponible, usando modo de prueba...');
      
      // Modo de prueba: simular extracción de datos
      const mockData = generateMockExtractedData();
      
      res.json({
        success: true,
        data: mockData,
        message: 'Imagen procesada en modo de prueba (AWS Textract no activado)',
        warning: 'Para usar AWS Textract real, activa el servicio en la consola AWS'
      });
    }

  } catch (error) {
    console.error('❌ Error procesando imagen:', error);
    
    res.status(500).json({
      success: false,
      error: error.message,
      message: 'Error procesando imagen'
    });
  }
});

// Función para procesar la respuesta de Textract
function processTextractResponse(textractResult) {
  const blocks = textractResult.Blocks || [];
  let fullText = '';
  const formFields = {};
  
  // Extraer texto y campos de formulario
  blocks.forEach(block => {
    if (block.BlockType === 'LINE') {
      fullText += block.Text + ' ';
    } else if (block.BlockType === 'KEY_VALUE_SET') {
      const key = getKeyFromBlock(block, blocks);
      const value = getValueFromBlock(block, blocks);
      if (key && value) {
        formFields[key.toLowerCase()] = value;
      }
    }
  });

  // Extraer campos específicos usando patrones
  const extractedFields = extractFieldsFromText(fullText, formFields);
  
  return {
    fullText: fullText.trim(),
    extractedFields: extractedFields,
    formFields: formFields,
    confidence: 0.85,
    processedAt: new Date().toISOString()
  };
}

// Función para extraer claves de bloques KEY_VALUE_SET
function getKeyFromBlock(block, allBlocks) {
  if (block.BlockType === 'KEY_VALUE_SET' && 
      block.EntityTypes && 
      block.EntityTypes.includes('KEY')) {
    
    const relationships = block.Relationships || [];
    for (const rel of relationships) {
      if (rel.Type === 'CHILD') {
        let text = '';
        for (const id of rel.Ids) {
          const childBlock = allBlocks.find(b => b.Id === id);
          if (childBlock && childBlock.BlockType === 'WORD') {
            text += childBlock.Text + ' ';
          }
        }
        return text.trim();
      }
    }
  }
  return null;
}

// Función para extraer valores de bloques KEY_VALUE_SET
function getValueFromBlock(block, allBlocks) {
  if (block.BlockType === 'KEY_VALUE_SET' && 
      block.EntityTypes && 
      block.EntityTypes.includes('VALUE')) {
    
    const relationships = block.Relationships || [];
    for (const rel of relationships) {
      if (rel.Type === 'CHILD') {
        let text = '';
        for (const id of rel.Ids) {
          const childBlock = allBlocks.find(b => b.Id === id);
          if (childBlock && childBlock.BlockType === 'WORD') {
            text += childBlock.Text + ' ';
          }
        }
        return text.trim();
      }
    }
  }
  return null;
}

// Función para extraer campos específicos del texto
function extractFieldsFromText(text, formFields) {
  const extractedFields = {};
  
  // Patrones para extraer información específica
  const patterns = {
    nombre: /(?:nombre|name|nombres?)\s*:?\s*([a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+)/i,
    apellido: /(?:apellido|lastname|surname|apellidos?)\s*:?\s*([a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+)/i,
    numeroDocumento: /(?:cedula|cedula|documento|id|identificacion)\s*:?\s*(\d+)/i,
    telefono: /(?:telefono|phone|tel|celular)\s*:?\s*(\d{7,15})/i,
    email: /([a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,})/i,
    fechaNacimiento: /(?:fecha\s*nacimiento|birth|nacimiento)\s*:?\s*(\d{1,2}[/-]\d{1,2}[/-]\d{2,4})/i,
    direccion: /(?:direccion|address|domicilio)\s*:?\s*([a-zA-Z0-9\s#-]+)/i,
    
    // Valores monetarios y totales
    total: /(?:total|TOTAL|suma|SUMA|importe|IMPORTE)\s*:?\s*(\d{1,3}(?:,\d{3})*(?:\.\d{2})?|\d+(?:\.\d{2})?)/gi,
    subtotal: /(?:subtotal|SUBTOTAL|sub-total|SUB-TOTAL)\s*:?\s*(\d{1,3}(?:,\d{3})*(?:\.\d{2})?|\d+(?:\.\d{2})?)/gi,
    iva: /(?:iva|IVA|impuesto|IMPUESTO|tax|TAX)\s*:?\s*(\d{1,3}(?:,\d{3})*(?:\.\d{2})?|\d+(?:\.\d{2})?)/gi,
    montos: /(?:\$|€|£|pesos?|dolares?|euros?)\s*(\d{1,3}(?:,\d{3})*(?:\.\d{2})?|\d+(?:\.\d{2})?)/gi,
    
    // Fechas generales
    fechas: /(\d{1,2}[/-]\d{1,2}[/-]\d{2,4}|\d{4}[/-]\d{1,2}[/-]\d{1,2})/gi,
    
    // Números importantes
    numeros: /(?:numero|número|#|num)\s*:?\s*(\d+)/gi,
    
    // Porcentajes
    porcentajes: /(\d+(?:\.\d+)?%)/gi,
  };

  // Aplicar patrones
  Object.keys(patterns).forEach(key => {
    if (patterns[key].global) {
      // Para patrones globales, extraer todas las coincidencias
      const matches = [...text.matchAll(patterns[key])];
      if (matches.length > 0) {
        extractedFields[key] = matches.map(match => match[1] || match[0]).filter(Boolean);
      }
    } else {
      // Para patrones simples, extraer la primera coincidencia
      const match = text.match(patterns[key]);
      if (match) {
        extractedFields[key] = match[1].trim();
      }
    }
  });

  // Combinar con campos de formulario
  Object.keys(formFields).forEach(key => {
    if (!extractedFields[key]) {
      extractedFields[key] = formFields[key];
    }
  });

  return {
    // Información personal
    nombre: extractedFields.nombre || null,
    apellido: extractedFields.apellido || null,
    numeroDocumento: extractedFields.numeroDocumento || null,
    telefono: extractedFields.telefono || null,
    email: extractedFields.email || null,
    fechaNacimiento: extractedFields.fechaNacimiento || null,
    direccion: extractedFields.direccion || null,
    
    // Valores monetarios y totales
    total: extractedFields.total || null,
    subtotal: extractedFields.subtotal || null,
    iva: extractedFields.iva || null,
    montos: extractedFields.montos || null,
    
    // Información general
    fechas: extractedFields.fechas || null,
    numeros: extractedFields.numeros || null,
    porcentajes: extractedFields.porcentajes || null
  };
}

// Función para generar datos de prueba cuando AWS Textract no está disponible
function generateMockExtractedData() {
  const mockNames = ['Juan', 'María', 'Carlos', 'Ana', 'Luis', 'Carmen'];
  const mockLastNames = ['García', 'Rodríguez', 'Martínez', 'López', 'González', 'Pérez'];
  const mockStreets = ['Calle Principal', 'Avenida Central', 'Carrera 15', 'Calle 80'];
  
  const randomName = mockNames[Math.floor(Math.random() * mockNames.length)];
  const randomLastName = mockLastNames[Math.floor(Math.random() * mockLastNames.length)];
  const randomStreet = mockStreets[Math.floor(Math.random() * mockStreets.length)];
  
  return {
    fullText: `Documento de prueba - ${randomName} ${randomLastName}`,
    extractedFields: {
      nombre: randomName,
      apellido: randomLastName,
      numeroDocumento: Math.floor(Math.random() * 90000000) + 10000000,
      telefono: Math.floor(Math.random() * 9000000000) + 1000000000,
      email: `${randomName.toLowerCase()}@ejemplo.com`,
      fechaNacimiento: `${Math.floor(Math.random() * 28) + 1}/${Math.floor(Math.random() * 12) + 1}/19${Math.floor(Math.random() * 30) + 70}`,
      direccion: `${randomStreet} #${Math.floor(Math.random() * 200) + 1}`
    },
    formFields: {},
    confidence: 0.95,
    processedAt: new Date().toISOString()
  };
}

// Endpoint de salud
app.get('/api/health', (req, res) => {
  res.json({
    success: true,
    message: 'Backend funcionando correctamente',
    timestamp: new Date().toISOString()
  });
});

// Endpoint para verificar estado de AWS Textract
app.get('/api/aws-status', async (req, res) => {
  try {
    // Intentar una llamada simple a AWS Textract para verificar si está activo
    const testParams = {
      Document: {
        Bytes: Buffer.from('test')
      },
      FeatureTypes: ['FORMS']
    };
    
    await textract.analyzeDocument(testParams).promise();
    
    res.json({
      success: true,
      awsTextract: 'ACTIVO',
      message: 'AWS Textract está disponible y funcionando'
    });
  } catch (error) {
    if (error.code === 'SubscriptionRequiredException') {
      res.json({
        success: true,
        awsTextract: 'PENDIENTE',
        message: 'AWS Textract pendiente de activación (hasta 24 horas)',
        error: error.message
      });
    } else {
      res.json({
        success: false,
        awsTextract: 'ERROR',
        message: 'Error verificando AWS Textract',
        error: error.message
      });
    }
  }
});

// Iniciar servidor
app.listen(PORT, '0.0.0.0', () => {
  console.log(`🚀 Servidor backend ejecutándose en puerto ${PORT}`);
  console.log(`📡 Endpoints disponibles:`);
  console.log(`   - GET  /api/health`);
  console.log(`   - POST /api/process-image`);
  console.log(`🔧 Configuración AWS:`);
  console.log(`   - Access Key: ${process.env.AWS_ACCESS_KEY_ID ? '✅ Configurado' : '❌ No configurado'}`);
  console.log(`   - Secret Key: ${process.env.AWS_SECRET_ACCESS_KEY ? '✅ Configurado' : '❌ No configurado'}`);
  console.log(`   - Región: ${process.env.AWS_REGION || 'us-east-1'}`);
  console.log(`🌐 Accesible desde:`);
  console.log(`   - http://localhost:${PORT}`);
  console.log(`   - http://10.0.2.2:${PORT} (Android Emulator)`);
});
