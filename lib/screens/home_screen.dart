import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/cita.dart';
import '../services/n8n_service.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  bool _isLoading = false; // Estado de carga

  final String _imageHealthUrl = "https://images.unsplash.com/photo-1576091160550-2173dba999ef?q=80&w=600&auto=format&fit=crop";

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) setState(() => selectedTime = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF0F4F8),
      appBar: AppBar(
        title: Text("Clínica Salud Vital", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.blueAccent,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              height: 160,
              width: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(image: NetworkImage(_imageHealthUrl), fit: BoxFit.cover),
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(20),
              child: Card(
                elevation: 5,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text("Nueva Cita", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                      SizedBox(height: 20),
                      TextField(
                        controller: nameController,
                        decoration: InputDecoration(labelText: "Nombre", prefixIcon: Icon(Icons.person), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
                      ),
                      SizedBox(height: 15),
                      TextField(
                        controller: emailController,
                        decoration: InputDecoration(labelText: "Correo", prefixIcon: Icon(Icons.email), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
                      ),
                      SizedBox(height: 20),
                      ListTile(
                        tileColor: Colors.blue[50],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        leading: Icon(Icons.calendar_today, color: Colors.blueAccent),
                        title: Text(selectedDate == null ? "Seleccionar Fecha" : DateFormat('dd/MM/yyyy').format(selectedDate!)),
                        onTap: () => _selectDate(context),
                      ),
                      SizedBox(height: 10),
                      ListTile(
                        tileColor: Colors.blue[50],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        leading: Icon(Icons.access_time, color: Colors.blueAccent),
                        title: Text(selectedTime == null ? "Seleccionar Hora" : selectedTime!.format(context)),
                        onTap: () => _selectTime(context),
                      ),
                      SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                          onPressed: _isLoading ? null : _enviarCita,
                          child: _isLoading 
                            ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : Text("CONFIRMAR", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Función separada para que el código sea más limpio
  void _enviarCita() async {
    if (nameController.text.isEmpty || selectedDate == null || selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Por favor rellena todos los campos")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final cita = Cita(
        nombre: nameController.text,
        correo: emailController.text,
        fecha: DateFormat('yyyy-MM-dd').format(selectedDate!),
        hora: selectedTime!.format(context),
      );

      bool exito = await N8nService().enviarCita(cita);

      if (exito) {
        nameController.clear();
        emailController.clear();
        setState(() {
          selectedDate = null;
          selectedTime = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.green, content: Text("¡Cita enviada con éxito!")));
      } else {
        throw Exception();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text("Error de conexión con el servidor")));
    } finally {
      setState(() => _isLoading = false);
    }
  }
}