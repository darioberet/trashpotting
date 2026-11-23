// Ponte verso `window.trashpottingInstall`, definito in `web/index.html`.
import 'dart:js_interop';

@JS('trashpottingInstall')
external _InstallBridge? get _bridge;

extension type _InstallBridge(JSObject _) implements JSObject {
  external String mode();
  external JSPromise<JSBoolean> prompt();
  external void onChange(JSFunction listener);
}

String mode() => _bridge?.mode() ?? 'none';

Future<bool> prompt() async {
  final bridge = _bridge;
  if (bridge == null) return false;
  return (await bridge.prompt().toDart).toDart;
}

void onChange(void Function() listener) => _bridge?.onChange(listener.toJS);
