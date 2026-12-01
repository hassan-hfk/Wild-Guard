import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'button_state_provider.dart';
import 'alert_screen.dart';
import 'live_track_mode_screen.dart';
import 'passive_track_screen.dart';
import 'animal_profile_screen.dart' as animal; // <-- alias to avoid name conflict
import 'feedback_screen.dart';
import 'report_screen.dart';
import 'profile_screen.dart'; // <-- For top-right profile button
import 'about_us_screen.dart'; // <-- Assuming this exists
import 'camera_screen.dart'; // <-- For Live Track menu option

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isMenuOpen = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(context),
                _buildHeroImage(),
                _buildButtonGrid(context),
              ],
            ),
          ),
          if (isMenuOpen) ...[
            Positioned.fill(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    isMenuOpen = false;
                  });
                },
                child: Container(color: Colors.black.withOpacity(0.5)),
              ),
            ),
            Positioned(
              top: 60,
              left: 20,
              child: Material(
                color: const Color(0xFF9A5525),
                elevation: 5,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 200,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildMenuOption("User Profile", Icons.person, const ProfileScreen()),
                      _buildMenuOption("Live Track", Icons.location_on, const LiveTrackModeScreen()),
                      _buildMenuOption("Alerts", Icons.notifications, const AlertScreen()),
                      _buildMenuOption("Animal Profile", Icons.pets, animal.AnimalProfileScreen()),
                      _buildMenuOption("Reports", Icons.assignment, const ReportScreen()),
                      _buildMenuOption("About Us", Icons.info, const AboutUsScreen()),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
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
          GestureDetector(
            onTap: () {
              setState(() {
                isMenuOpen = !isMenuOpen;
              });
            },
            child: const Icon(Icons.menu, color: Colors.white, size: 30),
          ),
          const Text(
            "Wild Guard",
            style: TextStyle(color: Colors.white, fontSize: 24),
          ),
          IconButton(
            icon: const Icon(Icons.person, color: Colors.white, size: 30),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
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
            _buildMenuButton(context, "Alerts", Icons.notifications, const AlertScreen()),
            _buildMenuButton(context, "Passive Track", Icons.track_changes, const PassiveTrackScreen()),
            _buildLiveTrackButton(context),
            _buildMenuButton(context, "Reports", Icons.assignment, const ReportScreen()),
            _buildMenuButton(context, "Feedback", Icons.thumb_up, FeedbackScreen()),
            _buildMenuButton(context, "Profile", Icons.account_circle, animal.AnimalProfileScreen()),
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
                MaterialPageRoute(builder: (_) => const LiveTrackModeScreen()),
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

  Widget _buildMenuButton(BuildContext context, String label, IconData icon, Widget? screen) {
    return Column(
      children: [
        GestureDetector(
          onTap: screen != null
              ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen))
              : null,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: screen != null ? Colors.white.withOpacity(0.2) : Colors.grey.withOpacity(0.5),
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

  Widget _buildMenuOption(String title, IconData icon, Widget? screen) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      onTap: () {
        setState(() {
          isMenuOpen = false;
        });
        if (screen != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => screen),
          );
        }
      },
    );
  }
}
