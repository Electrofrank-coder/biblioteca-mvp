import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../estado/biblioteca_estado.dart';
import '../modelos/libro.dart';
import '../utilidades/validadores.dart';

/// R3: formulario validado que crea un préstamo y marca el libro prestado.
class FormularioPrestamoPage extends StatefulWidget {
  const FormularioPrestamoPage({super.key, required this.libroId});
  final String libroId;

  @override
  State<FormularioPrestamoPage> createState() => _FormularioPrestamoPageState();
}

class _FormularioPrestamoPageState extends State<FormularioPrestamoPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<FormFieldState<DateTime>> _fechaKey =
      GlobalKey<FormFieldState<DateTime>>();
  final TextEditingController _nombre = TextEditingController();
  final TextEditingController _correo = TextEditingController();

  DateTime? _fecha;
  TipoPrestamo? _tipo;
  bool _enviando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final ahora = DateTime.now();
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha ?? ahora.add(const Duration(days: 7)),
      firstDate: ahora.add(const Duration(days: 1)),
      lastDate: ahora.add(const Duration(days: 60)),
    );
    if (!mounted || elegida == null) return;
    setState(() => _fecha = elegida);
    _fechaKey.currentState?.didChange(elegida);
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;
    final fecha = _fecha;
    final tipo = _tipo;
    if (fecha == null || tipo == null) return;

    setState(() => _enviando = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final estado = context.read<BibliotecaEstado>();

    try {
      await estado.crearPrestamo(
        libroId: widget.libroId,
        solicitante: _nombre.text.trim(),
        correo: _correo.text.trim(),
        fechaDevolucion: fecha,
        tipo: tipo,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _enviando = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo guardar. Intenta de nuevo.')),
      );
      return;
    }
    if (!mounted) return;
    navigator.pop();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Préstamo registrado. Libro marcado prestado.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fecha = _fecha;
    return Scaffold(
      appBar: AppBar(title: const Text('Solicitar préstamo')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nombre,
              decoration: const InputDecoration(
                labelText: 'Nombre del solicitante',
                border: OutlineInputBorder(),
              ),
              validator: Validadores.titulo,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _correo,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Correo institucional',
                border: OutlineInputBorder(),
              ),
              validator: Validadores.correo,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<TipoPrestamo>(
              initialValue: _tipo,
              decoration: const InputDecoration(
                labelText: 'Tipo de préstamo',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final t in TipoPrestamo.values)
                  DropdownMenuItem(value: t, child: Text(t.etiqueta)),
              ],
              onChanged: (v) => setState(() => _tipo = v),
              validator: Validadores.seleccion,
            ),
            const SizedBox(height: 12),
            FormField<DateTime>(
              key: _fechaKey,
              initialValue: _fecha,
              validator: (v) =>
                  Validadores.fechaFutura(v, ahora: DateTime.now()),
              builder: (campo) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OutlinedButton.icon(
                    onPressed: _enviando ? null : _elegirFecha,
                    icon: const Icon(Icons.event),
                    label: Text(
                      fecha == null
                          ? 'Seleccionar fecha de devolución'
                          : 'Devolución: ${Validadores.formatoFecha(fecha)}',
                    ),
                  ),
                  if (campo.hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 6, left: 12),
                      child: Text(
                        campo.errorText ?? '',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 14,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _enviando ? null : _enviar,
              icon: _enviando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
              label: Text(_enviando ? 'Enviando…' : 'Registrar préstamo'),
            ),
          ],
        ),
      ),
    );
  }
}
