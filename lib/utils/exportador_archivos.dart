import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

/// Utilidades de bajo nivel para compartir/guardar archivos exportados
/// (PDF, CSV y JSON) en móvil, escritorio y web.
class ExportadorArchivos {
  /// Comparte o descarga un PDF mediante `printing`.
  static Future<void> compartirPdf(Uint8List bytes, String filename) async {
    await Printing.sharePdf(bytes: bytes, filename: filename);
  }

  /// Comparte un archivo de texto (CSV o JSON) con UTF-8 BOM opcional.
  static Future<void> compartirTexto({
    required String contenido,
    required String filename,
    required String mimeType,
    bool conBom = false,
  }) async {
    final text = conBom ? '\uFEFF$contenido' : contenido;
    final bytes = Uint8List.fromList(utf8.encode(text));

    if (kIsWeb) {
      final file = XFile.fromData(bytes, name: filename, mimeType: mimeType);
      await SharePlus.instance.share(ShareParams(files: [file]));
      return;
    }

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}$filename');
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path, mimeType: mimeType)]),
    );
  }

  /// Escapa una celda CSV según RFC 4180.
  static String csvCell(dynamic value) {
    final raw = value?.toString() ?? '';
    if (raw.contains(',') ||
        raw.contains('"') ||
        raw.contains('\n') ||
        raw.contains('\r')) {
      return '"${raw.replaceAll('"', '""')}"';
    }
    return raw;
  }

  /// Construye una línea CSV a partir de una lista de valores.
  static String csvRow(List<dynamic> cols) => cols.map(csvCell).join(',');
}
