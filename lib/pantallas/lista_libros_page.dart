import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../estado/biblioteca_estado.dart';
import '../modelos/libro.dart';
import 'detalle_libro_page.dart';

class ListaLibrosPage extends StatefulWidget {
  const ListaLibrosPage({super.key});

  @override
  State<ListaLibrosPage> createState() => _ListaLibrosPageState();
}

class _ListaLibrosPageState extends State<ListaLibrosPage> {
  final TextEditingController _buscador = TextEditingController();

  @override
  void dispose() {
    _buscador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final estado = context.watch<BibliotecaEstado>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Biblioteca y préstamos'),
        actions: [
          IconButton(
            tooltip: 'Simular error de carga',
            icon: const Icon(Icons.cloud_off),
            onPressed: () => estado.cargar(simularFallo: true),
          ),
          IconButton(
            tooltip: 'Recargar',
            icon: const Icon(Icons.refresh),
            onPressed: () => estado.cargar(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _buscador,
              decoration: const InputDecoration(
                labelText: 'Buscar',
                prefixIcon: Icon(Icons.search),
                hintText: 'Buscar por título o autor',
                border: OutlineInputBorder(),
              ),
              onChanged: estado.buscar,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: DropdownButtonFormField<CategoriaLibro?>(
              initialValue: estado.filtroCategoria,
              decoration: const InputDecoration(
                labelText: 'Filtrar por categoría',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<CategoriaLibro?>(
                  value: null,
                  child: Text('Todas'),
                ),
                for (final c in CategoriaLibro.values)
                  DropdownMenuItem<CategoriaLibro?>(
                    value: c,
                    child: Text(c.etiqueta),
                  ),
              ],
              onChanged: estado.filtrarPorCategoria,
            ),
          ),
          Expanded(
            child: switch (estado.estado) {
              Cargando() => const Center(child: CircularProgressIndicator()),
              ErrorLista(mensaje: final mensaje) => _VistaError(
                mensaje: mensaje,
              ),
              Vacio() => const Center(
                child: Text('Sin libros que coincidan con la búsqueda.'),
              ),
              Datos(libros: final libros) => _Lista(libros: libros),
            },
          ),
        ],
      ),
    );
  }
}

class _VistaError extends StatelessWidget {
  const _VistaError({required this.mensaje});
  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48),
          const SizedBox(height: 8),
          Text(mensaje, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => context.read<BibliotecaEstado>().cargar(),
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }
}

class _Lista extends StatelessWidget {
  const _Lista({required this.libros});
  final List<Libro> libros;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: libros.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, indice) {
        final libro = libros[indice];
        return Card(
          child: ListTile(
            title: Text(libro.titulo),
            subtitle: Text('${libro.autor} · ${libro.anio}'),
            trailing: Chip(
              label: Text(libro.disponible ? 'Disponible' : 'Prestado'),
            ),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => DetalleLibroPage(libroId: libro.id),
              ),
            ),
          ),
        );
      },
    );
  }
}
