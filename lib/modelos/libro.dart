/// Modelos del módulo Biblioteca y préstamos.
enum CategoriaLibro { tecnologia, ciencia, literatura, historia }

enum TipoPrestamo { sala, domicilio }

extension EtiquetaCategoria on CategoriaLibro {
  String get etiqueta => switch (this) {
    CategoriaLibro.tecnologia => 'Tecnología',
    CategoriaLibro.ciencia => 'Ciencia',
    CategoriaLibro.literatura => 'Literatura',
    CategoriaLibro.historia => 'Historia',
  };
}

extension EtiquetaTipo on TipoPrestamo {
  String get etiqueta => this == TipoPrestamo.sala ? 'En sala' : 'A domicilio';
}

class Libro {
  const Libro({
    required this.id,
    required this.titulo,
    required this.autor,
    required this.anio,
    required this.isbn,
    required this.categoria,
    required this.disponible,
    this.sinopsis,
  });

  final String id;
  final String titulo;
  final String autor;
  final int anio;
  final String isbn;
  final CategoriaLibro categoria;
  final bool disponible;
  final String? sinopsis;

  factory Libro.fromJson(Map<String, dynamic> json) {
    return Libro(
      id: _texto(json, 'id'),
      titulo: _texto(json, 'titulo'),
      autor: _texto(json, 'autor'),
      anio: _entero(json, 'anio'),
      isbn: _texto(json, 'isbn'),
      categoria: _enumDe(CategoriaLibro.values, json['categoria'], 'categoria'),
      disponible: _bool(json, 'disponible'),
      sinopsis: _textoOpcional(json, 'sinopsis'),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'titulo': titulo,
    'autor': autor,
    'anio': anio,
    'isbn': isbn,
    'categoria': categoria.name,
    'disponible': disponible,
    'sinopsis': sinopsis,
  };

  Libro copyWith({String? id, bool? disponible}) => Libro(
    id: id ?? this.id,
    titulo: titulo,
    autor: autor,
    anio: anio,
    isbn: isbn,
    categoria: categoria,
    disponible: disponible ?? this.disponible,
    sinopsis: sinopsis,
  );

  static String _texto(Map<String, dynamic> json, String campo) {
    final valor = json[campo];
    if (valor is! String || valor.isEmpty) {
      throw FormatException('El campo "$campo" debe ser un texto no vacío');
    }
    return valor;
  }

  static String? _textoOpcional(Map<String, dynamic> json, String campo) {
    final valor = json[campo];
    if (valor == null) return null;
    if (valor is! String) {
      throw FormatException('El campo "$campo" debe ser texto');
    }
    return valor;
  }

  static int _entero(Map<String, dynamic> json, String campo) {
    final valor = json[campo];
    if (valor is! int) {
      throw FormatException('El campo "$campo" debe ser un entero');
    }
    return valor;
  }

  static bool _bool(Map<String, dynamic> json, String campo) {
    final valor = json[campo];
    if (valor is! bool) {
      throw FormatException('El campo "$campo" debe ser booleano');
    }
    return valor;
  }

  static T _enumDe<T extends Enum>(
    List<T> valores,
    Object? valor,
    String campo,
  ) {
    if (valor is String) {
      for (final v in valores) {
        if (v.name == valor) return v;
      }
    }
    throw FormatException('Valor desconocido en "$campo": $valor');
  }
}

class Prestamo {
  const Prestamo({
    required this.id,
    required this.libroId,
    required this.solicitante,
    required this.correo,
    required this.fechaDevolucion,
    required this.tipo,
  });

  final String id;
  final String libroId;
  final String solicitante;
  final String correo;
  final DateTime fechaDevolucion;
  final TipoPrestamo tipo;

  Prestamo copyWith({String? id}) => Prestamo(
    id: id ?? this.id,
    libroId: libroId,
    solicitante: solicitante,
    correo: correo,
    fechaDevolucion: fechaDevolucion,
    tipo: tipo,
  );
}
