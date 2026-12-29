/// Standard lifecycle event names emitted across LunaTavern.
abstract final class LunaEvents {
  static const String messageSending = 'message:sending';
  static const String messageSent = 'message:sent';
  static const String messageReceived = 'message:received';
  static const String chatChanged = 'chat:changed';
  static const String chatBranched = 'chat:branched';
  static const String characterLoaded = 'character:loaded';
  static const String swipeChanged = 'swipe:changed';
  static const String themeChanged = 'theme:changed';
  static const String modeChanged = 'mode:changed';
}

typedef EventListener = void Function(Map<String, dynamic> payload);

/// Lightweight publish-subscribe EventBus with error isolation so one faulty plugin
/// can never crash the rest of the application.
class EventBus {
  final Map<String, List<EventListener>> _listeners = {};

  /// Registers a listener for [event] and returns an unsubscribe callback.
  void Function() on(String event, EventListener listener) {
    _listeners.putIfAbsent(event, () => <EventListener>[]).add(listener);
    return () {
      _listeners[event]?.remove(listener);
    };
  }

  /// Emits [event] with an optional [payload] to all listeners safely.
  void emit(String event, [Map<String, dynamic> payload = const {}]) {
    final list = _listeners[event];
    if (list == null || list.isEmpty) return;
    for (final fn in List<EventListener>.from(list)) {
      try {
        fn(payload);
      } catch (_) {
        // Isolate plugin event handler failures.
      }
    }
  }

  void clear() => _listeners.clear();
}
