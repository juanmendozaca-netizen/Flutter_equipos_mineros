import 'package:flutter/material.dart';
import 'package:crud_eq_mineros/models/equipo_model.dart';
import 'package:crud_eq_mineros/database/equipo_database.dart';
import 'package:crud_eq_mineros/views/equipo_detalle_view.dart';

class EquiposView extends StatefulWidget {
  const EquiposView({super.key});
  @override
  State<EquiposView> createState() => _EquiposViewState();
}

class _EquiposViewState extends State<EquiposView> {
  final EquipoDatabase db = EquipoDatabase.instance;
  List<EquipoModel> equipos = [];
  List<EquipoModel> equiposFiltrados = [];
  final TextEditingController searchController = TextEditingController();
  EstadoEquipo? filtroEstado;
  bool isLoading = true;

  // Paleta minera clara
  static const Color bgPrimary = Color(0xFFF5F0E8); // arena
  static const Color bgCard = Color(0xFFFFFFFF);
  static const Color amarilloMina = Color(0xFFFFB300); // amarillo CAT
  static const Color naranjaAcero = Color(0xFFE65100); // naranja industrial
  static const Color grisAcero = Color(0xFF37474F); // gris oscuro
  static const Color grisClaro = Color(0xFF78909C);

  static const Map<EstadoEquipo, Color> estadoColores = {
    EstadoEquipo.operativo: Color(0xFF2E7D32),
    EstadoEquipo.enMantenimiento: Color(0xFFE65100),
    EstadoEquipo.fueraDeServicio: Color(0xFFC62828),
  };

  static const Map<EstadoEquipo, Color> estadoBg = {
    EstadoEquipo.operativo: Color(0xFFE8F5E9),
    EstadoEquipo.enMantenimiento: Color(0xFFFFF3E0),
    EstadoEquipo.fueraDeServicio: Color(0xFFFFEBEE),
  };

  @override
  void initState() {
    super.initState();
    refreshEquipos();
  }

  @override
  void dispose() {
    db.close();
    searchController.dispose();
    super.dispose();
  }

  Future<void> refreshEquipos() async {
    setState(() => isLoading = true);
    List<EquipoModel> result;
    if (searchController.text.isNotEmpty) {
      result = await db.search(searchController.text);
    } else if (filtroEstado != null) {
      result = await db.readByEstado(filtroEstado!);
    } else {
      result = await db.readAll();
    }
    setState(() {
      equipos = result;
      equiposFiltrados = result;
      isLoading = false;
    });
  }

  void onFiltroEstado(EstadoEquipo? estado) {
    setState(() => filtroEstado = estado);
    refreshEquipos();
  }

  Future<void> goToDetalle({int? id}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EquipoDetalleView(equipoId: id)),
    );
    refreshEquipos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgPrimary,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildHeader(),
          _buildSearchBar(),
          _buildFiltrosEstado(),
          _buildContador(),
          Expanded(child: _buildLista()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => goToDetalle(),
        backgroundColor: amarilloMina,
        foregroundColor: grisAcero,
        icon: const Icon(Icons.add),
        label: const Text(
          'Nuevo Equipo',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: grisAcero,
      elevation: 0,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: amarilloMina,
              borderRadius: BorderRadius.circular(8),
            ),
            child:
                const Icon(Icons.construction, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'EQUIPOS MINEROS',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                'Control de Flota',
                style: TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.build_circle, color: amarilloMina),
          tooltip: 'En mantenimiento',
          onPressed: () => onFiltroEstado(
            filtroEstado == EstadoEquipo.enMantenimiento
                ? null
                : EstadoEquipo.enMantenimiento,
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    final operativos =
        equipos.where((e) => e.estado == EstadoEquipo.operativo).length;
    final mantenimiento =
        equipos.where((e) => e.estado == EstadoEquipo.enMantenimiento).length;
    final fuera =
        equipos.where((e) => e.estado == EstadoEquipo.fueraDeServicio).length;

    return Container(
      color: grisAcero,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: [
          _buildStatChip('${equipos.length}', 'Total', Colors.white,
              const Color(0x33FFFFFF)),
          const SizedBox(width: 8),
          _buildStatChip('$operativos', 'Operativos', const Color(0xFF81C784),
              const Color(0x3381C784)),
          const SizedBox(width: 8),
          _buildStatChip(
              '$mantenimiento', 'Mant.', amarilloMina, const Color(0x33FFB300)),
          const SizedBox(width: 8),
          _buildStatChip('$fuera', 'Fuera', const Color(0xFFEF9A9A),
              const Color(0x33EF9A9A)),
        ],
      ),
    );
  }

  Widget _buildStatChip(
      String number, String label, Color textColor, Color bgColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(number,
                style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w900,
                    fontSize: 20)),
            Text(label,
                style:
                    TextStyle(color: textColor.withOpacity(0.8), fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: TextField(
        controller: searchController,
        onChanged: (_) => refreshEquipos(),
        style: const TextStyle(color: grisAcero),
        decoration: InputDecoration(
          hintText: 'Buscar por nombre o código...',
          hintStyle: const TextStyle(color: Colors.black38),
          prefixIcon: const Icon(Icons.search, color: naranjaAcero),
          suffixIcon: searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.black38),
                  onPressed: () {
                    searchController.clear();
                    refreshEquipos();
                  },
                )
              : null,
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
        ),
      ),
    );
  }

  Widget _buildFiltrosEstado() {
    final opciones = [null, ...EstadoEquipo.values];
    return SizedBox(
      height: 38,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: opciones.length,
        itemBuilder: (context, i) {
          final estado = opciones[i];
          final isSelected = filtroEstado == estado;
          final label = estado == null ? 'Todos' : estado.label;
          final color = estado == null ? naranjaAcero : estadoColores[estado]!;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : color,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
              selected: isSelected,
              onSelected: (_) => onFiltroEstado(estado),
              backgroundColor: Colors.white,
              selectedColor: color,
              checkmarkColor: Colors.white,
              side: BorderSide(color: color, width: 1.5),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContador() {
    final enMant =
        equipos.where((e) => e.estado == EstadoEquipo.enMantenimiento).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${equiposFiltrados.length} equipo(s) encontrado(s)',
            style: const TextStyle(color: grisClaro, fontSize: 12),
          ),
          if (enMant > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: naranjaAcero, width: 1),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber,
                      color: naranjaAcero, size: 13),
                  const SizedBox(width: 4),
                  Text(
                    '$enMant en mantenimiento',
                    style: const TextStyle(
                        color: naranjaAcero,
                        fontSize: 11,
                        fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLista() {
    if (isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: naranjaAcero));
    }
    if (equiposFiltrados.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.precision_manufacturing_outlined,
                color: Colors.black12, size: 72),
            const SizedBox(height: 16),
            const Text('Sin equipos registrados',
                style: TextStyle(color: Colors.black38, fontSize: 16)),
            const SizedBox(height: 6),
            const Text('Presiona + para agregar uno',
                style: TextStyle(color: Colors.black26, fontSize: 13)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
      itemCount: equiposFiltrados.length,
      itemBuilder: (_, i) => _buildCard(equiposFiltrados[i]),
    );
  }

  Widget _buildCard(EquipoModel equipo) {
    final colorEstado = estadoColores[equipo.estado]!;
    final bgEstado = estadoBg[equipo.estado]!;

    return GestureDetector(
      onTap: () => goToDetalle(id: equipo.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: bgCard,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
          border: Border(
            left: BorderSide(color: colorEstado, width: 5),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Imagen del tipo
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F0E8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFDDD8CC), width: 1),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: Image.asset(
                    equipo.tipo.imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.construction,
                      color: Colors.black26,
                      size: 32,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(equipo.codigo,
                            style: const TextStyle(
                              color: naranjaAcero,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            )),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: bgEstado,
                            borderRadius: BorderRadius.circular(20),
                            border:
                                Border.all(color: colorEstado.withOpacity(0.4)),
                          ),
                          child: Text(equipo.estado.label,
                              style: TextStyle(
                                color: colorEstado,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              )),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(equipo.nombre,
                        style: const TextStyle(
                          color: grisAcero,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        )),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.category_outlined,
                            color: Colors.black38, size: 13),
                        const SizedBox(width: 4),
                        Text(
                          '${equipo.tipo.label} · ${equipo.marca} ${equipo.modelo}',
                          style: const TextStyle(
                              color: Colors.black45, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            color: Colors.black38, size: 13),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(equipo.ubicacion,
                              style: const TextStyle(
                                  color: Colors.black38, fontSize: 12),
                              overflow: TextOverflow.ellipsis),
                        ),
                        const Icon(Icons.timer_outlined,
                            color: Colors.black38, size: 13),
                        const SizedBox(width: 4),
                        Text('${equipo.horometro}h',
                            style: const TextStyle(
                                color: Colors.black38, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.black26, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
