const http = require('http');

// Función para probar el endpoint de salud
function testHealthEndpoint() {
  const options = {
    hostname: 'localhost',
    port: 3000,
    path: '/api/health',
    method: 'GET',
    headers: {
      'Content-Type': 'application/json'
    }
  };

  console.log('🔍 Probando endpoint de salud...');
  
  const req = http.request(options, (res) => {
    console.log(`📊 Status Code: ${res.statusCode}`);
    
    let data = '';
    res.on('data', (chunk) => {
      data += chunk;
    });
    
    res.on('end', () => {
      console.log('📝 Response Body:', data);
      
      if (res.statusCode === 200) {
        const response = JSON.parse(data);
        if (response.success) {
          console.log('✅ Backend funcionando correctamente');
        } else {
          console.log('❌ Backend respondió con error');
        }
      } else {
        console.log('❌ Error en el backend');
      }
    });
  });

  req.on('error', (error) => {
    console.log('❌ Error conectando con backend:', error.message);
  });

  req.end();
}

// Ejecutar prueba
testHealthEndpoint();
