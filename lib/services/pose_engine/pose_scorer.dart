import 'dart:math' as math;

import '../../models/sesion_analisis_payload.dart';
import 'technique_standards.dart';

export 'technique_standards.dart';

/// Resultado de evaluar una repetición (replica `evaluarRepeticion` de `scorer.js`).
class EvaluacionRepeticion {
  final String movimiento;
  final String version;
  final String nivel;
  final bool valida;
  final String? motivo;
  final int? score;
  final List<MedidaPayload> medidas;
  final List<ErrorPayload> errores;
  final ErrorPayload? principal;
  final List<String> puntosClave;

  const EvaluacionRepeticion({
    required this.movimiento,
    required this.version,
    required this.nivel,
    required this.valida,
    this.motivo,
    this.score,
    required this.medidas,
    required this.errores,
    this.principal,
    required this.puntosClave,
  });
}

/// Motor de puntuación biomecánica en Dart.
/// Replica las reglas de `VolleyScan_Next/volleyscan/src/lib/engine/scorer.js`.
class PoseScorer {
  static const Map<String, double> toleranciaNivel = {
    'principiante': 1.25,
    'intermedio': 1.0,
    'avanzado': 0.85,
    'profesional': 0.75,
  };

  static const Map<String, String> nombresFases = {
    'fase_1': 'Preparación / Impulso',
    'fase_2': 'Carga / Armado',
    'fase_3': 'Contacto / Pico',
    'fase_4': 'Aterrizaje / Recuperación',
  };

  static double _round(double n, [int d = 2]) {
    final p = math.pow(10, d).toDouble();
    return (n * p).round() / p;
  }

  /// Puntaje de una medida entre 0 y 1 (1 dentro del rango ideal, decae linealmente).
  static double? puntajeMedida(
    double? valor,
    List<double> ideal,
    double margen,
  ) {
    if (valor == null || !valor.isFinite || margen <= 0) return null;
    final min = ideal[0];
    final max = ideal[1];
    if (valor < min) return (1.0 - (min - valor) / margen).clamp(0.0, 1.0);
    if (valor > max) return (1.0 - (valor - max) / margen).clamp(0.0, 1.0);
    return 1.0;
  }

  static String severidadDe(double puntaje) =>
      puntaje < 0.4 ? 'alta' : (puntaje < 0.65 ? 'media' : 'baja');

  /// Clasifica automáticamente la técnica a partir de las 4 fases y salto.
  static String detectarTecnicaAuto({
    required double? alturaSalto,
    required double? hombroPico,
    required double? codoPico,
    required double? rodillaPrep,
    required double? troncoPico,
  }) {
    final salto = alturaSalto ?? 0.0;
    final hombro = hombroPico ?? 90.0;
    final codo = codoPico ?? 120.0;
    final rodilla = rodillaPrep ?? 140.0;
    final tronco = troncoPico ?? 15.0;

    if (salto >= 0.16) {
      if (hombro >= 145 && codo >= 140) return 'remate';
      if (hombro >= 135 && tronco <= 18) return 'bloqueo';
      return 'remate';
    }
    if (hombro >= 130 && codo >= 135) return 'saque';
    if (rodilla <= 135 && hombro < 105) return 'recepcion';
    return 'pase';
  }

  /// Evalúa los valores medidos de una repetición contra el estándar de la técnica.
  static EvaluacionRepeticion evaluarRepeticion({
    required String tecnica,
    required Map<String, double?> valores,
    String nivel = 'intermedio',
  }) {
    final standard = TechniqueStandards.para(tecnica);
    final normNivel = toleranciaNivel.containsKey(nivel) ? nivel : 'intermedio';
    final tolerancia = toleranciaNivel[normNivel] ?? 1.0;

    final defsById = {for (final d in standard.medidas) d.id: d};
    final medidas = <MedidaPayload>[];

    for (final def in standard.medidas) {
      final raw = valores[def.id];
      final valor = (raw != null && raw.isFinite) ? raw : null;
      final puntaje = puntajeMedida(valor, def.ideal, def.margen * tolerancia);
      final estado = puntaje == null
          ? 'sin_dato'
          : valor! < def.ideal[0]
          ? 'bajo'
          : valor > def.ideal[1]
          ? 'alto'
          : 'ok';

      medidas.add(
        MedidaPayload(
          id: def.id,
          nombre: def.nombre,
          fase: def.fase,
          unidad: def.unidad,
          valor: valor == null ? null : _round(valor, 2),
          ideal: def.ideal,
          peso: def.peso,
          puntaje: puntaje == null ? null : _round(puntaje, 3),
          estado: estado,
        ),
      );
    }

    final conDato = medidas.where((m) => m.puntaje != null).toList();
    final pesoConDato = conDato.fold<int>(0, (acc, m) => acc + m.peso);

    if (pesoConDato < standard.pesoMinimo) {
      return EvaluacionRepeticion(
        movimiento: standard.id,
        version: standard.version,
        nivel: normNivel,
        valida: false,
        motivo:
            'No se vieron suficientes articulaciones para evaluar. Revisa el encuadre y la luz.',
        score: null,
        medidas: medidas,
        errores: const [],
        principal: null,
        puntosClave: const [],
      );
    }

    final weighted = conDato.fold<double>(
      0.0,
      (acc, m) => acc + (m.peso * m.puntaje!),
    );
    final score = ((weighted / pesoConDato) * 100.0).round().clamp(0, 100);

    final errores = conDato
        .where((m) => m.estado != 'ok' && m.puntaje! < standard.umbralError)
        .map((m) {
          final def = defsById[m.id]!;
          return ErrorPayload(
            medidaId: m.id,
            fase: m.fase,
            severidad: severidadDe(m.puntaje!),
            nombre: m.nombre,
            mensaje: m.estado == 'bajo' ? def.mensajeBajo : def.mensajeAlto,
            porQue: def.porQue,
            ejercicio: def.ejercicio,
            valor: m.valor,
            ideal: m.ideal,
            impacto: _round(m.peso * (1.0 - m.puntaje!), 2),
          );
        })
        .toList()
      ..sort((a, b) => b.impacto.compareTo(a.impacto));

    final fuertes = conDato.where((m) => m.puntaje! >= 0.9).toList()
      ..sort((a, b) => b.peso.compareTo(a.peso));

    return EvaluacionRepeticion(
      movimiento: standard.id,
      version: standard.version,
      nivel: normNivel,
      valida: true,
      score: score,
      medidas: medidas,
      errores: errores,
      principal: errores.isNotEmpty ? errores.first : null,
      puntosClave: fuertes.map((m) => defsById[m.id]!.fortaleza).toList(),
    );
  }
}
