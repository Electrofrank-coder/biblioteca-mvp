import 'package:flutter_test/flutter_test.dart';
import 'package:biblioteca_mvp/modelos/libro.dart';
import 'package:biblioteca_mvp/utilidades/validadores.dart';

void main() {
  final jsonValido = <String, dynamic>{
    'id': 'L-001',
    'titulo': 'Clean Code',
    'autor': 'Robert C. Martin',
    'anio': 2008,
    'isbn': '978-0132350884',
    'categoria': 'tecnologia',
    'disponible': true,
    'sinopsis': 'Buenas prácticas.',
  };

  group('Libro.fromJson', () {
    test('parsea un JSON válido', () {
      final l = Libro.fromJson(jsonValido);
      expect(l.id, 'L-001');
      expect(l.categoria, CategoriaLibro.tecnologia);
      expect(l.disponible, true);
    });

    test('lanza FormatException con anio no entero', () {
      final j = Map<String, dynamic>.from(jsonValido)..['anio'] = 'dos mil';
      expect(() => Libro.fromJson(j), throwsFormatException);
    });

    test('lanza FormatException con categoria desconocida', () {
      final j = Map<String, dynamic>.from(jsonValido)..['categoria'] = 'arte';
      expect(() => Libro.fromJson(j), throwsFormatException);
    });

    test('toJson y fromJson conservan los datos', () {
      final original = Libro.fromJson(jsonValido);
      final copia = Libro.fromJson(original.toJson());
      expect(copia.toJson(), original.toJson());
    });
  });

  group('Validadores', () {
    test('rechaza correo inválido y acepta uno válido', () {
      expect(Validadores.correo('no-es-correo'), isNotNull);
      expect(Validadores.correo('ana@utm.edu.ec'), isNull);
    });

    test('exige fecha futura', () {
      final ahora = DateTime(2026, 12, 28, 9);
      expect(
        Validadores.fechaFutura(DateTime(2026, 12, 27), ahora: ahora),
        isNotNull,
      );
      expect(
        Validadores.fechaFutura(DateTime(2026, 12, 30), ahora: ahora),
        isNull,
      );
    });
  });
}
