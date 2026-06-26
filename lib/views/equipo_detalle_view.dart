import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:crud_eq_mineros/models/equipo_model.dart';
import 'package:crud_eq_mineros/database/equipo_database.dart';

class EquipoDetalleView extends StatefulWidget {
  const EquipoDetalleView({super.key, this.equipoId});
  final int? equipoId;
  @override
  State<EquipoDetalleView> createState() => _EquipoDetalleViewState();
}

class _EquipoDetalleViewState extends State<EquipoDetalleView> {
  final EquipoDatabase db = EquipoDatabase.instance;
  final _formKey = GlobalKey<FormState>();

  final codigoCtrl = TextEditingController();
  final nombreCtrl = TextEditingController();
  final marcaCtrl = TextEditingController();
  final modeloCtrl = TextEditingController();
  final anioCtrl = TextEditingController();
  final ubicacionCtrl = TextEditingController();
  final horometroCtrl = TextEditingController();

  TipoEquipo tipoSeleccionado = TipoEquipo.excavadora;
  EstadoEquipo estadoSeleccionado = EstadoEquipo.operativo;
  DateTime fechaIngreso = DateTime.now();

  late EquipoModel equipo;
  bool isLoading = false;
  bool isNewEquipo = true;

  static const Color bgPrimary = Color(0xFFF5F0E8);
  static const Color amarilloMina = Color(0xFFFFB300);
  static const Color naranjaAcero = Color(0xFFE65100);
  static const Color grisAcero = Color(0xFF37474F);

  static const Map<EstadoEquipo, Color> estadoColores = {
    EstadoEquipo.operativo: Color(0xFF2E7D32),
    EstadoEquipo.enMantenimiento: Color(0xFFE65100),
    EstadoEquipo.fueraDeServicio: Color(0xFFC62828),
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    codigoCtrl.dispose();
    nombreCtrl.dispose();
    marcaCtrl.dispose();
    modeloCtrl.dispose();
    anioCtrl.dispose();
    ubicacionCtrl.dispose();
    horometroCtrl.dispose();
    super.dispose();
  }

  // CAMBIO 1: genera código automático al abrir pantalla nueva
  Future<void> _loadData() async {
    if (widget.equipoId == null) {
      setState(() => isNewEquipo = true);
      final codigo = await db.generarCodigo(tipoSeleccionado);
      setState(() => codigoCtrl.text = codigo);
      return;
    }
    setState(() => isLoading = true);
    equipo = await db.read(widget.equipoId!);
    codigoCtrl.text = equipo.codigo;
    nombreCtrl.text = equipo.nombre;
    marcaCtrl.text = equipo.marca;
    modeloCtrl.text = equipo.modelo;
    anioCtrl.text = equipo.anio.toString();
    ubicacionCtrl.text = equipo.ubicacion;
    horometroCtrl.text = equipo.horometro.toString();
    tipoSeleccionado = equipo.tipo;
    estadoSeleccionado = equipo.estado;
    fechaIngreso = equipo.fechaIngreso;
    setState(() {
      isNewEquipo = false;
      isLoading = false;
    });
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => isLoading = true);
    final model = EquipoModel(
      codigo: codigoCtrl.text.trim(),
      nombre: nombreCtrl.text.trim(),
      tipo: tipoSeleccionado,
      marca: marcaCtrl.text.trim(),
      modelo: modeloCtrl.text.trim(),
      anio: int.parse(anioCtrl.text.trim()),
      estado: estadoSeleccionado,
      ubicacion: ubicacionCtrl.text.trim(),
      horometro: int.parse(horometroCtrl.text.trim()),
      fechaIngreso: fechaIngreso,
    );
    if (isNewEquipo) {
      await db.create(model);
    } else {
      await db.update(model.copy(id: equipo.id));
    }
    setState(() => isLoading = false);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _eliminar() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar equipo'),
        content: Text(
            '¿Eliminar "${nombreCtrl.text}"? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child:
                const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await db.delete(equipo.id!);
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _seleccionarFecha() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: fechaIngreso,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(primary: naranjaAcero),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => fechaIngreso = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgPrimary,
      appBar: AppBar(
        backgroundColor: grisAcero,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          isNewEquipo ? 'Nuevo Equipo' : 'Editar Equipo',
          style:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (!isNewEquipo)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Color(0xFFEF9A9A)),
              onPressed: _eliminar,
            ),
          IconButton(
            icon: const Icon(Icons.save_outlined, color: amarilloMina),
            onPressed: _guardar,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: naranjaAcero))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTipoSelector(),
                    const SizedBox(height: 20),
                    _buildSectionLabel('Identificación'),
                    // CAMBIO 2: campo código read-only autogenerado
                    _buildCampoCodigoReadOnly(),
                    _buildTextField(
                        nombreCtrl, 'Nombre del equipo', Icons.label_outline),
                    _buildSectionLabel('Especificaciones'),
                    _buildTextField(
                        marcaCtrl, 'Marca', Icons.business_outlined),
                    _buildTextField(modeloCtrl, 'Modelo', Icons.info_outline),
                    _buildTextField(
                        anioCtrl, 'Año', Icons.calendar_today_outlined,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ]),
                    _buildSectionLabel('Estado y Ubicación'),
                    _buildEstadoSelector(),
                    const SizedBox(height: 12),
                    _buildTextField(
                        ubicacionCtrl, 'Ubicación', Icons.location_on_outlined),
                    _buildTextField(horometroCtrl, 'Horómetro (horas)',
                        Icons.timer_outlined,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ]),
                    _buildSectionLabel('Fecha de Ingreso'),
                    _buildFechaSelector(),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _guardar,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: naranjaAcero,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        icon: const Icon(Icons.save, color: Colors.white),
                        label: Text(
                          isNewEquipo ? 'Registrar Equipo' : 'Guardar Cambios',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Row(
        children: [
          Container(
              width: 4,
              height: 16,
              decoration: BoxDecoration(
                color: naranjaAcero,
                borderRadius: BorderRadius.circular(2),
              )),
          const SizedBox(width: 8),
          Text(label.toUpperCase(),
              style: const TextStyle(
                color: grisAcero,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              )),
        ],
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        style: const TextStyle(color: grisAcero),
        validator: (v) =>
            (v == null || v.trim().isEmpty) ? 'Campo requerido' : null,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.black45),
          prefixIcon: Icon(icon, color: naranjaAcero, size: 20),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFDDD8CC)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFDDD8CC)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: naranjaAcero, width: 2),
          ),
          errorStyle: const TextStyle(color: Color(0xFFC62828)),
        ),
      ),
    );
  }

  Widget _buildTipoSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionLabel('Tipo de Equipo'),
        SizedBox(
          height: 105,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: TipoEquipo.values.length,
            itemBuilder: (context, i) {
              final tipo = TipoEquipo.values[i];
              final isSelected = tipoSeleccionado == tipo;
              return GestureDetector(
                // CAMBIO 3: regenera código al cambiar tipo (solo en nuevo equipo)
                onTap: () async {
                  setState(() => tipoSeleccionado = tipo);
                  if (isNewEquipo) {
                    final codigo = await db.generarCodigo(tipo);
                    setState(() => codigoCtrl.text = codigo);
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 82,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? naranjaAcero.withOpacity(0.08)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color:
                          isSelected ? naranjaAcero : const Color(0xFFDDD8CC),
                      width: isSelected ? 2 : 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: naranjaAcero.withOpacity(0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            )
                          ]
                        : [],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        tipo.imagePath,
                        width: 44,
                        height: 44,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.construction,
                          color: isSelected ? naranjaAcero : Colors.black26,
                          size: 36,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        tipo.label,
                        style: TextStyle(
                          color: isSelected ? naranjaAcero : Colors.black45,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEstadoSelector() {
    return Row(
      children: EstadoEquipo.values.map((estado) {
        final isSelected = estadoSeleccionado == estado;
        final color = estadoColores[estado]!;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => estadoSeleccionado = estado),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? color.withOpacity(0.1) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? color : const Color(0xFFDDD8CC),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    estado == EstadoEquipo.operativo
                        ? Icons.check_circle_outline
                        : estado == EstadoEquipo.enMantenimiento
                            ? Icons.build_outlined
                            : Icons.cancel_outlined,
                    color: isSelected ? color : Colors.black26,
                    size: 22,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    estado.label,
                    style: TextStyle(
                      color: isSelected ? color : Colors.black38,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFechaSelector() {
    return GestureDetector(
      onTap: _seleccionarFecha,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFDDD8CC)),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_month_outlined,
                color: naranjaAcero, size: 20),
            const SizedBox(width: 12),
            Text(
              '${fechaIngreso.day.toString().padLeft(2, '0')}/'
              '${fechaIngreso.month.toString().padLeft(2, '0')}/'
              '${fechaIngreso.year}',
              style: const TextStyle(color: grisAcero, fontSize: 15),
            ),
            const Spacer(),
            const Icon(Icons.edit_outlined, color: Colors.black38, size: 16),
          ],
        ),
      ),
    );
  }

  // CAMBIO 2: widget código solo lectura con estilo diferenciado
  Widget _buildCampoCodigoReadOnly() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: codigoCtrl,
        readOnly: true,
        style: const TextStyle(
          color: naranjaAcero,
          fontWeight: FontWeight.bold,
          fontSize: 16,
          letterSpacing: 1.5,
        ),
        decoration: InputDecoration(
          labelText: 'Código (autogenerado)',
          labelStyle: const TextStyle(color: Colors.black45),
          prefixIcon: const Icon(Icons.qr_code, color: naranjaAcero, size: 20),
          suffixIcon:
              const Icon(Icons.lock_outline, color: Colors.black26, size: 18),
          filled: true,
          fillColor: const Color(0xFFFFF8F0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFFFD180)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFFFD180)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: naranjaAcero, width: 1),
          ),
        ),
      ),
    );
  }
}
