// Fuori dal browser (app Android, test) non c'è niente da installare.

String mode() => 'none';

Future<bool> prompt() async => false;

void onChange(void Function() listener) {}
