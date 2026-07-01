import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

/// Handles camera permission, initialization, preview, and photo capture.
class CameraCaptureService {
  CameraController? _controller;
  List<CameraDescription> _cameras = <CameraDescription>[];

  CameraController? get controller => _controller;
  bool get isInitialized => _controller?.value.isInitialized ?? false;

  Future<bool> requestPermission() async {
    final status = await Permission.camera.request();
    final granted = status.isGranted;
    debugPrint('NatureHunt: camera permission granted=$granted (status=$status).');
    return granted;
  }

  Future<void> initialize() async {
    _cameras = await availableCameras();
    if (_cameras.isEmpty) {
      throw CameraException(
        'no_camera',
        'No camera was found on this device.',
      );
    }

    final backCamera = _cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
      orElse: () => _cameras.first,
    );

    _controller = CameraController(
      backCamera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    await _controller!.initialize();
    debugPrint('NatureHunt: camera initialized (${backCamera.name}).');
  }

  Future<XFile> capturePhoto() async {
    final activeController = _controller;
    if (activeController == null || !activeController.value.isInitialized) {
      throw CameraException('not_ready', 'Camera is not ready to capture.');
    }

    final photo = await activeController.takePicture();
    debugPrint('NatureHunt: captured photo at ${photo.path}.');
    return photo;
  }

  Future<void> dispose() async {
    await _controller?.dispose();
    _controller = null;
    debugPrint('NatureHunt: camera disposed.');
  }
}
