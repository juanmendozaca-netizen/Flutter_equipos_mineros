class EquipoFields {
  static const List<String> values = [
    id,
    codigo,
    nombre,
    tipo,
    marca,
    modelo,
    anio,
    estado,
    ubicacion,
    horometro,
    fechaIngreso,
  ];

  static const String tableName = 'equipos';
  static const String idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
  static const String textType = 'TEXT NOT NULL';
  static const String intType = 'INTEGER NOT NULL';

  static const String id = '_id';
  static const String codigo = 'codigo';
  static const String nombre = 'nombre';
  static const String tipo = 'tipo';
  static const String marca = 'marca';
  static const String modelo = 'modelo';
  static const String anio = 'anio';
  static const String estado = 'estado';
  static const String ubicacion = 'ubicacion';
  static const String horometro = 'horometro';
  static const String fechaIngreso = 'fecha_ingreso';
}

// Tipos válidos de equipo
enum TipoEquipo {
  excavadora,
  camion,
  perforadora,
  cargador,
  otro;

  String get label {
    switch (this) {
      case TipoEquipo.excavadora:
        return 'Excavadora';
      case TipoEquipo.camion:
        return 'Camión';
      case TipoEquipo.perforadora:
        return 'Perforadora';
      case TipoEquipo.cargador:
        return 'Cargador';
      case TipoEquipo.otro:
        return 'Otro';
    }
  }

  String get imagePath {
    switch (this) {
      case TipoEquipo.excavadora:
        return 'assets/images/excavadora.jpg';
      case TipoEquipo.camion:
        return 'assets/images/camion.jpg';
      case TipoEquipo.perforadora:
        return 'assets/images/perforadora.jpg';
      case TipoEquipo.cargador:
        return 'assets/images/cargador.jpg';
      case TipoEquipo.otro:
        return 'assets/images/otro.jpg';
    }
  }

  static TipoEquipo fromString(String value) {
    return TipoEquipo.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TipoEquipo.otro,
    );
  }
}

// Estados válidos del equipo
enum EstadoEquipo {
  operativo,
  enMantenimiento,
  fueraDeServicio;

  String get label {
    switch (this) {
      case EstadoEquipo.operativo:
        return 'Operativo';
      case EstadoEquipo.enMantenimiento:
        return 'En mantenimiento';
      case EstadoEquipo.fueraDeServicio:
        return 'Fuera de servicio';
    }
  }

  static EstadoEquipo fromString(String value) {
    return EstadoEquipo.values.firstWhere(
      (e) => e.name == value,
      orElse: () => EstadoEquipo.operativo,
    );
  }
}

class EquipoModel {
  int? id;
  final String codigo;
  final String nombre;
  final TipoEquipo tipo;
  final String marca;
  final String modelo;
  final int anio;
  final EstadoEquipo estado;
  final String ubicacion;
  final int horometro;
  final DateTime fechaIngreso;

  EquipoModel({
    this.id,
    required this.codigo,
    required this.nombre,
    required this.tipo,
    required this.marca,
    required this.modelo,
    required this.anio,
    required this.estado,
    required this.ubicacion,
    required this.horometro,
    required this.fechaIngreso,
  });

  Map<String, Object?> toJson() => {
        EquipoFields.id: id,
        EquipoFields.codigo: codigo,
        EquipoFields.nombre: nombre,
        EquipoFields.tipo: tipo.name,
        EquipoFields.marca: marca,
        EquipoFields.modelo: modelo,
        EquipoFields.anio: anio,
        EquipoFields.estado: estado.name,
        EquipoFields.ubicacion: ubicacion,
        EquipoFields.horometro: horometro,
        EquipoFields.fechaIngreso: fechaIngreso.toIso8601String(),
      };

  factory EquipoModel.fromJson(Map<String, Object?> json) => EquipoModel(
        id: json[EquipoFields.id] as int?,
        codigo: json[EquipoFields.codigo] as String,
        nombre: json[EquipoFields.nombre] as String,
        tipo: TipoEquipo.fromString(json[EquipoFields.tipo] as String),
        marca: json[EquipoFields.marca] as String,
        modelo: json[EquipoFields.modelo] as String,
        anio: json[EquipoFields.anio] as int,
        estado: EstadoEquipo.fromString(json[EquipoFields.estado] as String),
        ubicacion: json[EquipoFields.ubicacion] as String,
        horometro: json[EquipoFields.horometro] as int,
        fechaIngreso: DateTime.parse(json[EquipoFields.fechaIngreso] as String),
      );

  EquipoModel copy({
    int? id,
    String? codigo,
    String? nombre,
    TipoEquipo? tipo,
    String? marca,
    String? modelo,
    int? anio,
    EstadoEquipo? estado,
    String? ubicacion,
    int? horometro,
    DateTime? fechaIngreso,
  }) =>
      EquipoModel(
        id: id ?? this.id,
        codigo: codigo ?? this.codigo,
        nombre: nombre ?? this.nombre,
        tipo: tipo ?? this.tipo,
        marca: marca ?? this.marca,
        modelo: modelo ?? this.modelo,
        anio: anio ?? this.anio,
        estado: estado ?? this.estado,
        ubicacion: ubicacion ?? this.ubicacion,
        horometro: horometro ?? this.horometro,
        fechaIngreso: fechaIngreso ?? this.fechaIngreso,
      );
}
