import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/config.dart';
import 'core/lang.dart';
import 'data/accounts.dart';
import 'data/models.dart';
import 'driver/driver_home.dart';
import 'rider/rider_home.dart';
import 'ui/auth_screen.dart';
import 'ui/theme.dart';

Future<void> runTaxi(Role role) async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadLocale();
  await startFirebase(role);
  runApp(TaxiApp(Accounts(role)));
}

class TaxiApp extends StatelessWidget {
  const TaxiApp(this.accounts, {super.key});
  final Accounts accounts;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: appLocale,
        builder: (context, locale, _) => MaterialApp(
          title: tr(accounts.role == Role.driver ? 'driverTitle' : 'riderTitle'),
          debugShowCheckedModeBanner: false,
          theme: taxiTheme(),
          locale: locale,
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: _Gate(accounts, locale: locale),
        ),
      );
}

class _Gate extends StatefulWidget {
  const _Gate(this.accounts, {required this.locale});
  final Accounts accounts;

  /// Only here so a language change rebuilds the screens.
  final Locale locale;

  @override
  State<_Gate> createState() => _GateState();
}

class _GateState extends State<_Gate> {
  Profile? _me;
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _me = await widget.accounts.current();
      _error = null;
    } catch (e) {
      _error = e;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _signOut() async {
    await widget.accounts.signOut();
    if (mounted) {
      setState(() {
        _me = null;
        _error = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) return RetryScreen(_error!, _load, _signOut);
    final me = _me;
    if (me == null) {
      return AuthScreen(
          accounts: widget.accounts, onDone: (p) => setState(() => _me = p));
    }
    return me.role == Role.driver
        ? DriverHome(key: ValueKey(me.uid), me: me, onSignOut: _signOut)
        : RiderHome(key: ValueKey(me.uid), me: me, onSignOut: _signOut);
  }
}
