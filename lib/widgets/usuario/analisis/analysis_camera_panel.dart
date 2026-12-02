import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../services/pose_engine/pose_geometry.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';
import 'analysis_camera_placeholders.dart';
import 'pose_skeleton_painter.dart';

typedef PoseFrameCallback = void Function(
  List<PosePoint> points,
  Map<String, double?> angles,
  FramingAssessment framing,
);

/// Panel de cámara en vivo con ML Kit Pose Detection, throttle de frames,
/// manejo de permisos y fallback para Web.
class AnalysisCameraPanel extends StatefulWidget {
  final bool cameraOn;
  final PoseFrameCallback onPoseFrame;
  final ValueChanged<String>? onCameraError;

  const AnalysisCameraPanel({
    super.key,
    required this.cameraOn,
    required this.onPoseFrame,
    this.onCameraError,
  });

  @override
  State<AnalysisCameraPanel> createState() => _AnalysisCameraPanelState();
}

class _AnalysisCameraPanelState extends State<AnalysisCameraPanel> {
  static const int _minFrameIntervalMs = 80;

  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  int _cameraIdx = 0;
  PoseDetector? _detector;

  bool _initializing = false;
  bool _permissionDenied = false;
  bool _isProcessing = false;
  DateTime _lastProcessed = DateTime.fromMillisecondsSinceEpoch(0);
  String? _errorMsg;

  List<PosePoint> _livePoints = const [];
  Size _imageSize = const Size(480, 640);
  FramingAssessment _framing = const FramingAssessment(
    status: 'none',
    hint: 'Colócate dentro del marco para iniciar.',
  );

  @override
  void initState() {
    super.initState();
    if (!kIsWeb && widget.cameraOn) _startCamera();
  }

  @override
  void didUpdateWidget(covariant AnalysisCameraPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (kIsWeb) return;
    if (widget.cameraOn && !oldWidget.cameraOn) {
      _startCamera();
    } else if (!widget.cameraOn && oldWidget.cameraOn) {
      _stopCamera();
    }
  }

  @override
  void dispose() {
    _stopCamera(updateState: false);
    super.dispose();
  }

  Future<void> _startCamera() async {
    if (_initializing) return;
    setState(() {
      _initializing = true;
      _permissionDenied = false;
      _errorMsg = null;
    });

    final status = await Permission.camera.request();
    if (!status.isGranted) {
      if (mounted) setState(() { _initializing = false; _permissionDenied = true; });
      return;
    }

    try {
      if (_cameras.isEmpty) _cameras = await availableCameras();
      if (_cameras.isEmpty) throw Exception('No se encontró ninguna cámara disponible.');

      _cameraIdx = _cameraIdx.clamp(0, _cameras.length - 1);
      final desc = _cameras[_cameraIdx];
      final format = Platform.isIOS ? ImageFormatGroup.bgra8888 : ImageFormatGroup.nv21;

      final ctrl = CameraController(
        desc,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: format,
      );
      await ctrl.initialize();

      _detector ??= PoseDetector(
        options: PoseDetectorOptions(
          mode: PoseDetectionMode.stream,
          model: PoseDetectionModel.base,
        ),
      );

      await ctrl.startImageStream(_onCameraImage);
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      setState(() {
        _controller = ctrl;
        _initializing = false;
      });
    } catch (e) {
      final msg = 'No se pudo iniciar la cámara: $e';
      widget.onCameraError?.call(msg);
      if (mounted) setState(() { _initializing = false; _errorMsg = msg; });
    }
  }

  Future<void> _stopCamera({bool updateState = true}) async {
    final ctrl = _controller;
    _controller = null;
    try {
      if (ctrl != null && ctrl.value.isStreamingImages) await ctrl.stopImageStream();
      await ctrl?.dispose();
    } catch (_) {}
    await _detector?.close();
    _detector = null;
    _isProcessing = false;
    if (updateState && mounted) {
      setState(() { _livePoints = const []; _initializing = false; });
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2 || _initializing) return;
    _cameraIdx = (_cameraIdx + 1) % _cameras.length;
    await _stopCamera(updateState: false);
    await _startCamera();
  }

  Future<void> _onCameraImage(CameraImage image) async {
    final now = DateTime.now();
    if (_isProcessing || now.difference(_lastProcessed).inMilliseconds < _minFrameIntervalMs) {
      return;
    }
    final detector = _detector;
    final ctrl = _controller;
    if (detector == null || ctrl == null) return;

    _isProcessing = true;
    _lastProcessed = now;
    try {
      final input = _toInputImage(image, ctrl.description);
      if (input == null) return;
      final poses = await detector.processImage(input);
      final rawSize = Size(image.width.toDouble(), image.height.toDouble());
      final rot = ctrl.description.sensorOrientation;
      final effectiveSize = (rot == 90 || rot == 270) ? Size(rawSize.height, rawSize.width) : rawSize;

      if (poses.isEmpty) {
        const framing = FramingAssessment(
          status: 'none',
          hint: 'No detectamos tu cuerpo. Colócate de frente a la cámara.',
        );
        if (mounted) setState(() { _livePoints = const []; _framing = framing; });
        return;
      }

      final pts = PoseGeometry.normalizePose(poses.first, effectiveSize);
      final angles = PoseGeometry.measureAngles(pts);
      final framing = PoseGeometry.assessFraming(pts);
      if (mounted) setState(() { _livePoints = pts; _imageSize = effectiveSize; _framing = framing; });
      widget.onPoseFrame(pts, angles, framing);
    } catch (_) {
      // Ignora errores transitorios de un frame individual.
    } finally {
      _isProcessing = false;
    }
  }

  InputImage? _toInputImage(CameraImage image, CameraDescription desc) {
    final rotation = InputImageRotationValue.fromRawValue(desc.sensorOrientation);
    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (rotation == null || format == null || image.planes.isEmpty) return null;

    final bytes = image.planes.length == 1
        ? image.planes.first.bytes
        : _concatPlanes(image.planes);

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  Uint8List _concatPlanes(List<Plane> planes) {
    final wb = WriteBuffer();
    for (final p in planes) {
      wb.putUint8List(p.bytes);
    }
    return wb.done().buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: DashColors.cardDark,
        borderRadius: BorderRadius.circular(AppRadii.authCard),
        border: Border.all(color: DashColors.border),
      ),
      child: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (kIsWeb) {
      return const AnalysisCameraInfoBox(
        icon: Icons.devices_other_rounded,
        title: 'Análisis con cámara disponible en móvil',
        subtitle:
            'El análisis nativo con ML Kit requiere la app en Android o iOS. Usa tu teléfono para detectar poses en vivo.',
      );
    }
    if (!widget.cameraOn) return const AnalysisCameraInstructions();
    if (_permissionDenied) {
      return const AnalysisCameraInfoBox(
        icon: Icons.no_photography_rounded,
        title: 'Permiso de cámara requerido',
        subtitle:
            'Activa el permiso de cámara para analizar tus gestos técnicos en tiempo real.',
        actionLabel: 'Abrir ajustes',
        onAction: openAppSettings,
      );
    }
    if (_errorMsg != null) {
      return AnalysisCameraInfoBox(
        icon: Icons.error_outline_rounded,
        title: 'Error al iniciar la cámara',
        subtitle: _errorMsg!,
        actionLabel: 'Reintentar',
        onAction: _startCamera,
      );
    }
    if (_initializing || _controller == null || !_controller!.value.isInitialized) {
      return const SizedBox(
        height: 360,
        child: Center(child: CircularProgressIndicator(color: DashColors.cyan)),
      );
    }

    final isFront = _controller!.description.lensDirection == CameraLensDirection.front;
    final badgeColor = _framing.status == 'ok'
        ? DashColors.green
        : (_framing.status == 'partial' ? DashColors.amber : DashColors.red);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: SizedBox(
        height: 400,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _controller!.value.previewSize?.height ?? 480,
                height: _controller!.value.previewSize?.width ?? 640,
                child: CameraPreview(_controller!),
              ),
            ),
            CustomPaint(
              painter: PoseSkeletonPainter(
                points: _livePoints,
                imageSize: _imageSize,
                isFrontCamera: isFront,
              ),
            ),
            Positioned(
              left: 12,
              right: 56,
              top: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: DashColors.modalOverlay,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  border: Border.all(color: badgeColor),
                ),
                child: Text(
                  _framing.hint,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: DashColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            if (_cameras.length > 1)
              Positioned(
                right: 10,
                top: 10,
                child: IconButton.filled(
                  onPressed: _switchCamera,
                  style: IconButton.styleFrom(
                    backgroundColor: DashColors.modalOverlay,
                    foregroundColor: DashColors.textPrimary,
                  ),
                  icon: const Icon(Icons.cameraswitch_rounded, size: 20),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
