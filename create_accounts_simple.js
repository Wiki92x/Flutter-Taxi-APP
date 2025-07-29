const admin = require('firebase-admin');

const serviceAccount = require('./firebase-service-account.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const auth = admin.auth();
const firestore = admin.firestore();

async function createTestAccounts() {
  console.log('🚀 Creating test accounts...\n');
  
  try {
    // Check if accounts already exist
    console.log('🔍 Checking existing accounts...');
    
    let riderExists = false;
    let driverExists = false;
    let riderUid, driverUid;
    
    try {
      const riderUser = await auth.getUserByEmail('rider.test@ahmed-taxi.com');
      riderExists = true;
      riderUid = riderUser.uid;
      console.log('✅ Rider account already exists:', riderUid);
    } catch (e) {
      console.log('ℹ️  Rider account does not exist, will create');
    }
    
    try {
      const driverUser = await auth.getUserByEmail('driver.test@ahmed-taxi.com');
      driverExists = true;
      driverUid = driverUser.uid;
      console.log('✅ Driver account already exists:', driverUid);
    } catch (e) {
      console.log('ℹ️  Driver account does not exist, will create');
    }
    
    // Create rider if doesn't exist
    if (!riderExists) {
      console.log('📱 Creating rider account...');
      const riderUser = await auth.createUser({
        email: 'rider.test@ahmed-taxi.com',
        password: 'TestPass123!',
        displayName: 'Ahmed Test Rider'
      });
      riderUid = riderUser.uid;
      console.log('✅ Rider account created:', riderUid);
    }
    
    // Create driver if doesn't exist
    if (!driverExists) {
      console.log('🚗 Creating driver account...');
      const driverUser = await auth.createUser({
        email: 'driver.test@ahmed-taxi.com',
        password: 'TestPass123!',
        displayName: 'Ahmed Test Driver'
      });
      driverUid = driverUser.uid;
      console.log('✅ Driver account created:', driverUid);
    }
    
    // Create/update Firestore documents
    console.log('\n📄 Creating Firestore documents...');
    
    // Rider document
    await firestore.collection('users').doc(riderUid).set({
      email: 'rider.test@ahmed-taxi.com',
      name: 'Ahmed Test Rider',
      phone: '+1234567890',
      role: 'rider',
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      isActive: true,
      profileComplete: true
    }, { merge: true });
    console.log('✅ Rider Firestore document created/updated');
    
    // Driver document
    await firestore.collection('users').doc(driverUid).set({
      email: 'driver.test@ahmed-taxi.com',
      name: 'Ahmed Test Driver',
      phone: '+0987654321',
      role: 'driver',
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      isActive: true,
      profileComplete: true,
      isOnline: false,
      isAvailable: true,
      vehicleInfo: {
        make: 'Toyota',
        model: 'Camry',
        year: 2020,
        color: 'White',
        plateNumber: 'TEST123',
        type: 'economy'
      },
      location: {
        latitude: 0.0,
        longitude: 0.0
      }
    }, { merge: true });
    console.log('✅ Driver Firestore document created/updated');
    
    console.log('\n🎉 SUCCESS! Test accounts are ready!');
    console.log('\n📋 Login Details:');
    console.log('👤 Rider: rider.test@ahmed-taxi.com / TestPass123!');
    console.log('🚗 Driver: driver.test@ahmed-taxi.com / TestPass123!');
    console.log('\n✨ You can now test both apps!');
    
  } catch (error) {
    console.error('❌ Error:', error);
  }
  
  process.exit(0);
}

createTestAccounts();
