import 'package:flutter/material.dart';

import '../core/config.dart';
import '../core/errors.dart';
import '../core/iraq.dart';
import '../core/lang.dart';
import '../data/accounts.dart';
import '../data/models.dart';
import 'widgets.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.accounts, required this.onDone});
  final Accounts accounts;
  final void Function(Profile) onDone;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _car = TextEditingController();
  final _plate = TextEditingController();
  String _vehicle = 'economy';
  bool _signup = false;
  bool _hidden = true;

  bool get _driver => widget.accounts.role == Role.driver;

  @override
  void dispose() {
    for (final c in [_name, _phone, _password, _car, _plate]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final phone = normalizePhone(_phone.text)!;
    final profile = _signup
        ? await widget.accounts.signUp(
            name: _name.text.trim(),
            phone: phone,
            password: _password.text,
            car: _driver ? _car.text.trim() : null,
            plate: _driver ? _plate.text.trim() : null,
            vehicle: _driver ? _vehicle : null)
        : await widget.accounts.signIn(phone, _password.text);
    if (mounted) widget.onDone(profile);
  }

  Widget _field(String key, TextEditingController c, String error,
          {TextInputType? type,
          bool Function(String)? ok,
          bool secret = false,
          TextDirection? dir}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextFormField(
          key: Key(key),
          controller: c,
          keyboardType: type,
          obscureText: secret && _hidden,
          textDirection: dir,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: tr(key),
            suffixIcon: secret
                ? IconButton(
                    onPressed: () => setState(() => _hidden = !_hidden),
                    icon: Icon(
                        _hidden ? Icons.visibility : Icons.visibility_off))
                : null,
          ),
          validator: (v) => (ok?.call(v ?? '') ?? (v ?? '').trim().isNotEmpty)
              ? null
              : tr(error),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Form(
            key: _form,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                      onPressed: switchLanguage, child: Text(tr('language'))),
                ),
                const SizedBox(height: 16),
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: RotatedBox(
                    quarterTurns: 1,
                    child: SizedBox.square(
                        dimension: 110, child: FittedBox(child: TaxiCar())),
                  ),
                ),
                Text(tr(_driver ? 'driverTitle' : 'riderTitle'),
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 28),
                if (_signup) _field('name', _name, 'needName'),
                _field('phone', _phone, 'needPhone',
                    type: TextInputType.phone,
                    dir: TextDirection.ltr,
                    ok: (v) => normalizePhone(v) != null),
                _field('password', _password, 'needPassword',
                    secret: true, ok: (v) => v.length >= 6),
                if (_signup && _driver) ...[
                  _field('car', _car, 'needCar'),
                  _field('plate', _plate, 'needPlate'),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: DropdownButtonFormField<String>(
                      value: _vehicle,
                      decoration: InputDecoration(labelText: tr('carType')),
                      items: [
                        for (final v in Vehicle.all)
                          DropdownMenuItem(value: v.id, child: Text(tr(v.id)))
                      ],
                      onChanged: (v) => _vehicle = v!,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                ActionButton(tr(_signup ? 'signup' : 'login'), _submit,
                    key: const Key('submit')),
                const SizedBox(height: 6),
                TextButton(
                  key: const Key('switch'),
                  onPressed: () => setState(() => _signup = !_signup),
                  child: Text(tr(_signup ? 'toLogin' : 'toSignup')),
                ),
              ],
              ),
            ),
          ),
        ),
      );
}

/// Shown when the saved login can't be opened, for example without internet.
class RetryScreen extends StatelessWidget {
  const RetryScreen(this.error, this.onRetry, this.onSignOut, {super.key});
  final Object error;
  final Future<void> Function() onRetry;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(errorText(error), textAlign: TextAlign.center),
              const SizedBox(height: 20),
              ActionButton(tr('retry'), onRetry),
              const SizedBox(height: 8),
              ActionButton(tr('signOut'), onSignOut, outlined: true),
            ]),
          ),
        ),
      );
}
