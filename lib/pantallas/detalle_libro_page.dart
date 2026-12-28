import 'package:biblioteca_mvp/modelos/libro.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../estado/biblioteca_estado.dart';
import 'formulario_prestamo_page.dart';

/// R2: detalle que lee el libro en vivo desde el estado.
class DetalleLibroPage extends StatelessWidget {
  const DetalleLibroPage({super.key, required this.libroId});
  final String libroId;

  @override
  Widget build(BuildContext context) {
    final estado = context.watch<BibliotecaEstado>();
    final libro = estado.libroPorId(libroId);
    if (libro == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Libro')),
        body: const Center(child: Text('Libro no encontrado.')),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(libro.titulo)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(libro.autor, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.category),
            title: const Text('Categoría'),
            subtitle: Text(libro.categoria.etiqueta),
          ),
          ListTile(
            leading: const Icon(Icons.event),
            title: const Text('Año'),
            subtitle: Text('${libro.anio}'),
          ),
          ListTile(
            leading: const Icon(Icons.tag),
            title: const Text('ISBN'),
            subtitle: Text(libro.isbn),
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('Disponibilidad'),
            subtitle: Text(libro.disponible ? 'Disponible' : 'Prestado'),
          ),
          ListTile(
            leading: const Icon(Icons.notes),
            title: const Text('Sinopsis'),
            subtitle: Text(libro.sinopsis ?? 'Sin sinopsis'),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: libro.disponible
                ? () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => FormularioPrestamoPage(libroId: libro.id),
                    ),
                  )
                : null,
            icon: const Icon(Icons.book),
            label: Text(
              libro.disponible ? 'Solicitar préstamo' : 'No disponible',
            ),
          ),
        ],
      ),
    );
  }
}
