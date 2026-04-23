import 'dart:convert';

import 'package:app_citas/models/cita.dart'; // <--- Usa la ruta completa
import 'package:http/http.dart' as http;

class N8nService {
  final String url = "https://merlymartinezm.app.n8n.cloud/webhook-test/citas";

  Future<bool> enviarCita(Cita cita) async {
    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(cita.toJson()),
    );
    return response.statusCode == 200;
  }
}
