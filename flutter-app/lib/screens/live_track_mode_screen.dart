import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'button_state_provider.dart';

class LiveTrackModeScreen extends StatelessWidget {
  const LiveTrackModeScreen({super.key});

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
                // Active Mode Display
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
                      const Text(
                        'CURRENTLY ACTIVE:',
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        provider.isCameraOn
                            ? 'CAMERA MODE'
                            : provider.isVoiceOn
                            ? 'VOICE MODE'
                            : 'NO ACTIVE MODE',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color:
                              provider.isCameraOn
                                  ? Colors.amber
                                  : provider.isVoiceOn
                                  ? Colors.lightBlueAccent
                                  : Colors.white54,
                        ),
                      ),
                    ],
                  ),
                ),

                // Mode Buttons
                _buildModeButton(
                  context: context,
                  mode: 'camera',
                  icon: Icons.camera_alt,
                  isActive: provider.isCameraOn,
                ),
                const SizedBox(height: 20),
                _buildModeButton(
                  context: context,
                  mode: 'voice',
                  icon: Icons.mic,
                  isActive: provider.isVoiceOn,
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
          backgroundColor:
              isActive
                  ? (mode == 'camera' ? Colors.amber[700] : Colors.blue[700])
                  : Colors.grey[800],
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: isActive ? 8 : 2,
        ),
        onPressed: () => _toggleMode(context, mode, !isActive),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Text(
              mode.toUpperCase(),
              style: const TextStyle(fontSize: 18, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleMode(
    BuildContext context,
    String mode,
    bool newValue,
  ) async {
    final provider = Provider.of<ButtonStateProvider>(context, listen: false);

    try {
      await FirebaseFirestore.instance.collection('commands').doc('mode').set({
        'trigger': newValue ? mode : '',
        'timestamp': Timestamp.now(),
      });

      if (mode == 'camera') {
        provider.setCamera(newValue);
      } else {
        provider.setVoice(newValue);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update mode: ${e.toString()}')),
      );
    }
  }
}
