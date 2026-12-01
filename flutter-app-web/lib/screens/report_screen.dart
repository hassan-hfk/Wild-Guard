import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:universal_html/html.dart' as html;
import 'dart:io';
import 'dart:convert';


class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  List<List<String>> _reportData = [];
  bool _isLoading = false;

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _generateReport() async {
    if (_startDate == null || _endDate == null) return;

    setState(() => _isLoading = true);

    final start = _startDate!;
    final end = _endDate!.add(const Duration(days: 1));

    final querySnapshot = await FirebaseFirestore.instance
        .collection('detections')
        .get();

    final rows = <List<String>>[];
    rows.add(['Animal Name', 'Date', 'Time', 'Location Name', 'Latitude', 'Longitude']);

    for (final doc in querySnapshot.docs) {
      final data = doc.data();

      if (!data.containsKey('timestamp') || !data.containsKey('animal')) continue;

      try {
        final timestampStr = data['timestamp'] as String;
        final timestamp = DateTime.tryParse(timestampStr);

        if (timestamp == null || timestamp.isBefore(start) || timestamp.isAfter(end)) {
          continue;
        }

        final name = data['animal'] ?? 'Unknown';
        final date = DateFormat.yMMMd().format(timestamp);
        final time = DateFormat.jm().format(timestamp);

        final locationName = data['location_name'] ?? 'Unknown';
        final latitude = data['latitude']?.toString() ?? 'N/A';
        final longitude = data['longitude']?.toString() ?? 'N/A';

        rows.add([name, date, time, locationName, latitude, longitude]);

      } catch (e) {
        print('Invalid timestamp format in document: ${doc.id}');
      }
    }

    setState(() {
      _reportData = rows;
      _isLoading = false;
    });
  }

  Future<void> _exportCSV() async {
    final csv = const ListToCsvConverter().convert(_reportData);

    if (kIsWeb) {
      // Web: Use browser download
      final bytes = utf8.encode(csv);
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute("download", "animal_report.csv")
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      try {
        final dir = await getTemporaryDirectory();
        final path = '${dir.path}/animal_report.csv';
        final file = File(path);
        await file.writeAsString(csv);
        await Share.shareXFiles([XFile(path)], text: 'WildGuard Animal Report');
      } catch (e) {
        print("CSV export error: $e");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to export CSV')),
          );
        }
      }
    }
  }

  Widget _buildDatePicker(String label, DateTime? date, bool isStart) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white)),
        const SizedBox(height: 5),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
          onPressed: () => _selectDate(context, isStart),
          child: Text(
            date != null ? DateFormat.yMMMd().format(date) : 'Select Date',
            style: const TextStyle(color: Colors.black),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF9A5525),
      appBar: AppBar(
        title: const Text('Reports'),
        backgroundColor: const Color(0xFF9A5525),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDatePicker("Start Date", _startDate, true),
                _buildDatePicker("End Date", _endDate, false),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _generateReport,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
              child: const Text("Generate Report"),
            ),
            const SizedBox(height: 20),
            _isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : _reportData.length <= 1
                    ? const Text('No Data Found', style: TextStyle(color: Colors.white))
                    : Expanded(
                        child: Column(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.vertical,
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: DataTable(
                                    columns: _reportData.first
                                        .map((e) => DataColumn(
                                              label: Text(e, style: const TextStyle(color: Colors.white)),
                                            ))
                                        .toList(),
                                    rows: _reportData
                                        .skip(1)
                                        .map((e) => DataRow(
                                              cells: e
                                                  .map((cell) => DataCell(
                                                      Text(cell, style: const TextStyle(color: Colors.white))))
                                                  .toList(),
                                            ))
                                        .toList(),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton.icon(
                              onPressed: _exportCSV,
                              icon: const Icon(Icons.share, color: Colors.black),
                              label: const Text("Export CSV", style: TextStyle(color: Colors.black)),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
                            ),
                          ],
                        ),
                      ),
          ],
        ),
      ),
    );
  }
}
