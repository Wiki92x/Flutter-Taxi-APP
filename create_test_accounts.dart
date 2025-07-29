import 'dart:io';

void main() {
  print('=== AHMED TAXI TEST ACCOUNTS SETUP ===\n');
  
  print('MANUAL ACCOUNT CREATION INSTRUCTIONS:');
  print('1. Open Firebase Console Authentication: https://console.firebase.google.com/project/ahmad-taxi-app/authentication/users');
  print('2. Click "Add User" button');
  print('3. Create these two accounts:\n');
  
  print('RIDER ACCOUNT:');
  print('Email: rider.test@ahmed-taxi.com');
  print('Password: TestPass123!');
  print('UID: (auto-generated)\n');
  
  print('DRIVER ACCOUNT:');
  print('Email: driver.test@ahmed-taxi.com');
  print('Password: TestPass123!');
  print('UID: (auto-generated)\n');
  
  print('4. After creating both users, go to Firestore Database:');
  print('   https://console.firebase.google.com/project/ahmad-taxi-app/firestore/data');
  print('5. Create user documents in the "users" collection:\n');
  
  print('RIDER DOCUMENT (users/[rider_uid]):');
  print('''
{
  "email": "rider.test@ahmed-taxi.com",
  "name": "Test Rider",
  "phone": "+1234567890",
  "role": "rider",
  "createdAt": {timestamp_now},
  "isActive": true,
  "profileComplete": true
}
''');
  
  print('DRIVER DOCUMENT (users/[driver_uid]):');
  print('''
{
  "email": "driver.test@ahmed-taxi.com",
  "name": "Test Driver",
  "phone": "+0987654321",
  "role": "driver",
  "createdAt": {timestamp_now},
  "isActive": true,
  "profileComplete": true,
  "vehicleInfo": {
    "make": "Toyota",
    "model": "Camry",
    "year": 2020,
    "color": "White",
    "plateNumber": "TEST123",
    "type": "economy"
  },
  "location": {
    "latitude": 0.0,
    "longitude": 0.0
  },
  "isOnline": false,
  "isAvailable": true
}
''');

  print('\n6. Test login in both apps:');
  print('   - Rider app: rider.test@ahmed-taxi.com / TestPass123!');
  print('   - Driver app: driver.test@ahmed-taxi.com / TestPass123!');
  
  print('\n=== READY FOR TESTING ===');
}
