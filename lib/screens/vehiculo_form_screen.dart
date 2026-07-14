import 'package:flutter/material.dart';
import '../models/vehiculo.dart';
import '../database/database_helper.dart';

class VehiculoFormScreen extends StatefulWidget {
  final Vehiculo? vehiculo; // null = crear, no-null = editar

  const VehiculoFormScreen({super.key, this.vehiculo});

  @override
  State<VehiculoFormScreen> createState() => _VehiculoFormScreenState();
}

class _VehiculoFormScreenState extends State<VehiculoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseHelper _db = DatabaseHelper.instance;

  late TextEditingController _placaCtrl;
  late TextEditingController _marcaCtrl;
  late TextEditingController _modeloCtrl;
  late TextEditingController _anioCtrl;
  late TextEditingController _colorCtrl;
  late TextEditingController _propietarioCtrl;
  late TextEditingController _kilometrajeCtrl;
  late TextEditingController _tipoServicioCtrl;
  late TextEditingController _fechaCtrl;
  late TextEditingController _observacionesCtrl;

  String _estado = 'en_taller';
  bool _guardando = false;

  bool get _esEdicion => widget.vehiculo != null;

  @override
  void initState() {
    super.initState();
    final v = widget.vehiculo;
    _placaCtrl = TextEditingController(text: v?.placa ?? '');
    _marcaCtrl = TextEditingController(text: v?.marca ?? '');
    _modeloCtrl = TextEditingController(text: v?.modelo ?? '');
    _anioCtrl = TextEditingController(text: v?.anio.toString() ?? '');
    _colorCtrl = TextEditingController(text: v?.color ?? '');
    _propietarioCtrl = TextEditingController(text: v?.propietario ?? '');
    _kilometrajeCtrl =
        TextEditingController(text: v?.kilometraje.toString() ?? '');
    _tipoServicioCtrl = TextEditingController(text: v?.tipoServicio ?? '');
    _fechaCtrl = TextEditingController(text: v?.fechaIngreso ?? '');
    _observacionesCtrl = TextEditingController(text: v?.observaciones ?? '');
    if (v != null) {
      _estado = v.estado.isNotEmpty ? v.estado : 'en_taller';
    }
  }

  @override
  void dispose() {
    _placaCtrl.dispose();
    _marcaCtrl.dispose();
    _modeloCtrl.dispose();
    _anioCtrl.dispose();
    _colorCtrl.dispose();
    _propietarioCtrl.dispose();
    _kilometrajeCtrl.dispose();
    _tipoServicioCtrl.dispose();
    _fechaCtrl.dispose();
    _observacionesCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    final vehiculo = Vehiculo(
      id: widget.vehiculo?.id,
      placa: _placaCtrl.text.trim(),
      marca: _marcaCtrl.text.trim(),
      modelo: _modeloCtrl.text.trim(),
      anio: int.tryParse(_anioCtrl.text) ?? 0,
      color: _colorCtrl.text.trim(),
      propietario: _propietarioCtrl.text.trim(),
      kilometraje: int.tryParse(_kilometrajeCtrl.text) ?? 0,
      tipoServicio: _tipoServicioCtrl.text.trim(),
      estado: _estado,
      fechaIngreso: _fechaCtrl.text.trim(),
      observaciones: _observacionesCtrl.text.trim(),
    );

    try {
      if (_esEdicion) {
        await _db.actualizarVehiculo(vehiculo);
      } else {
        await _db.insertarVehiculo(vehiculo);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Widget _buildTextField(TextEditingController controller, String label, {IconData? icon, TextInputType? type, String? Function(String?)? validator, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        validator: validator,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null ? Icon(icon) : null,
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar Vehículo' : 'Nuevo Vehículo', style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.grey[50],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Datos del Vehículo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(_placaCtrl, 'Placa', icon: Icons.pin, validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(_anioCtrl, 'Año', icon: Icons.calendar_today, type: TextInputType.number),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(_marcaCtrl, 'Marca', icon: Icons.directions_car, validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(_modeloCtrl, 'Modelo', icon: Icons.car_repair),
                          ),
                        ],
                      ),
                      _buildTextField(_colorCtrl, 'Color', icon: Icons.color_lens),
                      _buildTextField(_kilometrajeCtrl, 'Kilometraje', icon: Icons.speed, type: TextInputType.number),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Servicio y Propietario', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      _buildTextField(_propietarioCtrl, 'Propietario', icon: Icons.person, validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null),
                      _buildTextField(_tipoServicioCtrl, 'Tipo de Servicio', icon: Icons.build),
                      _buildTextField(_fechaCtrl, 'Fecha de Ingreso (YYYY-MM-DD)', icon: Icons.date_range),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: DropdownButtonFormField<String>(
                          value: _estado,
                          decoration: InputDecoration(
                            labelText: 'Estado',
                            prefixIcon: const Icon(Icons.info_outline),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'en_taller', child: Text('En taller')),
                            DropdownMenuItem(value: 'en_reparacion', child: Text('En reparación')),
                            DropdownMenuItem(value: 'listo_para_entrega', child: Text('Listo para entrega')),
                            DropdownMenuItem(value: 'entregado', child: Text('Entregado')),
                          ],
                          onChanged: (v) => setState(() => _estado = v!),
                        ),
                      ),
                      _buildTextField(_observacionesCtrl, 'Observaciones', icon: Icons.note, maxLines: 3),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _guardando ? null : _guardar,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _guardando
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(_esEdicion ? 'Actualizar Vehículo' : 'Guardar Vehículo', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
