// home_page.dart
import 'package:flutter/material.dart';
import 'ocr_scanner_page.dart';
import '../med_info.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<String> recentScans = [];

  @override
  void initState() {
    super.initState();
    loadRecentScans();
  }

  Future<void> loadRecentScans() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList('recent_scans') ?? [];
    setState(() => recentScans = stored);
  }

  Future<void> addToRecent(String scannedText) async {
    final prefs = await SharedPreferences.getInstance();
    recentScans.insert(0, scannedText);
    if (recentScans.length > 10) recentScans = recentScans.sublist(0, 10);
    await prefs.setStringList('recent_scans', recentScans);
    setState(() {});
  }

  void openScanner() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OCRScannerPage()),
    );
    if (result != null && result is String) {
      await addToRecent(result);
    }
  }

  void openProfile() {
    Navigator.pushNamed(context, '/profile');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          children: [
            // Top bar with icons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.settings, color: Color(0xFF4C9A84)),
                    onPressed: () {},
                  ),
                  Image.asset('assets/images/logo_ilaji.png', height: 60),
                  GestureDetector(
                    onTap: openProfile,
                    child: const Icon(Icons.person, color: Color(0xFF4C9A84)),
                  ),
                ],
              ),
            ),

            const Center(
              child: Text(
                "My Medications",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4C9A84),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Scan button
            Center(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.camera_alt),
                label: const Text("Scan a medication"),
                onPressed: openScanner,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4C9A84),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Recent section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Recent",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal),
                  ),
                  const SizedBox(height: 10),
                  if (recentScans.isEmpty)
                    const Text("No recent scans yet."),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: recentScans
                        .map((text) => GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MedPage(medName: text),
                        ),
                      ),
                      child: SizedBox(
                        width: 140,
                        child: Column(
                          children: [
                            Container(
                              height: 100,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                color: Colors.grey.shade100,
                                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                              ),
                              child: const Center(child: Icon(Icons.medication, size: 60, color: Colors.teal)),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              text.split("\n").first,
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4C9A84)),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ))
                        .toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Help section
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text("Need more help?", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 6),
                  Text("Contact a 24/7 pharmacist below."),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.video_call, color: Colors.teal),
                      SizedBox(width: 8),
                      Text("Voice/Video call")
                    ],
                  ),
                  SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.chat_bubble_outline, color: Colors.teal),
                      SizedBox(width: 8),
                      Text("Chat box")
                    ],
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
