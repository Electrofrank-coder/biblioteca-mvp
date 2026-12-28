import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'datos/repositorio_biblioteca.dart';
import 'estado/biblioteca_estado.dart';
import 'pantallas/lista_libros_page.dart';

void main() {
  runApp(const AppBiblioteca());
}

class AppBiblioteca extends StatelessWidget {
  const AppBiblioteca({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<BibliotecaEstado>(
      create: (_) => BibliotecaEstado(RepositorioBibliotecaJson())..cargar(),
      child: MaterialApp(
        title: 'Biblioteca UTM',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        ),
        home: const ListaLibrosPage(),
      ),
    );
  }
}
