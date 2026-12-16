import 'package:flutter/widgets.dart';

import 'app_state.dart';

/// Hands [AppState] to the screens and rebuilds them whenever it changes,
/// without pulling in a state-management package for a five-screen app.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope?.notifier != null, 'No AppScope found above this widget');
    return scope!.notifier!;
  }
}
