/// Definición de una medida biomecánica dentro del estándar de una técnica.
class MedidaDef {
  final String id;
  final String nombre;
  final String fase; // 'fase_1' | 'fase_2' | 'fase_3' | 'fase_4'
  final String unidad;
  final List<double> ideal;
  final double margen;
  final int peso;
  final String mensajeBajo;
  final String mensajeAlto;
  final String porQue;
  final String ejercicio;
  final String fortaleza;

  const MedidaDef(
    this.id,
    this.nombre,
    this.fase,
    this.ideal,
    this.margen,
    this.peso, {
    this.unidad = '°',
    required this.mensajeBajo,
    required this.mensajeAlto,
    required this.porQue,
    required this.ejercicio,
    required this.fortaleza,
  });
}

/// Estándar biomecánico de una técnica de voleibol.
class StandardTecnica {
  final String id;
  final String version;
  final int pesoMinimo;
  final double umbralError;
  final List<MedidaDef> medidas;

  const StandardTecnica({
    required this.id,
    this.version = '1.0',
    required this.pesoMinimo,
    this.umbralError = 0.75,
    required this.medidas,
  });
}

/// Estándares biomecánicos para las 5 técnicas de VolleyScan.
class TechniqueStandards {
  static StandardTecnica para(String tecnica) {
    switch (tecnica.trim().toLowerCase()) {
      case 'saque':
        return saque;
      case 'recepcion':
        return recepcion;
      case 'bloqueo':
        return bloqueo;
      case 'pase':
        return pase;
      case 'remate':
      default:
        return remate;
    }
  }

  static const StandardTecnica remate = StandardTecnica(
    id: 'remate',
    pesoMinimo: 50,
    medidas: [
      MedidaDef(
        'rodilla_impulso', 'Flexión de rodillas en impulso', 'fase_1', [95, 130], 35, 25,
        mensajeBajo: 'Flexionaste demasiado las rodillas al impulsarte.',
        mensajeAlto: 'Flexiona más las rodillas antes de saltar para ganar potencia.',
        porQue: 'Una flexión óptima carga los cuádriceps y eleva el salto vertical.',
        ejercicio: 'Sentadillas con salto explosivo (3x10).',
        fortaleza: 'Buena flexión de rodillas en el impulso.',
      ),
      MedidaDef(
        'codo_armado', 'Armado del codo en carga', 'fase_2', [75, 115], 35, 20,
        mensajeBajo: 'Cerraste demasiado el codo durante el armado.',
        mensajeAlto: 'Flexiona el codo hacia atrás en la carga para generar látigo.',
        porQue: 'Un buen armado acelera la mano hacia el balón sin sobrecargar el hombro.',
        ejercicio: 'Lanzamientos de balón medicinal sobre la cabeza (3x12).',
        fortaleza: 'Armado eficiente del brazo ejecutor.',
      ),
      MedidaDef(
        'codo_contacto', 'Extensión de codo en contacto', 'fase_3', [155, 180], 35, 30,
        mensajeBajo: 'Golpeaste con el codo flexionado; extiende más el brazo.',
        mensajeAlto: 'Evita hiperextender el codo en el contacto.',
        porQue: 'Impactar con el brazo extendido maximiza el punto de alcance.',
        ejercicio: 'Remate contra pared buscando contacto alto (3x15).',
        fortaleza: 'Excelente extensión del brazo al contacto.',
      ),
      MedidaDef(
        'hombro_contacto', 'Elevación de hombro en contacto', 'fase_3', [145, 180], 35, 15,
        mensajeBajo: 'Eleva más el hombro para golpear arriba del cuerpo.',
        mensajeAlto: 'Controla la hiperextensión del hombro al golpear.',
        porQue: 'Un contacto alto reduce bloqueos y mejora el ángulo de ataque.',
        ejercicio: 'Movilidad escapular y toques altos en red.',
        fortaleza: 'Buena elevación de hombro en el punto más alto.',
      ),
      MedidaDef(
        'rodilla_aterrizaje', 'Amortiguación en aterrizaje', 'fase_4', [105, 145], 35, 10,
        mensajeBajo: 'No colapses tanto las rodillas al caer.',
        mensajeAlto: 'Amortigua más la caída flexionando rodillas y caderas.',
        porQue: 'Absorber el impacto protege ligamentos y meniscos.',
        ejercicio: 'Caídas controladas desde cajón bajo (3x8).',
        fortaleza: 'Aterrizaje estable y bien amortiguado.',
      ),
    ],
  );

  static const StandardTecnica saque = StandardTecnica(
    id: 'saque',
    pesoMinimo: 50,
    medidas: [
      MedidaDef(
        'rodilla_impulso', 'Base de piernas en preparación', 'fase_1', [130, 165], 35, 15,
        mensajeBajo: 'Mantén una postura más erguida al iniciar el saque.',
        mensajeAlto: 'Desbloquea ligeramente las rodillas para transferir peso.',
        porQue: 'Una base equilibrada facilita la transferencia de fuerza.',
        ejercicio: 'Transferencia de peso paso-golpe sin balón.',
        fortaleza: 'Base estable al preparar el saque.',
      ),
      MedidaDef(
        'codo_armado', 'Armado del codo en saque', 'fase_2', [80, 120], 35, 25,
        mensajeBajo: 'Abre ligeramente el codo al armar el saque.',
        mensajeAlto: 'Retrae el codo antes del golpe para mayor control.',
        porQue: 'El armado compacto permite un contacto firme y repetible.',
        ejercicio: 'Saque flotante a zona objetivo (3x10).',
        fortaleza: 'Armado compacto y controlado.',
      ),
      MedidaDef(
        'codo_contacto', 'Extensión de codo al golpear', 'fase_3', [155, 180], 35, 35,
        mensajeBajo: 'Extiende el brazo completamente al impactar el balón.',
        mensajeAlto: 'Mantén la extensión natural sin bloquear bruscamente.',
        porQue: 'El brazo extendido da dirección y velocidad consistente.',
        ejercicio: 'Lanzamiento y golpeo alto contra pared.',
        fortaleza: 'Contacto firme con brazo extendido.',
      ),
      MedidaDef(
        'tronco_contacto', 'Estabilidad del tronco', 'fase_4', [0, 22], 25, 25,
        mensajeBajo: 'Postura correcta.',
        mensajeAlto: 'Evita inclinar demasiado el tronco al golpear el saque.',
        porQue: 'Un tronco estable mejora la precisión del servicio.',
        ejercicio: 'Planchas frontales y rotación controlada de core.',
        fortaleza: 'Tronco alineado durante todo el saque.',
      ),
    ],
  );

  static const StandardTecnica recepcion = StandardTecnica(
    id: 'recepcion',
    pesoMinimo: 50,
    medidas: [
      MedidaDef(
        'rodilla_impulso', 'Flexión de rodillas en recepción', 'fase_1', [95, 130], 35, 30,
        mensajeBajo: 'No bajes demasiado el centro de gravedad; mantén movilidad.',
        mensajeAlto: 'Flexiona más las rodillas para recibir desde abajo.',
        porQue: 'Bajar el centro de gravedad mejora estabilidad y control.',
        ejercicio: 'Desplazamientos laterales en postura baja (3x30s).',
        fortaleza: 'Postura baja y activa en recepción.',
      ),
      MedidaDef(
        'tronco_contacto', 'Inclinación de tronco controlada', 'fase_2', [15, 38], 25, 20,
        mensajeBajo: 'Inclina ligeramente el tronco hacia adelante.',
        mensajeAlto: 'No te encorves en exceso; usa más las piernas.',
        porQue: 'Una inclinación moderada proyecta el pase hacia el colocador.',
        ejercicio: 'Recepción con control de postura frente a espejo.',
        fortaleza: 'Buena inclinación del tronco al recibir.',
      ),
      MedidaDef(
        'codo_contacto', 'Extensión de brazos en plataforma', 'fase_3', [160, 180], 30, 35,
        mensajeBajo: 'Mantén los codos completamente extendidos al recibir.',
        mensajeAlto: 'Mantén la plataforma firme y alineada.',
        porQue: 'Doblar los codos desvía el balón y resta precisión.',
        ejercicio: 'Recepción en parejas manteniendo plataforma fija.',
        fortaleza: 'Plataforma de antebrazos firme y extendida.',
      ),
      MedidaDef(
        'rodilla_aterrizaje', 'Extensión de salida tras contacto', 'fase_4', [125, 165], 30, 15,
        mensajeBajo: 'Acompaña el balón extendiendo ligeramente las piernas.',
        mensajeAlto: 'Evita saltar al recibir; acompaña con suavidad.',
        porQue: 'Empujar con piernas permite amortiguar saques potentes.',
        ejercicio: 'Recepción con énfasis en extensión suave de rodillas.',
        fortaleza: 'Acompañamiento fluido tras el contacto.',
      ),
    ],
  );

  static const StandardTecnica bloqueo = StandardTecnica(
    id: 'bloqueo',
    pesoMinimo: 50,
    medidas: [
      MedidaDef(
        'rodilla_impulso', 'Flexión de rodillas para bloqueo', 'fase_1', [100, 135], 35, 25,
        mensajeBajo: 'Flexiona menos para reaccionar más rápido en la red.',
        mensajeAlto: 'Flexiona más las rodillas para despegar verticalmente.',
        porQue: 'Un impulso vertical rápido llega a tiempo al atacante rival.',
        ejercicio: 'Saltos de bloqueo repetidos en red (3x8).',
        fortaleza: 'Impulso vertical rápido y equilibrado.',
      ),
      MedidaDef(
        'hombro_contacto', 'Elevación de brazos en bloqueo', 'fase_3', [155, 180], 30, 30,
        mensajeBajo: 'Eleva más los hombros para invadir el plano de la red.',
        mensajeAlto: 'Mantén los hombros alineados arriba.',
        porQue: 'Alcanzar máxima altura cierra el ángulo de remate rival.',
        ejercicio: 'Bloqueo estático con manos sobre la cinta.',
        fortaleza: 'Gran alcance vertical en la red.',
      ),
      MedidaDef(
        'codo_contacto', 'Extensión de codos en bloqueo', 'fase_3', [160, 180], 30, 25,
        mensajeBajo: 'Extiende completamente ambos codos al bloquear.',
        mensajeAlto: 'Brazos firmes en la máxima extensión.',
        porQue: 'Brazos firmes evitan que el balón rompa el bloqueo.',
        ejercicio: 'Empuje de pared con brazos extendidos.',
        fortaleza: 'Brazos sólidos y extendidos en el bloqueo.',
      ),
      MedidaDef(
        'rodilla_aterrizaje', 'Aterrizaje controlado en bloqueo', 'fase_4', [110, 150], 35, 20,
        mensajeBajo: 'Evita flexionar de más al caer cerca de la red.',
        mensajeAlto: 'Amortigua la caída para volver rápido al juego.',
        porQue: 'Caer en equilibrio previene invasiones y lesiones.',
        ejercicio: 'Aterrizajes verticales en dos pies con control.',
        fortaleza: 'Caída equilibrada y segura.',
      ),
    ],
  );

  static const StandardTecnica pase = StandardTecnica(
    id: 'pase',
    pesoMinimo: 50,
    medidas: [
      MedidaDef(
        'rodilla_impulso', 'Flexión inicial en voleo', 'fase_1', [115, 145], 35, 25,
        mensajeBajo: 'No te agaches en exceso para el pase de dedos.',
        mensajeAlto: 'Flexiona ligeramente las rodillas para impulsar el pase.',
        porQue: 'El voleo nace desde las piernas hacia las manos.',
        ejercicio: 'Toques de dedos continuos contra pared.',
        fortaleza: 'Buena coordinación desde las piernas.',
      ),
      MedidaDef(
        'codo_armado', 'Ángulo de codos en recepción alta', 'fase_2', [85, 120], 35, 25,
        mensajeBajo: 'Separa ligeramente las manos frente a la frente.',
        mensajeAlto: 'Flexiona los codos para amortiguar el balón arriba.',
        porQue: 'Flexionar los codos permite un toque limpio sin retención.',
        ejercicio: 'Atrapadas y salidas rápidas en triángulo sobre la frente.',
        fortaleza: 'Posición limpia de codos sobre la frente.',
      ),
      MedidaDef(
        'codo_contacto', 'Extensión de codos al proyectar', 'fase_3', [145, 175], 35, 30,
        mensajeBajo: 'Extiende más los brazos al finalizar el voleo.',
        mensajeAlto: 'Controla el empuje final sin rigidez.',
        porQue: 'La extensión simétrica dirige el balón con precisión.',
        ejercicio: 'Pases altos a zona 4 y zona 2 (3x12).',
        fortaleza: 'Extensión limpia y precisa en el voleo.',
      ),
      MedidaDef(
        'tronco_contacto', 'Alineación del tronco en voleo', 'fase_4', [0, 20], 25, 20,
        mensajeBajo: 'Tronco bien alineado.',
        mensajeAlto: 'Mantén el tronco más erguido al colocar el balón.',
        porQue: 'Un tronco vertical oculta la dirección del pase.',
        ejercicio: 'Colocación estática manteniendo espalda neutra.',
        fortaleza: 'Postura vertical y equilibrada en el pase.',
      ),
    ],
  );
}
