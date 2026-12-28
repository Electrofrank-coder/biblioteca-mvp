import 'package:flutter/foundation.dart';

import '../datos/repositorio_biblioteca.dart';
import '../modelos/libro.dart';

/// R1: cuatro estados de la lista con clase sellada.
sealed class EstadoLista {
  const EstadoLista();
}

class Cargando extends EstadoLista {
  const Cargando();
}

class Datos extends EstadoLista {
  const Datos(this.libros);
  final List<Libro> libros;
}

class Vacio extends EstadoLista {
  const Vacio();
}

class ErrorLista extends EstadoLista {
  const ErrorLista(this.mensaje);
  final String mensaje;
}

/// R5: ChangeNotifier + provider (G4).
class BibliotecaEstado extends ChangeNotifier {
  BibliotecaEstado(this._repositorio);

  final RepositorioBiblioteca _repositorio;

  EstadoLista _estado = const Cargando();
  EstadoLista get estado => _estado;

  List<Libro> _todos = <Libro>[];
  String _consulta = '';
  CategoriaLibro? _filtroCategoria;

  String get consulta => _consulta;
  CategoriaLibro? get filtroCategoria => _filtroCategoria;

  Libro? libroPorId(String id) {
    for (final l in _todos) {
      if (l.id == id) return l;
    }
    return null;
  }

  Future<void> cargar({bool simularFallo = false}) async {
    _estado = const Cargando();
    notifyListeners();
    try {
      _todos = await _repositorio.obtenerLibros(simularFallo: simularFallo);
      _actualizarVista();
    } on FalloRepositorio catch (e) {
      _estado = ErrorLista(e.mensaje);
      notifyListeners();
    } catch (_) {
      _estado = const ErrorLista('Ocurrió un error inesperado al cargar.');
      notifyListeners();
    }
  }

  void buscar(String texto) {
    _consulta = texto;
    _actualizarVista();
  }

  void filtrarPorCategoria(CategoriaLibro? categoria) {
    _filtroCategoria = categoria;
    _actualizarVista();
  }

  Future<void> crearPrestamo({
    required String libroId,
    required String solicitante,
    required String correo,
    required DateTime fechaDevolucion,
    required TipoPrestamo tipo,
  }) async {
    await _repositorio.crearPrestamo(
      Prestamo(
        id: '',
        libroId: libroId,
        solicitante: solicitante,
        correo: correo,
        fechaDevolucion: fechaDevolucion,
        tipo: tipo,
      ),
    );
    await cargar();
  }

  void _actualizarVista() {
    final consulta = _consulta.trim().toLowerCase();
    final visibles = _todos.where((l) {
      final coincideTexto =
          consulta.isEmpty ||
          l.titulo.toLowerCase().contains(consulta) ||
          l.autor.toLowerCase().contains(consulta);
      final coincideCategoria =
          _filtroCategoria == null || l.categoria == _filtroCategoria;
      return coincideTexto && coincideCategoria;
    }).toList();
    _estado = visibles.isEmpty ? const Vacio() : Datos(visibles);
    notifyListeners();
  }
}
