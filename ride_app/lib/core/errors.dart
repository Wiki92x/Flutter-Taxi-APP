import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../data/rides.dart';
import 'geo.dart';
import 'lang.dart';

String errorText(Object e) {
  if (e is RideTaken) return tr('errTaken');
  if (e is TimeoutException) return tr('errInternet');
  if (e is LocationFailure) {
    return tr(switch (e.problem) {
      LocationProblem.off => 'errGpsOff',
      LocationProblem.denied => 'errGpsDenied',
      LocationProblem.notFound => 'errGpsLost',
    });
  }
  if (e is FirebaseException) {
    return switch (e.code) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' ||
      'invalid-login-credentials' =>
        tr('errLogin'),
      'email-already-in-use' => tr('errExists'),
      'weak-password' => tr('needPassword'),
      'network-request-failed' || 'unavailable' => tr('errInternet'),
      'permission-denied' => tr('errRules'),
      'operation-not-allowed' => tr('errLoginOff'),
      _ => tr('errOther', {'code': e.code}),
    };
  }
  return tr('errOther', {'code': e.runtimeType});
}

void showError(BuildContext context, Object e) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(errorText(e))));
}
