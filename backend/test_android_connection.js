const http = require('http');

// Simular conexión desde Android Emulator (10.0.2.2)
function testAndroidConnection() {
  const options = {
    hostname: '10.0.2.2',
    port: 3000,
    path: '/api/health',
    method: 'GET',
    headers: {
      'Content-Type': 'application/json'
    }
  };

  console.log('🔍 Probando conexión desde Android Emulator (10.0.2.2:3000)...');
  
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
          console.log('✅ Conexión desde Android Emulator exitosa');
        } else {
          console.log('❌ Backend respondió con error');
        }
      } else {
        console.log('❌ Error en el backend');
      }
    });
  });

  req.on('error', (error) => {
    console.log('❌ Error conectando desde Android Emulator:', error.message);
    console.log('💡 Asegúrate de que el backend esté ejecutándose en 0.0.0.0:3000');
  });

  req.end();
}

// Ejecutar prueba
testAndroidConnection();
