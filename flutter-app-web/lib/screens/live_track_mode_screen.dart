import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'button_state_provider.dart';

class LiveTrackModeScreen extends StatefulWidget {
  const LiveTrackModeScreen({super.key});

  @override
  State<LiveTrackModeScreen> createState() => _LiveTrackModeScreenState();
}

class _LiveTrackModeScreenState extends State<LiveTrackModeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Ensure Camera mode is OFF on app start
    final provider = Provider.of<ButtonStateProvider>(context, listen: false);
    provider.setCamera(false);

    FirebaseFirestore.instance.collection('commands').doc('mode').set({
      'trigger': '',
      'timestamp': Timestamp.now(),
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _turnOffAllModes(); // extra precaution on widget disposal
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached || state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      _turnOffAllModes();
    }
  }

  Future<void> _turnOffAllModes() async {
    final provider = Provider.of<ButtonStateProvider>(context, listen: false);
    provider.setCamera(false);

    await FirebaseFirestore.instance.collection('commands').doc('mode').set({
      'trigger': '',
      'timestamp': Timestamp.now(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Tracking Mode'),
        backgroundColor: const Color(0xFF9A5525),
        foregroundColor: Colors.white,
      ),
      body: Consumer<ButtonStateProvider>(
        builder: (context, provider, _) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  margin: const EdgeInsets.only(bottom: 40),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white30, width: 1),
                  ),
                  child: Column(
                    children: [
                      const Text('CURRENTLY ACTIVE:', style: TextStyle(color: Colors.white70, fontSize: 16)),
                      const SizedBox(height: 10),
                      Text(
                        provider.isCameraOn ? 'CAMERA MODE' : 'NO ACTIVE MODE',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: provider.isCameraOn ? Colors.amber : Colors.white54,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildModeButton(
                  context: context,
                  mode: 'camera',
                  icon: Icons.camera_alt,
                  isActive: provider.isCameraOn,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildModeButton({
    required BuildContext context,
    required String mode,
    required IconData icon,
    required bool isActive,
  }) {
    return SizedBox(
      width: 200,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isActive ? Colors.amber[700] : Colors.grey[800],
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: isActive ? 8 : 2,
        ),
        onPressed: () => _toggleMode(context, mode, !isActive),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Text(mode.toUpperCase(), style: const TextStyle(fontSize: 18, color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleMode(BuildContext context, String mode, bool newValue) async {
    final provider = Provider.of<ButtonStateProvider>(context, listen: false);

    try {
      await FirebaseFirestore.instance.collection('commands').doc('mode').set({
        'trigger': newValue ? mode : '',
        'timestamp': Timestamp.now(),
      });

      provider.setCamera(newValue); // Only Camera mode exists now
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update mode: ${e.toString()}')),
      );
    }
  }
}