import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AlertScreen extends StatelessWidget {
  const AlertScreen({super.key});

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp is Timestamp) {
      return DateFormat('yyyy-MM-dd – HH:mm').format(timestamp.toDate());
    } else if (timestamp is String) {
      return DateFormat('yyyy-MM-dd – HH:mm').format(DateTime.parse(timestamp));
    }
    return 'Invalid Date';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset("assets/images/Lion.png", fit: BoxFit.cover),
          ),
          Container(color: Colors.black.withOpacity(0.8)),
          Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                color: const Color(0xFF9A5525),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      "Alerts",
                      style: TextStyle(color: Colors.white, fontSize: 24),
                    ),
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
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return const Center(child: Text("Error loading alerts"));
                    }

                    final alerts = snapshot.data!.docs;
                    if (alerts.isEmpty) {
                      return const Center(child: Text("No alerts available"));
                    }

                    final now = DateTime.now();
                    final recentAlerts = alerts.where((alert) {
                      final timestamp = alert['timestamp'];
                      final alertTime = timestamp is Timestamp
                          ? timestamp.toDate()
                          : DateTime.parse(timestamp as String);
                      return now.difference(alertTime).inMinutes <= 5;
                    }).toList();

                    final olderAlerts = alerts.where((alert) {
                      final timestamp = alert['timestamp'];
                      final alertTime = timestamp is Timestamp
                          ? timestamp.toDate()
                          : DateTime.parse(timestamp as String);
                      return now.difference(alertTime).inMinutes > 5;
                    }).toList();

                    return ListView(
                      children: [
                        if (recentAlerts.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text(
                              "NOW",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          ...recentAlerts.map((alert) => _buildAlertItem(alert)),
                        ],
                        if (olderAlerts.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text(
                              "PREVIOUS",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          ...olderAlerts.map((alert) => _buildAlertItem(alert)),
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
    return ListTile(
      leading: const Icon(Icons.warning, color: Colors.orange),
      title: Text(
        "${data['animal']} detected",
        style: const TextStyle(color: Colors.white),
      ),
      subtitle: Text(
        _formatTimestamp(data['timestamp']),
        style: const TextStyle(color: Colors.white70),
      ),
    );
  }
}