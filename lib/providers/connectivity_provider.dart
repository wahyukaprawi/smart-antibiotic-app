import 'dart:async';

import 'package:flutter/foundation.dart';

class ConnectivityProvider extends ChangeNotifier {
  final Stream<bool> Function() watchConnection;

  ConnectivityProvider({required this.watchConnection});

  StreamSubscription<bool>? _subscription;

  bool _isOffline = false;
  bool _isDismissed = false;

  bool get isOffline => _isOffline;

  bool get isDismissed => _isDismissed;

  bool get showNoConnection => _isOffline && !_isDismissed;

  void start() {
    _subscription ??= watchConnection().distinct().listen(_onChanged);
  }

  Future<void> waitUntilOnline() {
    if (!_isOffline) return Future.value();
    final completer = Completer<void>();
    void listener() {
      if (_isOffline || completer.isCompleted) return;
      removeListener(listener);
      completer.complete();
    }

    addListener(listener);
    return completer.future;
  }

  void dismiss() {
    if (!_isOffline || _isDismissed) return;
    _isDismissed = true;
    notifyListeners();
  }

  void _onChanged(bool isOnline) {
    _isOffline = !isOnline;
    _isDismissed = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
