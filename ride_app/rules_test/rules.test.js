import { test, before, beforeEach, after } from 'node:test';
import { readFileSync } from 'node:fs';
import { initializeTestEnvironment, assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { doc, getDoc, getDocs, setDoc, updateDoc, collection, query, where, writeBatch, serverTimestamp } from 'firebase/firestore';

let env;
const as = (id) => env.authenticatedContext(id).firestore();

const newRide = (over = {}) => ({
  riderId: 'rider', riderName: 'Ali', pickup: { lat: 1, lng: 1, address: 'a' },
  dropoff: { lat: 2, lng: 2, address: 'b' }, vehicle: 'economy', fare: 5500,
  km: 3.2, minutes: 9, status: 'requested', driverId: null, createdAt: serverTimestamp(), ...over,
});
const acceptBy = (id) => ({
  status: 'accepted', driverId: id, driverName: 'D', driverPhone: '+9647', car: 'c', plate: 'p',
  driverLat: 1, driverLng: 1, acceptedAt: serverTimestamp(),
});
const request = (id = 'rider', over = {}) => {
  const db = as(id), b = writeBatch(db);
  b.set(doc(db, 'rides/r1'), newRide(over));
  b.set(doc(db, 'rides/r1/contact/rider'), { phone: '+9647701234567' });
  return b.commit();
};

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'ahmad-taxi-fd028',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8'), host: '127.0.0.1', port: 8080 },
  });
});
after(() => env.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (c) => {
    const db = c.firestore();
    for (const [id, role] of [['rider', 'rider'], ['other', 'rider'], ['d1', 'driver'], ['d2', 'driver']])
      await setDoc(doc(db, 'users', id), { role, name: id, phone: '+9647' });
  });
});

test('a full ride works from request to rating', async () => {
  await assertSucceeds(request());
  const d1 = as('d1'), rider = as('rider');
  await assertSucceeds(getDocs(query(collection(d1, 'rides'), where('status', '==', 'requested'))));
  await assertSucceeds(updateDoc(doc(d1, 'rides/r1'), acceptBy('d1')));
  await assertSucceeds(getDoc(doc(d1, 'rides/r1/contact/rider')));
  await assertSucceeds(updateDoc(doc(d1, 'rides/r1'), { driverLat: 1.1, driverLng: 1.1 }));
  await assertSucceeds(updateDoc(doc(d1, 'rides/r1'), { status: 'arrived', arrivedAt: serverTimestamp() }));
  await assertSucceeds(updateDoc(doc(d1, 'rides/r1'), { status: 'started', startedAt: serverTimestamp() }));
  await assertSucceeds(updateDoc(doc(d1, 'rides/r1'), { status: 'completed', completedAt: serverTimestamp() }));
  await assertSucceeds(updateDoc(doc(rider, 'rides/r1'), { rating: 5 }));
  await assertFails(updateDoc(doc(rider, 'rides/r1'), { rating: 1 }));
  await assertSucceeds(getDocs(query(collection(rider, 'rides'), where('riderId', '==', 'rider'))));
  await assertSucceeds(getDocs(query(collection(d1, 'rides'), where('driverId', '==', 'd1'))));
});

test('a second driver cannot take or read an accepted ride', async () => {
  await request();
  await updateDoc(doc(as('d1'), 'rides/r1'), acceptBy('d1'));
  await assertFails(updateDoc(doc(as('d2'), 'rides/r1'), acceptBy('d2')));
  await assertFails(getDoc(doc(as('d2'), 'rides/r1')));
  await assertFails(getDoc(doc(as('d2'), 'rides/r1/contact/rider')));
});

test('phone number stays hidden until a driver accepts', async () => {
  await request();
  await assertFails(getDoc(doc(as('d1'), 'rides/r1/contact/rider')));
});

test('riders cannot see or change other people\'s rides', async () => {
  await request();
  await assertFails(getDoc(doc(as('other'), 'rides/r1')));
  await assertFails(getDocs(query(collection(as('other'), 'rides'), where('status', '==', 'requested'))));
  await assertFails(updateDoc(doc(as('other'), 'rides/r1'), { status: 'cancelled' }));
  await assertFails(updateDoc(doc(as('other'), 'rides/r1'), acceptBy('other')));
  await assertFails(request('other'));
});

test('nobody can change the fare or skip steps', async () => {
  await request();
  await assertFails(updateDoc(doc(as('rider'), 'rides/r1'), { fare: 1000 }));
  await assertFails(updateDoc(doc(as('d1'), 'rides/r1'), { ...acceptBy('d1'), fare: 90000 }));
  await updateDoc(doc(as('d1'), 'rides/r1'), acceptBy('d1'));
  await assertFails(updateDoc(doc(as('d1'), 'rides/r1'), { status: 'completed' }));
  await assertFails(updateDoc(doc(as('d1'), 'rides/r1'), { fare: 90000 }));
});

test('rider can cancel before the trip starts, not after', async () => {
  await request();
  await updateDoc(doc(as('d1'), 'rides/r1'), acceptBy('d1'));
  await updateDoc(doc(as('d1'), 'rides/r1'), { status: 'arrived' });
  await updateDoc(doc(as('d1'), 'rides/r1'), { status: 'started' });
  await assertFails(updateDoc(doc(as('rider'), 'rides/r1'), { status: 'cancelled', cancelledBy: 'rider' }));
});

test('accounts: own profile only, fixed role, drivers only online', async () => {
  await assertFails(getDoc(doc(as('rider'), 'users/d1')));
  await assertFails(updateDoc(doc(as('rider'), 'users/rider'), { role: 'driver' }));
  await assertSucceeds(setDoc(doc(as('d1'), 'drivers/d1'), { online: true, lat: 1, lng: 1 }));
  await assertFails(setDoc(doc(as('rider'), 'drivers/rider'), { online: true }));
  await assertSucceeds(getDocs(query(collection(as('rider'), 'drivers'), where('online', '==', true))));
  await assertFails(getDocs(collection(env.unauthenticatedContext().firestore(), 'drivers')));
});
