import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
// BENAR (tanpa garis bawah '_')
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class CameraUtils {
  static InputImage? convertCameraImageToInputImage(CameraImage image, int sensorOrientation) {
    InputImageFormat? format;
    switch (image.format.group) {
      case ImageFormatGroup.yuv420:
        format = InputImageFormat.nv21;
        break;
      case ImageFormatGroup.bgra8888:
        format = InputImageFormat.bgra8888;
        break;
      default:
        return null;
    }

    if (image.planes.isEmpty) return null;

    if (image.format.group == ImageFormatGroup.yuv420) {
      final yPlane = image.planes[0].bytes;
      final uPlane = image.planes[1].bytes;
      final vPlane = image.planes[2].bytes;

      final yuvBytes = WriteBuffer();
      yuvBytes.putUint8List(yPlane);
      yuvBytes.putUint8List(vPlane);
      yuvBytes.putUint8List(uPlane);

      return InputImage.fromBytes(
        bytes: yuvBytes.done().buffer.asUint8List(),
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: _getInputImageRotation(sensorOrientation),
          format: format,
          bytesPerRow: image.planes[0].bytesPerRow,
        ),
      );
    }

    return InputImage.fromBytes(
      bytes: image.planes[0].bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: _getInputImageRotation(sensorOrientation),
        format: format,
        bytesPerRow: image.planes[0].bytesPerRow,
      ),
    );
  }

  static InputImageRotation _getInputImageRotation(int sensorOrientation) {
    switch (sensorOrientation) {
      case 0:
        return InputImageRotation.rotation0deg;
      case 90:
        return InputImageRotation.rotation90deg;
      case 180:
        return InputImageRotation.rotation180deg;
      case 270:
        return InputImageRotation.rotation270deg;
      default:
        return InputImageRotation.rotation0deg;
    }
  }
}