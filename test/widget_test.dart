import 'package:flutter_test/flutter_test.dart';
import 'package:lukeo_unfv/core/utils/validators.dart';

void main() {
  group('Validators.studentCode', () {
    test('retorna error si el código está vacío', () {
      final result = Validators.studentCode('');

      expect(result, 'Ingresa tu código de alumno');
    });

    test('retorna error si el código es muy corto', () {
      final result = Validators.studentCode('123');

      expect(result, 'El código parece muy corto');
    });

    test('retorna null si el código es válido', () {
      final result = Validators.studentCode('2020123456');

      expect(result, isNull);
    });
  });

  group('Validators.dni', () {
    test('retorna error si el DNI está vacío', () {
      final result = Validators.dni('');

      expect(result, 'Ingresa tu DNI');
    });

    test('retorna error si el DNI no tiene 8 dígitos', () {
      final result = Validators.dni('1234567');

      expect(result, 'El DNI debe tener 8 dígitos');
    });

    test('retorna null si el DNI es válido', () {
      final result = Validators.dni('12345678');

      expect(result, isNull);
    });
  });

  group('Validators.alias', () {
    test('retorna error si el alias está vacío', () {
      final result = Validators.alias('');

      expect(result, 'Ingresa un alias');
    });

    test('retorna error si el alias es muy corto', () {
      final result = Validators.alias('AB');

      expect(result, 'El alias debe tener mínimo 3 caracteres');
    });

    test('retorna null si el alias es válido', () {
      final result = Validators.alias('Alex_UNFV');

      expect(result, isNull);
    });
  });
}