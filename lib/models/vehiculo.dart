class Vehiculo {
  final int? id;
  final String placa;
  final String marca;
  final String modelo;
  final int anio;
  final String color;
  final String propietario;
  final int kilometraje;
  final String tipoServicio;
  final String estado;
  final String fechaIngreso;
  final String observaciones;

  Vehiculo({
    this.id,
    required this.placa,
    required this.marca,
    required this.modelo,
    required this.anio,
    required this.color,
    required this.propietario,
    required this.kilometraje,
    required this.tipoServicio,
    required this.estado,
    required this.fechaIngreso,
    required this.observaciones,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'placa': placa,
      'marca': marca,
      'modelo': modelo,
      'anio': anio,
      'color': color,
      'propietario': propietario,
      'kilometraje': kilometraje,
      'tipo_servicio': tipoServicio,
      'estado': estado,
      'fecha_ingreso': fechaIngreso,
      'observaciones': observaciones,
    };
  }

  factory Vehiculo.fromMap(Map<String, dynamic> map) {
    return Vehiculo(
      id: map['id'] as int?,
      placa: map['placa'] ?? '',
      marca: map['marca'] ?? '',
      modelo: map['modelo'] ?? '',
      anio: map['anio'] is int
          ? map['anio']
          : int.tryParse(map['anio'].toString()) ?? 0,
      color: map['color'] ?? '',
      propietario: map['propietario'] ?? '',
      kilometraje: map['kilometraje'] is int
          ? map['kilometraje']
          : int.tryParse(map['kilometraje'].toString()) ?? 0,
      tipoServicio: map['tipo_servicio'] ?? '',
      estado: map['estado'] ?? 'en_taller',
      fechaIngreso: map['fecha_ingreso'] ?? '',
      observaciones: map['observaciones'] ?? '',
    );
  }

  Vehiculo copyWith({int? id}) {
    return Vehiculo(
      id: id ?? this.id,
      placa: placa,
      marca: marca,
      modelo: modelo,
      anio: anio,
      color: color,
      propietario: propietario,
      kilometraje: kilometraje,
      tipoServicio: tipoServicio,
      estado: estado,
      fechaIngreso: fechaIngreso,
      observaciones: observaciones,
    );
  }
}
