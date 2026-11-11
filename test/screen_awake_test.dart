import 'package:flutter_test/flutter_test.dart';

import 'package:hymnal_app/services/screen_awake.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Cuenta referencias: cerrar un himno no apaga el de abajo', () {
    expect(ScreenAwake.holders, 0);
    ScreenAwake.acquire(); // Himno A
    ScreenAwake.acquire(); // Himno B, abierto encima
    ScreenAwake.release(); // Se cierra B
    expect(ScreenAwake.holders, 1); // A sigue con la pantalla encendida
    ScreenAwake.release();
    ScreenAwake.release(); // De más: no baja de cero
    expect(ScreenAwake.holders, 0);
  });
}
