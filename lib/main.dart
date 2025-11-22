import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CRUD Proveedores',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: ProveedoresPage(title: 'CRUD Proveedores'),
    );
  }
}

class ProveedoresPage extends StatefulWidget {
  final String title;
  ProveedoresPage({required this.title});

  @override
  _ProveedoresPageState createState() => _ProveedoresPageState();
}

class _ProveedoresPageState extends State<ProveedoresPage> {
  final String baseUrl = "http://vaperapi.somee.com/api/proveedores";


  List<dynamic> _data = [];

  // Controllers
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _tipoDocumentoController = TextEditingController();
  final TextEditingController _numeroDocumentoController = TextEditingController();
  final TextEditingController _representanteController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _telefonoController = TextEditingController();
  final TextEditingController _direccionController = TextEditingController();
  final TextEditingController _ciudadController = TextEditingController();
  final TextEditingController _estadoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  // --------------------- GET ---------------------
  Future<void> _fetchData() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      print("GET Response Status: ${response.statusCode}");
      print("GET Response Body: ${response.body}");

      if (response.statusCode == 200) {
        setState(() {
          _data = jsonDecode(response.body);
        });
      } else {
        throw Exception("Error al consultar proveedores: ${response.statusCode} - ${response.body}");
      }
    } catch (e) {
      print("Error en GET: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al cargar proveedores: $e")),
      );
    }
  }

  // --------------------- POST ---------------------
  Future<void> _createData() async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "nombreCompletoORazonSocial": _nombreController.text,
          "tipoDocumento": _tipoDocumentoController.text,
          "numeroDocumento": _numeroDocumentoController.text,
          "representanteLegal": _representanteController.text,
          "email": _emailController.text,
          "telefono": _telefonoController.text,
          "direccion": _direccionController.text,
          "ciudad": _ciudadController.text,
          "estado": _estadoController.text
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Proveedor creado")),
        );
        _fetchData();
      } else {
        throw Exception("Error al crear proveedor");
      }
    } catch (e) {
      print(e);
    }
  }

  // --------------------- PUT ---------------------
  Future<void> _updateData(int id) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/$id"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "id": id,
          "nombreCompletoORazonSocial": _nombreController.text,
          "tipoDocumento": _tipoDocumentoController.text,
          "numeroDocumento": _numeroDocumentoController.text,
          "representanteLegal": _representanteController.text,
          "email": _emailController.text,
          "telefono": _telefonoController.text,
          "direccion": _direccionController.text,
          "ciudad": _ciudadController.text,
          "estado": _estadoController.text
        }),
      );
      print("PUT Response Status: ${response.statusCode}");
      print("PUT Response Body: ${response.body}");

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Proveedor actualizado")),
        );
        _fetchData();
      } else {
        throw Exception("Error al actualizar proveedor: ${response.statusCode} - ${response.body}");
      }
    } catch (e) {
      print("Error en PUT: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al actualizar proveedor: $e")),
      );
    }
  }

  // --------------------- DELETE ---------------------
  Future<void> _deleteData(int id) async {
    try {
      final response = await http.delete(Uri.parse("$baseUrl/$id"));
      print("DELETE Response Status: ${response.statusCode}");
      print("DELETE Response Body: ${response.body}");

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Proveedor eliminado")),
        );
        _fetchData();
      } else {
        throw Exception("Error al eliminar proveedor: ${response.statusCode} - ${response.body}");
      }
    } catch (e) {
      print("Error en DELETE: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al eliminar proveedor: $e")),
      );
    }
  }

  // --------------------- FORMULARIO ---------------------
  void _showForm(int? id) {
    if (id != null) {
      final proveedor = _data.firstWhere((e) => e["id"] == id);

      _nombreController.text = proveedor["nombreCompletoORazonSocial"];
      _tipoDocumentoController.text = proveedor["tipoDocumento"];
      _numeroDocumentoController.text = proveedor["numeroDocumento"];
      _representanteController.text = proveedor["representanteLegal"];
      _emailController.text = proveedor["email"];
      _telefonoController.text = proveedor["telefono"];
      _direccionController.text = proveedor["direccion"];
      _ciudadController.text = proveedor["ciudad"];
      _estadoController.text = proveedor["estado"];
    } else {
      _nombreController.clear();
      _tipoDocumentoController.clear();
      _numeroDocumentoController.clear();
      _representanteController.clear();
      _emailController.clear();
      _telefonoController.clear();
      _direccionController.clear();
      _ciudadController.clear();
      _estadoController.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          left: 15,
          right: 15,
          top: 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              campo("Nombre / Razón Social", _nombreController),
              campo("Tipo Documento", _tipoDocumentoController),
              campo("Número Documento", _numeroDocumentoController),
              campo("Representante Legal", _representanteController),
              campo("Email", _emailController),
              campo("Teléfono", _telefonoController),
              campo("Dirección", _direccionController),
              campo("Ciudad", _ciudadController),
              campo("Estado", _estadoController),

              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (id == null) {
                    await _createData();
                  } else {
                    await _updateData(id);
                  }
                  Navigator.pop(context);
                },
                child: Text(id == null ? "Crear" : "Actualizar"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget para campos
  Widget campo(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(hintText: label),
      ),
    );
  }

  // --------------------- UI ---------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(null),
        child: Icon(Icons.add),
      ),
      body: _data.isEmpty
          ? Center(child: Text("No hay proveedores. Toca + para agregar uno."))
          : ListView.builder(
              itemCount: _data.length,
              itemBuilder: (_, index) {
                final item = _data[index];

                return ListTile(
                  title: Text(item["nombreCompletoORazonSocial"]),
                  subtitle: Text(
                      "${item["tipoDocumento"]} - ${item["numeroDocumento"]}\nEmail: ${item["email"]}"),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                          icon: Icon(Icons.edit),
                          onPressed: () => _showForm(item["id"])),
                      IconButton(
                          icon: Icon(Icons.delete),
                          onPressed: () => _deleteData(item["id"])),
                    ],
                  ),
                );
              },
            ),
    );
  }
}