import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../modelos/libro.dart';

class FalloRepositorio implements Exception {
  const FalloRepositorio(this.mensaje);
  final String mensaje;
  @override
  String toString() => mensaje;
}

/// R4: contrato del repositorio. El estado depende de esta interfaz.
abstract interface class RepositorioBiblioteca {
  Future<List<Libro>> obtenerLibros({bool simularFallo = false});
  Future<Prestamo> crearPrestamo(Prestamo borrador);
}

class RepositorioBibliotecaJson implements RepositorioBiblioteca {
  RepositorioBibliotecaJson({this.rutaJson = 'assets/data/libros.json'});

  final String rutaJson;
  final List<Libro> _memoria = <Libro>[];
  final List<Prestamo> _prestamos = <Prestamo>[];
  bool _cargado = false;

  Future<void> _asegurarCarga({bool simularFallo = false}) async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (simularFallo) {
      throw const FalloRepositorio('No se pudo leer el archivo de libros.');
    }
    if (_cargado) return;
    final texto = await rootBundle.loadString(rutaJson);
    final datos = jsonDecode(texto) as Map<String, dynamic>;
    final registros = datos['libros'];
    if (registros is! List) {
      throw const FalloRepositorio('El JSON no contiene la lista "libros".');
    }
    for (final registro in registros) {
      _memoria.add(Libro.fromJson(Map<String, dynamic>.from(registro as Map)));
    }
    _cargado = true;
  }

  @override
  Future<List<Libro>> obtenerLibros({bool simularFallo = false}) async {
    await _asegurarCarga(simularFallo: simularFallo);
    return List<Libro>.unmodifiable(_memoria);
  }

  @override
  Future<Prestamo> crearPrestamo(Prestamo borrador) async {
    await _asegurarCarga();
    final indice = _memoria.indexWhere((l) => l.id == borrador.libroId);
    if (indice == -1) {
      throw const FalloRepositorio('El libro no existe.');
    }
    if (!_memoria[indice].disponible) {
      throw const FalloRepositorio('El libro ya está prestado.');
    }
    final nuevo = borrador.copyWith(
      id: 'P-${(_prestamos.length + 1).toString().padLeft(3, '0')}',
    );
    _memoria[indice] = _memoria[indice].copyWith(disponible: false);
    _prestamos.add(nuevo);
    return nuevo;
  }
}
