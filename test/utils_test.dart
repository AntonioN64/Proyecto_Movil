import 'package:flutter_test/flutter_test.dart';
import 'package:tareapp/utils.dart';

void main() {
  test('valida el formato del correo', () {
    expect(correoValido('juan@alumnos.uaslp.mx'), true);
    expect(correoValido('juan@'), false);
    expect(correoValido('sin arroba'), false);
  });

  test('la contraseña cifrada no es igual al texto original', () {
    final cifrada = cifrarPassword('12345678');
    expect(cifrada == '12345678', false);
    expect(cifrada, cifrarPassword('12345678'));
  });

  test('textos de prioridad', () {
    expect(textoPrioridad(1), 'Alta');
    expect(textoPrioridad(2), 'Media');
    expect(textoPrioridad(3), 'Baja');
  });
}
