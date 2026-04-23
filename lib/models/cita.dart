class Cita {
  final String nombre;
  final String correo;
  final String fecha;
  final String hora;

  Cita({required this.nombre, required this.correo, required this.fecha, required this.hora});

  Map<String, dynamic> toJson() => {
    'nombre': nombre,
    'correo': correo,
    'fecha': fecha,
    'hora': hora,
  };
}