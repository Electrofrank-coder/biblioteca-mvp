import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:biblioteca_mvp/datos/repositorio_biblioteca.dart';
import 'package:biblioteca_mvp/estado/biblioteca_estado.dart';
import 'package:biblioteca_mvp/modelos/libro.dart';
import 'package:biblioteca_mvp/pantallas/lista_libros_page.dart';

class RepositorioFalso implements RepositorioBiblioteca {
  RepositorioFalso(this._datos);
  final List<Libro> _datos;

  @override
  Future<List<Libro>> obtenerLibros({bool simularFallo = false}) async {
    if (simularFallo) throw const FalloRepositorio('Fallo simulado');
    return _datos;
  }

  @override
  Future<Prestamo> crearPrestamo(Prestamo borrador) async =>
      borrador.copyWith(id: 'P-100');
}

Libro _libro(String id, String titulo) => Libro(
  id: id,
  titulo: titulo,
  autor: 'Autor',
  anio: 2020,
  isbn: '123',
  categoria: CategoriaLibro.tecnologia,
  disponible: true,
);

Widget _app(RepositorioBiblioteca repo) {
  return ChangeNotifierProvider<BibliotecaEstado>(
    create: (_) => BibliotecaEstado(repo)..cargar(),
    child: const MaterialApp(home: ListaLibrosPage()),
  );
}

void main() {
  testWidgets('muestra cargando y luego los datos', (tester) async {
    await tester.pumpWidget(
      _app(
        RepositorioFalso([
          _libro('L-001', 'Clean Code'),
          _libro('L-002', 'Cosmos'),
        ]),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Clean Code'), findsOneWidget);
    expect(find.text('Cosmos'), findsOneWidget);
  });

  testWidgets('búsqueda sin coincidencias muestra vacío', (tester) async {
    await tester.pumpWidget(
      _app(RepositorioFalso([_libro('L-001', 'Clean Code')])),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pumpAndSettle();
    expect(
      find.text('Sin libros que coincidan con la búsqueda.'),
      findsOneWidget,
    );
  });

  testWidgets('fallo simulado muestra error con reintento', (tester) async {
    await tester.pumpWidget(
      _app(RepositorioFalso([_libro('L-001', 'Clean Code')])),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Simular error de carga'));
    await tester.pumpAndSettle();
    expect(find.text('Fallo simulado'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });
}
