import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

final appLocale = ValueNotifier<Locale>(const Locale('en'));

Future<void> loadLocale() async {
  final saved = (await SharedPreferences.getInstance()).getString('lang');
  final phone = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  appLocale.value = Locale((saved ?? phone) == 'ar' ? 'ar' : 'en');
}

Future<void> switchLanguage() async {
  final next = appLocale.value.languageCode == 'ar' ? 'en' : 'ar';
  appLocale.value = Locale(next);
  await (await SharedPreferences.getInstance()).setString('lang', next);
}

/// Text in the current language. {x} parts are filled from [args].
String tr(String key, [Map<String, Object> args = const {}]) {
  final pair = _text[key];
  assert(pair != null, 'missing text: $key');
  if (pair == null) return key;
  var s = appLocale.value.languageCode == 'ar' ? pair.$2 : pair.$1;
  args.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
  return s;
}

bool hasText(String key) => _text.containsKey(key);

const _text = <String, (String, String)>{
  // Account
  'riderTitle': ('Ahmad Taxi', 'أحمد تاكسي'),
  'driverTitle': ('Ahmad Taxi Driver', 'أحمد تاكسي للسائق'),
  'login': ('Log in', 'تسجيل الدخول'),
  'signup': ('Create account', 'إنشاء حساب'),
  'toSignup': ('New here? Create an account', 'جديد هنا؟ أنشئ حساباً'),
  'toLogin': ('Already have an account? Log in', 'لديك حساب؟ سجّل الدخول'),
  'name': ('Full name', 'الاسم الكامل'),
  'phone': ('Phone number', 'رقم الهاتف'),
  'password': ('Password', 'كلمة المرور'),
  'car': ('Car, for example white Toyota Corolla', 'السيارة، مثلاً تويوتا كورولا بيضاء'),
  'plate': ('Plate number', 'رقم اللوحة'),
  'carType': ('Car type', 'نوع السيارة'),
  'needName': ('Enter your name', 'أدخل اسمك'),
  'needPhone': ('Enter a phone number like 0770 123 4567', 'أدخل رقماً مثل 0770 123 4567'),
  'needPassword': ('Use at least 6 characters', 'استخدم 6 أحرف على الأقل'),
  'needCar': ('Enter your car', 'أدخل سيارتك'),
  'needPlate': ('Enter the plate number', 'أدخل رقم اللوحة'),
  'signOut': ('Log out', 'تسجيل الخروج'),
  'trips': ('My trips', 'رحلاتي'),
  'language': ('العربية', 'English'),
  'retry': ('Try again', 'حاول مرة أخرى'),
  // Cars
  'economy': ('Economy', 'اقتصادي'),
  'comfort': ('Comfort', 'مريح'),
  'family': ('Family', 'عائلي'),
  'premium': ('Premium', 'فاخر'),
  'seats': ('{n} seats', '{n} مقاعد'),
  // Booking
  'whereFrom': ('Where should we pick you up?', 'من أين نأخذك؟'),
  'whereTo': ('Where are you going?', 'إلى أين تذهب؟'),
  'moveMap': ('Move the map to put the pin in place', 'حرّك الخريطة لوضع الدبوس في المكان'),
  'search': ('Search for a place in Iraq', 'ابحث عن مكان في العراق'),
  'noPlaces': ('No places found. You can also move the map.', 'لم نجد أماكن. يمكنك أيضاً تحريك الخريطة.'),
  'pinned': ('Pinned spot on the map', 'نقطة محددة على الخريطة'),
  'finding': ('Finding the address', 'جارٍ تحديد العنوان'),
  'setPickup': ('Set pickup', 'تأكيد نقطة الانطلاق'),
  'setDropoff': ('Set destination', 'تأكيد الوجهة'),
  'tooClose': ('Move the pin to your destination first', 'حرّك الدبوس إلى وجهتك أولاً'),
  'request': ('Request {car}', 'اطلب {car}'),
  'cash': ('Pay the driver in cash', 'ادفع للسائق نقداً'),
  'tripSize': ('{km} km, about {min} min', '{km} كم، حوالي {min} دقيقة'),
  'iqd': ('{n} IQD', '{n} د.ع'),
  // Rider during a ride
  'searching': ('Looking for a driver', 'جارٍ البحث عن سائق'),
  'searchingHint': ('We are asking drivers near you.', 'نسأل السائقين القريبين منك.'),
  'cancelRide': ('Cancel ride', 'إلغاء الرحلة'),
  'driverComing': ('{name} is on the way', '{name} في الطريق إليك'),
  'driverEta': ('About {min} min away', 'يصل بعد حوالي {min} دقيقة'),
  'driverHere': ('{name} has arrived', 'وصل {name}'),
  'driverHereHint': ('Check the plate before you get in.', 'تأكد من رقم اللوحة قبل الصعود.'),
  'onTrip': ('On the way to your destination', 'في الطريق إلى وجهتك'),
  'call': ('Call', 'اتصال'),
  'whatsapp': ('WhatsApp', 'واتساب'),
  'arrivedDone': ('You have arrived', 'لقد وصلت'),
  'payCash': ('Pay {fare} in cash', 'ادفع {fare} نقداً'),
  'rateDriver': ('How was {name}?', 'كيف كان {name}؟'),
  'done': ('Done', 'تم'),
  'noDriver': ('No driver accepted this time', 'لم يقبل أي سائق هذه المرة'),
  'noDriverHint': ('Try again in a few minutes.', 'حاول مرة أخرى بعد دقائق.'),
  'driverCancelled': ('The driver cancelled', 'ألغى السائق الرحلة'),
  'riderCancelled': ('The rider cancelled', 'ألغى الراكب الرحلة'),
  // Driver
  'offline': ('You are offline', 'أنت غير متصل'),
  'offlineHint': ('Go online to get ride requests.', 'اتصل لتستقبل طلبات الرحلات.'),
  'goOnline': ('Go online', 'ابدأ العمل'),
  'goOffline': ('Go offline', 'إيقاف العمل'),
  'online': ('You are online', 'أنت متصل'),
  'waiting': ('Waiting for a ride request near you.', 'بانتظار طلب رحلة قريب منك.'),
  'farAway': ('{n} waiting, but more than {km} km from you.', '{n} بالانتظار، لكن أبعد من {km} كم عنك.'),
  'newRide': ('New ride request', 'طلب رحلة جديد'),
  'toPickup': ('{km} km to pickup', '{km} كم إلى نقطة الانطلاق'),
  'accept': ('Accept', 'قبول'),
  'decline': ('Decline', 'رفض'),
  'goToPickup': ('Pick up {name}', 'اذهب إلى {name}'),
  'navigate': ('Navigate', 'الملاحة'),
  'iArrived': ('I have arrived', 'لقد وصلت'),
  'waitRider': ('Waiting for {name}', 'بانتظار {name}'),
  'startTrip': ('Start trip', 'ابدأ الرحلة'),
  'driveTo': ('Drive to the destination', 'اذهب إلى الوجهة'),
  'complete': ('Complete trip', 'إنهاء الرحلة'),
  'tripDone': ('Trip completed', 'اكتملت الرحلة'),
  'collect': ('Collect {fare} in cash', 'استلم {fare} نقداً'),
  'todayEarned': ('Today: {fare}', 'اليوم: {fare}'),
  'notifTitle': ('Ahmad Taxi Driver is online', 'أحمد تاكسي للسائق متصل'),
  'notifText': ('Sharing your location with riders', 'مشاركة موقعك مع الركاب'),
  // Trips
  'noTrips': ('No trips yet. Your rides will show here.', 'لا رحلات بعد. ستظهر رحلاتك هنا.'),
  'cancelled': ('Cancelled', 'ملغاة'),
  // Problems
  'errLogin': ('Phone number or password is wrong', 'رقم الهاتف أو كلمة المرور خطأ'),
  'errExists': ('This phone number already has an account. Log in instead.', 'هذا الرقم لديه حساب. سجّل الدخول.'),
  'errInternet': ('No internet connection. Check it and try again.', 'لا يوجد اتصال بالإنترنت. تحقق وحاول مرة أخرى.'),
  'errRules': ('The server refused this. Its database rules need updating.', 'رفض الخادم هذا الطلب. يجب تحديث قواعد قاعدة البيانات.'),
  'errLoginOff': ('Phone login is switched off on the server.', 'تسجيل الدخول متوقف على الخادم.'),
  'errTaken': ('Another driver took this ride', 'أخذ سائق آخر هذه الرحلة'),
  'errGpsOff': ('Turn on location on your phone, then try again', 'شغّل الموقع في هاتفك ثم حاول مرة أخرى'),
  'errGpsDenied': ('Allow location for this app in your phone settings', 'اسمح للتطبيق بالوصول إلى الموقع من إعدادات الهاتف'),
  'errGpsLost': ('Could not find your location. Move near a window and try again.', 'تعذر تحديد موقعك. اقترب من نافذة وحاول مرة أخرى.'),
  'errOther': ('Something went wrong ({code}). Try again.', 'حدث خطأ ({code}). حاول مرة أخرى.'),
};
