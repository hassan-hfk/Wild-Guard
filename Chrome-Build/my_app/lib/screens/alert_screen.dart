import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart'; // to access navigatorKey

class AlertScreen extends StatefulWidget {
  const AlertScreen({super.key});

  @override
  State<AlertScreen> createState() => _AlertScreenState();
}

class _AlertScreenState extends State<AlertScreen> {
  final Set<String> _shownAlertIds = {};

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp is Timestamp) {
      return DateFormat('yyyy-MM-dd – HH:mm').format(timestamp.toDate());
    } else if (timestamp is String) {
      return DateFormat('yyyy-MM-dd – HH:mm').format(DateTime.parse(timestamp));
    }
    return 'Invalid Date';
  }

  void _showAlertDialog(Map<String, dynamic> data) {
    final animal = data['animal'] ?? 'Unknown animal';
    final locationName = data['location_name'] ?? 'unknown location';
    final timestamp = data['timestamp'];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("⚠️ Wildlife Alert"),
          content: Text(
              "$animal detected at $locationName on ${_formatTimestamp(timestamp)}"),
          actions: [
            TextButton(
              child: const Text("OK"),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
              child: Image.asset("assets/images/Lion.png", fit: BoxFit.cover)),
          Container(color: Colors.black.withOpacity(0.8)),
          Column(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                color: const Color(0xFF9A5525),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text("Alerts",
                        style: TextStyle(color: Colors.white, fontSize: 24)),
                  ],
                ),
              ),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('detections')
                      .orderBy('timestamp', descending: true)
                      .limit(100)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final docs = snapshot.data!.docs;
                    final now = DateTime.now();

                    final recentAlerts = <QueryDocumentSnapshot>[];
                    final olderAlerts = <QueryDocumentSnapshot>[];

                    for (var doc in docs) {
                      final id = doc.id;
                      final data = doc.data() as Map<String, dynamic>;
                      final timestamp = data['timestamp'];
                      final alertTime = timestamp is Timestamp
                          ? timestamp.toDate()
                          : DateTime.tryParse(timestamp.toString()) ?? now;

                      final isRecent =
                          now.difference(alertTime).inMinutes <= 5;

                      if (!_shownAlertIds.contains(id) && isRecent) {
                        _shownAlertIds.add(id);
                        Future.delayed(
                            Duration.zero, () => _showAlertDialog(data));
                      }

                      if (isRecent) {
                        recentAlerts.add(doc);
                      } else {
                        olderAlerts.add(doc);
                      }
                    }

                    return ListView(
                      children: [
                        if (recentAlerts.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text("NOW",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold)),
                          ),
                          ...recentAlerts.map(_buildAlertItem),
                        ],
                        if (olderAlerts.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text("PREVIOUS",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold)),
                          ),
                          ...olderAlerts.map(_buildAlertItem),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAlertItem(QueryDocumentSnapshot alert) {
    final data = alert.data() as Map<String, dynamic>;
    final animal = data['animal'] ?? 'Unknown animal';
    final locationName = data['location_name'] ?? 'unknown location';
    final timestamp = data['timestamp'];

    return ListTile(
      leading: const Icon(Icons.warning, color: Colors.orange),
      title: Text("$animal detected at $locationName",
          style: const TextStyle(color: Colors.white)),
      subtitle: Text(_formatTimestamp(timestamp),
          style: const TextStyle(color: Colors.white70)),
    );
  }
}

class AlertService {
  static final AlertService _instance = AlertService._internal();
  factory AlertService() => _instance;
  AlertService._internal();

  bool _initialized = false;

  void initialize() async {
    if (_initialized) return;
    _initialized = true;

    final prefs = await SharedPreferences.getInstance();
    String? lastShownAlertId = prefs.getString('last_shown_alert_id');

    FirebaseFirestore.instance
        .collection('detections')
        .orderBy('timestamp', descending: true)
        .limit(1)
        .snapshots()
        .listen((snapshot) async {
      if (snapshot.docs.isNotEmpty) {
        final latest = snapshot.docs.first;
        final alertId = latest.id;

        if (alertId == lastShownAlertId) {
          return; // Already shown, skip
        }

        final alertData = latest.data();
        if (alertData != null && navigatorKey.currentContext != null) {
          final currentRoute = ModalRoute.of(navigatorKey.currentContext!)?.settings.name;
          const blockedRoutes = ['/login', '/signup', '/forgot'];

          if (blockedRoutes.contains(currentRoute)) return; // Skip alert
          final animal = alertData['animal'] ?? 'Unknown animal';
          final locationName = alertData['location_name'] ?? 'unknown location';

          showDialog(
            context: navigatorKey.currentContext!,
            builder: (ctx) => AlertDialog(
              title: const Text("Wildlife Alert"),
              content: Text("A $animal was spotted near $locationName."),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text("Dismiss"),
                ),
              ],
            ),
          );

          await prefs.setString('last_shown_alert_id', alertId);
        }
      }
    });
  }
}
