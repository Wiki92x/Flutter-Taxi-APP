const admin = require('firebase-admin');

console.log('🔧 Loading service account...');

try {
  const serviceAccount = require('./firebase-service-account.json');
  console.log('✅ Service account loaded');
  
  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount)
  });
  console.log('✅ Firebase Admin initialized');
  
  // Test auth connection
  admin.auth().listUsers(1)
    .then(listUsersResult => {
      console.log('✅ Successfully connected to Firebase Auth');
      console.log('📊 Total users in project:', listUsersResult.users.length);
      process.exit(0);
    })
    .catch(error => {
      console.error('❌ Error connecting to Firebase Auth:', error);
      process.exit(1);
    });
    
} catch (error) {
  console.error('❌ Error initializing Firebase:', error);
  process.exit(1);
}
