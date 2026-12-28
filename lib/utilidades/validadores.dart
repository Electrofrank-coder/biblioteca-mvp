class Validadores {
  const Validadores._();

  static final RegExp _correo = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  static String? titulo(String? valor) {
    if (valor == null || valor.trim().length < 3) {
      return 'Escribe tu nombre completo';
    }
    return null;
  }

  static String? correo(String? valor) {
    if (valor == null || !_correo.hasMatch(valor.trim())) {
      return 'Escribe un correo válido (ej.: ana@utm.edu.ec)';
    }
    return null;
  }

  static String? fechaFutura(DateTime? fecha, {required DateTime ahora}) {
    if (fecha == null) return 'Selecciona una fecha';
    if (!fecha.isAfter(ahora)) return 'La fecha debe ser posterior a hoy';
    return null;
  }

  static String? seleccion(Object? valor) {
    if (valor == null) return 'Selecciona una opción';
    return null;
  }

  static String formatoFecha(DateTime fecha) =>
      '${fecha.day.toString().padLeft(2, '0')}/'
      '${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';
}
