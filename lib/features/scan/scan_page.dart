import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:permission_handler/permission_handler.dart';

// Ganti 'presensi_1' dengan nama proyek Anda
import 'package:presensi_1/utils/camera_utils.dart';
// Impor halaman baru yang kita buat
import 'scan_failed_page.dart'; 

// Enum untuk mengelola pilihan absen
enum AbsenType { masuk, keluar }

// Enum untuk mengelola status UI
enum ScanStatus { idle, processing, success, failed }

class ScanPage extends StatefulWidget {
  // 1. TAMBAHKAN INI: Menerima fungsi dari main_page
  final Function(int) onMenuTap;

  // 2. TAMBAHKAN INI: Perbarui constructor
  const ScanPage({super.key, required this.onMenuTap});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  AbsenType _selectedType = AbsenType.masuk;
  ScanStatus _status = ScanStatus.idle;
  String _scanMessage = "";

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

  Future<void> _startScan() async {
    var status = await Permission.camera.request();
    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Izin kamera ditolak')),
      );
      return;
    }

    setState(() {
      _status = ScanStatus.processing;
    });

    await _initializeCamera();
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
    _failTimer = Timer(const Duration(seconds: 15), () => _onScanFailed('Wajah tidak terdeteksi.'));
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (_isProcessing || !mounted) return;
    _isProcessing = true;

    try {
      final inputImage = CameraUtils.convertCameraImageToInputImage(
          image, _cameraController!.description.sensorOrientation);

      if (_faceDetector != null && inputImage != null) {
        final faces = await _faceDetector!.processImage(inputImage);
        
        if (faces.isNotEmpty) {
          final message = _selectedType == AbsenType.masuk
              ? 'Absen Masuk Berhasil'
              : 'Absen Keluar Berhasil';
          _onScanSuccess(message);
        }
      }
    } catch (e) {
      print("Error memproses gambar: $e");
      _onScanFailed('Terjadi error saat pemrosesan.');
    }

    _isProcessing = false;
  }

  void _onScanSuccess(String message) {
    if (_status == ScanStatus.processing) {
      _failTimer?.cancel();
      _cameraController?.stopImageStream();

      setState(() {
        _status = ScanStatus.success;
        _scanMessage = message;
      });

      // TODO: Anda mungkin ingin membuat ScanSuccessPage di sini
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _status = ScanStatus.idle;
          });
        }
      });
    }
  }

  // 3. PERBARUI FUNGSI _onScanFailed
  void _onScanFailed(String message) {
    if (_status == ScanStatus.processing) {
      _cameraController?.stopImageStream();
      _failTimer?.cancel(); // Hentikan timer juga

      // Navigasi ke halaman gagal
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ScanFailedPage(
            absenType: _selectedType,
            onMenuTap: widget.onMenuTap, // Teruskan fungsi onMenuTap
          ),
        ),
      ).then((_) {
        // Kode ini akan berjalan saat halaman 'ScanFailedPage' ditutup (pop)
        // (misalnya saat menekan "Scan Lagi" atau "Kembali")
        // Kita atur ulang status halaman ini ke idle.
        if (mounted) {
          setState(() {
            _status = ScanStatus.idle;
          });
        }
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Scan', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              _buildMainContent(),
              const SizedBox(height: 20),
              if (_status == ScanStatus.idle) _buildTipsCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent() {
    switch (_status) {
      case ScanStatus.processing:
        return _buildProcessingUI();
      case ScanStatus.success:
        return _buildStatusUI(Icons.check_circle, Colors.green, _scanMessage);
      case ScanStatus.failed:
        // Kita tidak lagi menangani 'failed' di sini
        // karena kita pindah halaman.
        // Tapi kita biarkan ini sebagai fallback
        return _buildStatusUI(Icons.cancel, Colors.red, _scanMessage);
      case ScanStatus.idle:
        return _buildIdleUI();
    }
  }

  // Tampilan saat IDLE
  Widget _buildIdleUI() {
    final themeColor = (_selectedType == AbsenType.masuk) ? Colors.blue : Colors.red;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Jenis Absensi',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildAbsenTypeCard(
                type: AbsenType.masuk,
                icon: Icons.arrow_forward,
                text: 'Masuk',
                color: Colors.blue,
                isSelected: _selectedType == AbsenType.masuk,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildAbsenTypeCard(
                type: AbsenType.keluar,
                icon: Icons.arrow_back,
                text: 'Keluar',
                color: Colors.red,
                isSelected: _selectedType == AbsenType.keluar,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          height: 350,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade800, width: 2),
          ),
          child: const Center(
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
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _startScan,
            style: ElevatedButton.styleFrom(
              backgroundColor: themeColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
            ),
            child: const Text(
              'Melalui Scan Wajah',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  // Kartu Pilihan Tipe Absen
  Widget _buildAbsenTypeCard({
    required AbsenType type,
    required IconData icon,
    required String text,
    required Color color,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedType = type;
        });
      },
      borderRadius: BorderRadius.circular(15.0),
      child: Card(
        elevation: isSelected ? 4 : 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.0),
          side: BorderSide(
            color: isSelected ? color : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20.0),
          child: Column(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: isSelected ? color.withOpacity(0.1) : Colors.grey.shade100,
                child: Icon(
                  icon,
                  color: isSelected ? color : Colors.grey.shade400,
                  size: 28,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                text,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? color : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Tampilan saat PROCESSING
  Widget _buildProcessingUI() {
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 9 / 11,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(20),
            ),
            child: _isCameraInitialized && _cameraController != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: CameraPreview(_cameraController!),
                  )
                : const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Mendeteksi wajah...',
          style: TextStyle(fontSize: 18, color: Colors.grey.shade700),
        ),
      ],
    );
  }

  // Tampilan saat SUKSES (masih dipakai)
  Widget _buildStatusUI(IconData icon, Color color, String message) {
    return Column(
      children: [
        SizedBox(height: 80),
        Icon(icon, color: color, size: 100),
        const SizedBox(height: 24),
        Text(
          message,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 80),
      ],
    );
  }

  // Kartu Tips
  Widget _buildTipsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tips Scan Wajah:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue.shade800),
          ),
          const SizedBox(height: 12),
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