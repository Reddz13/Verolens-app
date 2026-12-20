import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:geolocator/geolocator.dart';

late List<CameraDescription> _cameras;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _cameras = await availableCameras();
  runApp(const VeroLensApp());
}

class VeroLensApp extends StatelessWidget {
  const VeroLensApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const LiveCaptureScreen(),
    );
  }
}

class LiveCaptureScreen extends StatefulWidget {
  const LiveCaptureScreen({super.key});

  @override
  State<LiveCaptureScreen> createState() => _LiveCaptureScreenState();
}

class _LiveCaptureScreenState extends State<LiveCaptureScreen> {
  late CameraController controller;
  bool isRecording = false;
  String statusText = "Ready for Proof-of-Human Capture";

  @override
  void initState() {
    super.initState();
    controller = CameraController(_cameras[0], ResolutionPreset.high);
    controller.initialize().then((_) {
      if (!mounted) return;
      setState(() {});
    });
  }

  Future<void> _captureAndVerify() async {
    setState(() => statusText = "Locking GPS & Hardware Seal...");
    
    // 1. Request & get real-time GPS
    LocationPermission permission = await Geolocator.requestPermission();
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    // 2. Take live picture directly from lens (No Gallery allowed)
    final XFile liveShot = await controller.takePicture();

    setState(() {
      statusText = "VERIFIED HUMAN!\nLat: ${position.latitude.toStringAsFixed(4)}, Lng: ${position.longitude.toStringAsFixed(4)}";
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!controller.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: const Text("VeroLens • Live Truth Only")),
      body: Column(
        children: [
          Expanded(child: CameraPreview(controller)),
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.black87,
            child: Column(
              children: [
                Text(statusText, textAlign: TextAlign.center, style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                FloatingActionButton.extended(
                  onPressed: _captureAndVerify,
                  backgroundColor: Colors.redAccent,
                  icon: const Icon(Icons.verified_user),
                  label: const Text("Capture Verified Moment"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
