const http = require('http');

// Probar conexión con IP real
function testRealIPConnection() {
  const options = {
    hostname: '192.168.1.14',
    port: 3000,
    path: '/api/health',
    method: 'GET',
    headers: {
      'Content-Type': 'application/json'
    }
  };

  console.log('🔍 Probando conexión con IP real (192.168.1.14:3000)...');
  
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
          console.log('✅ Conexión con IP real exitosa');
          console.log('📱 La app Flutter debería poder conectarse ahora');
        } else {
          console.log('❌ Backend respondió con error');
        }
      } else {
        console.log('❌ Error en el backend');
      }
    });
  });

  req.on('error', (error) => {
    console.log('❌ Error conectando con IP real:', error.message);
    console.log('💡 Verifica que el backend esté ejecutándose en 0.0.0.0:3000');
  });

  req.end();
}

// Ejecutar prueba
testRealIPConnection();
