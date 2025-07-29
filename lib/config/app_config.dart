// A simple configuration class to identify the app flavor
class AppConfig {
  static String appFlavor = 'general'; // Default value
  
  static bool get isDriverApp => appFlavor == 'driver';
  static bool get isRiderApp => appFlavor == 'rider';
  
  static void setDriverApp() {
    appFlavor = 'driver';
  }
  
  static void setRiderApp() {
    appFlavor = 'rider';
  }
}
