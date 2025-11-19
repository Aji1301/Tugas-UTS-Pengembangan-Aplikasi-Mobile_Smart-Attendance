import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
// BENAR (tanpa garis bawah '_')
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:permission_handler/permission_handler.dart';

// PERUBAHAN: Path impor telah diperbarui
import 'package:presensi_1/utils/camera_utils.dart';
import 'package:presensi_1/app/main_page.dart';

// Enum untuk mengelola status UI
enum VerificationStatus {
  idle,
  processing,
  success,
  failed,
}

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  VerificationStatus _status = VerificationStatus.idle;
  CameraController? _cameraController;
  FaceDetector? _faceDetector;
  Timer? _failTimer;
  bool _isCameraInitialized = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    final options = FaceDetectorOptions(
      enableContours: true,
      enableLandmarks: true,
    );
    _faceDetector = FaceDetector(options: options);
  }

  @override
  void dispose() {
    _failTimer?.cancel();
    _cameraController?.stopImageStream();
    _cameraController?.dispose();
    _faceDetector?.close();
    super.dispose();
  }

  Future<void> _startVerification() async {
    var status = await Permission.camera.request();
    if (status.isGranted) {
      setState(() {
        _status = VerificationStatus.processing;
      });
      await _initializeCamera();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Izin kamera ditolak')),
      );
    }
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await _cameraController!.initialize();
    setState(() {
      _isCameraInitialized = true;
    });

    _cameraController!.startImageStream(_processCameraImage);
    _failTimer = Timer(const Duration(seconds: 15), _onVerificationFailed);
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (_isProcessing || !mounted) return;
    _isProcessing = true;

    try {
      final inputImage =
          CameraUtils.convertCameraImageToInputImage(image, _cameraController!.description.sensorOrientation);

      if (_faceDetector != null && inputImage != null) {
        final faces = await _faceDetector!.processImage(inputImage);
        if (faces.isNotEmpty) {
          _onVerificationSuccess();
        }
      }
    } catch (e) {
      print("Error memproses gambar: $e");
    }

    _isProcessing = false;
  }

  void _onVerificationSuccess() {
    if (_status == VerificationStatus.processing) {
      _failTimer?.cancel();
      _cameraController?.stopImageStream();

      setState(() {
        _status = VerificationStatus.success;
      });

      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            // Navigasi ke MainPage (wadah)
            MaterialPageRoute(builder: (context) => const MainPage()),
          );
        }
      });
    }
  }

  void _onVerificationFailed() {
    if (_status == VerificationStatus.processing) {
      _cameraController?.stopImageStream();

      setState(() {
        _status = VerificationStatus.failed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Verifikasi Wajah', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: _buildMainCard(),
            ),
          ),
          _buildTipsCard(),
        ],
      ),
    );
  }

  Widget _buildMainCard() {
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildDisplayArea(),
            _buildStatusArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildDisplayArea() {
    if (_status == VerificationStatus.processing) {
      return AspectRatio(
        aspectRatio: 9 / 11,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(15),
          ),
          child: _isCameraInitialized && _cameraController != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: CameraPreview(_cameraController!),
                )
              : const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
        ),
      );
    }
    
    return AspectRatio(
      aspectRatio: 9 / 11,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.camera_alt_outlined, color: Colors.white, size: 80),
              SizedBox(height: 16),
              Text('Posisikan Wajah Anda',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 4),
              Text('Pastikan wajah terlihat jelas',
                  style: TextStyle(color: Colors.white70, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusArea() {
    switch (_status) {
      case VerificationStatus.idle:
        return SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _startVerification,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Melalui Verifikasi Wajah', style: TextStyle(fontSize: 16)),
          ),
        );
      case VerificationStatus.success:
        return Column(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 70),
            SizedBox(height: 16),
            Text('Verifikasi Berhasil', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        );
      case VerificationStatus.failed:
        return Column(
          children: [
            Icon(Icons.cancel, color: Colors.red, size: 70),
            SizedBox(height: 16),
            Text('Verifikasi Gagal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        );
      case VerificationStatus.processing:
        return Text(
          'Mendeteksi wajah...',
          style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
        );
    }
  }

  Widget _buildTipsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20.0),
      margin: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tips Verifikasi Wajah:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue.shade800),
          ),
          SizedBox(height: 12),
          _buildTipItem('Pastikan pencerahan cukup terang'),
          _buildTipItem('Posisikan wajah di Tengah frame'),
          _buildTipItem('Jangan gunakan masker atau kacamata'),
          _buildTipItem('Tatap langsung ke kamera'),
        ],
      ),
    );
  }

  Widget _buildTipItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        children: [
          Text('· ', style: TextStyle(color: Colors.grey.shade600)),
          Expanded(child: Text(text, style: TextStyle(color: Colors.grey.shade600))),
        ],
      ),
    );
  }
}