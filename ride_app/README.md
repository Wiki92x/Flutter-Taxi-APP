# Ahmad Taxi

Rider and driver apps for Iraq, from one codebase.

- `lib/main_rider.dart` and `lib/main_driver.dart` start the two apps
- `lib/core/iraq.dart` holds the fares, phone rules, map start and search radius
- `firestore.rules` must be published in the Firebase project `ahmad-taxi-fd028`,
  with Email/Password sign-in switched on
- `integration_test/` rides through both apps against a local Firebase

Before a public launch: a private signing key, a paid map/route provider
(OpenStreetMap, OSRM and Photon are free public servers for light use), push
notifications for drivers, driver approval, and phone verification by SMS.
