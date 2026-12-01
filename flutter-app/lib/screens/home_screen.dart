import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'button_state_provider.dart';
import 'alert_screen.dart';
import 'live_track_mode_screen.dart';
import 'passive_track_screen.dart';
import 'animal_profile_screen.dart' as profilescreen; // <-- give alias
// import 'animal_profile_screen.dart'; // <-- keep commented if not needed
import 'feedback_screen.dart';
import 'report_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context),
            _buildHeroImage(),
            _buildButtonGrid(context),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      color: const Color(0xFF9A5525),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Icon(Icons.menu, color: Colors.white, size: 30),
          const Text(
            "Wild Guard",
            style: TextStyle(color: Colors.white, fontSize: 24),
          ),
          IconButton(
            icon: const Icon(Icons.person, color: Colors.white, size: 30),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const profilescreen.ProfileScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroImage() {
    return Stack(
      children: [
        Image.asset(
          "assets/images/Lion.png",
          width: double.infinity,
          height: 250,
          fit: BoxFit.cover,
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 60,
            color: Colors.black.withOpacity(0.7),
            padding: const EdgeInsets.all(8.0),
            child: const Text(
              "When encountering wildlife, remain calm and avoid sudden movements.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildButtonGrid(BuildContext context) {
    return Expanded(
      child: Container(
        color: const Color(0xFF9A5525),
        padding: const EdgeInsets.all(20),
        child: GridView.count(
          crossAxisCount: 3,
          children: [
            _buildMenuButton(
              context,
              "Alerts",
              Icons.notifications,
              const AlertScreen(),
            ),
            _buildMenuButton(
              context,
              "Passive Track",
              Icons.track_changes,
              const PassiveTrackScreen(),
            ),
            _buildLiveTrackButton(context),
            _buildMenuButton(
              context,
              "Reports",
              Icons.assignment,
              const ReportScreen(),
            ),

            _buildMenuButton(
              context,
              "Feedback",
              Icons.thumb_up,
              const FeedbackScreen(),
            ),
            _buildMenuButton(
              context,
              "Profile",
              Icons.account_circle,
              const profilescreen.ProfileScreen(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveTrackButton(BuildContext context) {
    return Consumer<ButtonStateProvider>(
      builder: (context, provider, _) {
        final isActive = provider.isCameraOn || provider.isVoiceOn;
        return Column(
          children: [
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const LiveTrackModeScreen(),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isActive
                      ? Colors.white.withOpacity(0.5)
                      : Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.location_on,
                  size: 40,
                  color: isActive ? Colors.amber : Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              "Live Track",
              style: TextStyle(
                color: isActive ? Colors.amber : Colors.white,
                fontSize: 14,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMenuButton(
    BuildContext context,
    String label,
    IconData icon,
    Widget? screen,
  ) {
    return Column(
      children: [
        GestureDetector(
          onTap: screen != null
              ? () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => screen),
                  )
              : null,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: screen != null
                  ? Colors.white.withOpacity(0.2)
                  : Colors.grey.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 40,
              color: screen != null ? Colors.white : Colors.grey[700],
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(
            color: screen != null ? Colors.white : Colors.grey[700],
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}