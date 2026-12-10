/// Modelos para `GET /api/ia/reportes/comparar` (4 modos: deportistas,
/// equipos, partidos y periodos).
library;

const List<({String id, String label, String ayuda})> kCompararModos = [
  (id: 'deportistas', label: 'Deportistas', ayuda: 'Elige de 2 a 6 deportistas.'),
  (id: 'equipos', label: 'Equipos', ayuda: 'Elige de 2 a 4 equipos.'),
  (id: 'partidos', label: 'Partidos', ayuda: 'Compara de 2 a 8 partidos.'),
  (
    id: 'periodos',
    label: 'Periodos',
    ayuda: 'Compara el mismo deportista o equipo en dos rangos de fechas.',
  ),
];

const Map<String, int> kCompararLimites = {
  'deportistas': 6,
  'equipos': 4,
  'partidos': 8,
};

class CompararItem {
  final String id;
  final String nombre;
  final String apellido;
  final String posicion;
  final String nivel;
  final String categoria;
  final String temporada;
  final String fecha;
  final int? setsGanados;
  final int? setsPerdidos;
  final String equipo;
  final String desde;
  final String hasta;
  final bool analisisRestringido;

  const CompararItem({
    required this.id,
    this.nombre = '',
    this.apellido = '',
    this.posicion = '',
    this.nivel = '',
    this.categoria = '',
    this.temporada = '',
    this.fecha = '',
    this.setsGanados,
    this.setsPerdidos,
    this.equipo = '',
    this.desde = '',
    this.hasta = '',
    this.analisisRestringido = false,
  });

  factory CompararItem.fromJson(Map<String, dynamic> j) => CompararItem(
        id: (j['id'] ?? '').toString(),
        nombre: (j['nombre'] ?? '').toString().trim(),
        apellido: (j['apellido'] ?? '').toString().trim(),
        posicion: (j['posicion'] ?? '').toString().trim(),
        nivel: (j['nivel'] ?? '').toString().trim(),
        categoria: (j['categoria'] ?? '').toString().trim(),
        temporada: (j['temporada'] ?? '').toString().trim(),
        fecha: (j['fecha'] ?? '').toString().trim(),
        setsGanados: _toInt(j['setsGanados']),
        setsPerdidos: _toInt(j['setsPerdidos']),
        equipo: (j['equipo'] ?? '').toString().trim(),
        desde: (j['desde'] ?? '').toString().trim(),
        hasta: (j['hasta'] ?? '').toString().trim(),
        analisisRestringido:
            (j['analisis_restringido'] ?? j['analisisRestringido']) == true,
      );

  String titulo(String tipo) {
    if (tipo == 'deportistas') {
      final full = [nombre, apellido].where((s) => s.isNotEmpty).join(' ');
      return full.isNotEmpty ? full : 'Deportista';
    }
    return nombre.isNotEmpty ? nombre : 'Elemento';
  }

  String subtitulo(String tipo) {
    if (tipo == 'deportistas') {
      final p = [posicion, nivel].where((s) => s.isNotEmpty).join(' · ');
      return p.isNotEmpty ? p : 'Deportista';
    }
    if (tipo == 'equipos') {
      final p = [categoria, temporada].where((s) => s.isNotEmpty).join(' · ');
      return p.isNotEmpty ? p : 'Equipo';
    }
    if (tipo == 'partidos') {
      final sets = (setsGanados != null && setsPerdidos != null)
          ? '$setsGanados-$setsPerdidos'
          : '';
      return [fecha, sets, equipo].where((s) => s.isNotEmpty).join(' · ');
    }
    return [desde, hasta].where((s) => s.isNotEmpty).join(' → ');
  }
}

class CompararValor {
  final double? valor;
  final bool restringido;

  const CompararValor({this.valor, this.restringido = false});

  factory CompararValor.fromJson(Map<String, dynamic> j) => CompararValor(
        valor: _toDouble(j['valor']),
        restringido: j['restringido'] == true,
      );
}

class CompararFila {
  final String clave;
  final String titulo;
  final String unidad;
  final bool menorEsMejor;
  final double? diferencia;
  final List<String> mejores;
  final List<CompararValor> valores;

  const CompararFila({
    required this.clave,
    required this.titulo,
    this.unidad = '',
    this.menorEsMejor = false,
    this.diferencia,
    this.mejores = const [],
    this.valores = const [],
  });

  factory CompararFila.fromJson(Map<String, dynamic> j) => CompararFila(
        clave: (j['clave'] ?? '').toString(),
        titulo: (j['titulo'] ?? '').toString(),
        unidad: (j['unidad'] ?? '').toString(),
        menorEsMejor: j['menorEsMejor'] == true,
        diferencia: _toDouble(j['diferencia']),
        mejores: j['mejores'] is List
            ? (j['mejores'] as List).map((e) => e.toString()).toList()
            : const [],
        valores: j['valores'] is List
            ? (j['valores'] as List)
                .whereType<Map>()
                .map((m) => CompararValor.fromJson(Map<String, dynamic>.from(m)))
                .toList()
            : const [],
      );
}

class ReporteCompararData {
  final String tipo;
  final String generado;
  final String desde;
  final String hasta;
  final String anteriorDesde;
  final String anteriorHasta;
  final List<String> advertencias;
  final List<CompararItem> items;
  final List<CompararFila> tabla;

  const ReporteCompararData({
    required this.tipo,
    this.generado = '',
    this.desde = '',
    this.hasta = '',
    this.anteriorDesde = '',
    this.anteriorHasta = '',
    this.advertencias = const [],
    this.items = const [],
    this.tabla = const [],
  });

  factory ReporteCompararData.fromJson(Map<String, dynamic> j) {
    final per = j['periodo'] is Map
        ? Map<String, dynamic>.from(j['periodo'] as Map)
        : const <String, dynamic>{};
    return ReporteCompararData(
      tipo: (j['tipo'] ?? 'deportistas').toString(),
      generado: (j['generado'] ?? '').toString(),
      desde: (per['desde'] ?? '').toString(),
      hasta: (per['hasta'] ?? '').toString(),
      anteriorDesde: (per['anteriorDesde'] ?? '').toString(),
      anteriorHasta: (per['anteriorHasta'] ?? '').toString(),
      advertencias: j['advertencias'] is List
          ? (j['advertencias'] as List).map((e) => e.toString()).toList()
          : const [],
      items: j['items'] is List
          ? (j['items'] as List)
              .whereType<Map>()
              .map((m) => CompararItem.fromJson(Map<String, dynamic>.from(m)))
              .toList()
          : const [],
      tabla: j['tabla'] is List
          ? (j['tabla'] as List)
              .whereType<Map>()
              .map((m) => CompararFila.fromJson(Map<String, dynamic>.from(m)))
              .toList()
          : const [],
    );
  }
}

int? _toInt(dynamic v) =>
    v == null ? null : (v is num ? v.toInt() : int.tryParse(v.toString()));

double? _toDouble(dynamic v) =>
    v == null ? null : (v is num ? v.toDouble() : double.tryParse(v.toString()));
