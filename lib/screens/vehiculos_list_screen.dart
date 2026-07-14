import 'package:flutter/material.dart';
import '../models/vehiculo.dart';
import '../database/database_helper.dart';
import 'vehiculo_form_screen.dart';

class VehiculosListScreen extends StatefulWidget {
  const VehiculosListScreen({super.key});

  @override
  State<VehiculosListScreen> createState() => _VehiculosListScreenState();
}

class _VehiculosListScreenState extends State<VehiculosListScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;
  late Future<List<Vehiculo>> _futureVehiculos;

  @override
  void initState() {
    super.initState();
    _cargarVehiculos();
  }

  void _cargarVehiculos() {
    setState(() {
      _futureVehiculos = _db.obtenerVehiculos();
    });
  }

  Future<void> _confirmarEliminar(Vehiculo vehiculo) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar registro'),
        content: Text(
            '¿Seguro que deseas eliminar el vehículo con placa "${vehiculo.placa}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await _db.eliminarVehiculo(vehiculo.id!);
      _cargarVehiculos();
    }
  }

  Color _colorEstado(String estado) {
    switch (estado) {
      case 'en_reparacion':
        return Colors.orange;
      case 'listo_para_entrega':
        return Colors.green;
      case 'entregado':
        return Colors.blueGrey;
      default:
        return Colors.blueAccent; // en_taller
    }
  }

  String _textoEstado(String estado) {
    switch (estado) {
      case 'en_reparacion':
        return 'En reparación';
      case 'listo_para_entrega':
        return 'Listo para entrega';
      case 'entregado':
        return 'Entregado';
      default:
        return 'En taller';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Taller Mecánico', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
      ),
      body: FutureBuilder<List<Vehiculo>>(
        future: _futureVehiculos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final vehiculos = snapshot.data ?? [];
          if (vehiculos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.directions_car_filled_outlined, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text('No hay vehículos registrados', style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: vehiculos.length,
            itemBuilder: (context, index) {
              final vehiculo = vehiculos[index];
              return Card(
                elevation: 1.5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () async {
                    final actualizado = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VehiculoFormScreen(vehiculo: vehiculo),
                      ),
                    );
                    if (actualizado == true) _cargarVehiculos();
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: _colorEstado(vehiculo.estado).withOpacity(0.15),
                          child: Icon(Icons.directions_car, color: _colorEstado(vehiculo.estado), size: 28),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${vehiculo.marca} ${vehiculo.modelo}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      vehiculo.placa,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      vehiculo.propietario,
                                      style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _textoEstado(vehiculo.estado),
                                style: TextStyle(color: _colorEstado(vehiculo.estado), fontWeight: FontWeight.w600, fontSize: 12),
                              )
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete_outline, color: Colors.red.shade400),
                          onPressed: () => _confirmarEliminar(vehiculo),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Nuevo'),
        onPressed: () async {
          final creado = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const VehiculoFormScreen()),
          );
          if (creado == true) _cargarVehiculos();
        },
      ),
    );
  }
}
