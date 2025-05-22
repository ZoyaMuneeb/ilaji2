import 'package:flutter/material.dart';
import 'package:supabase/supabase.dart';

final supabase = SupabaseClient(
  'https://rotfxfkenueckwaemhvw.supabase.co',
  'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJvdGZ4ZmtlbnVlY2t3YWVtaHZ3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc0MDE3MDQsImV4cCI6MjA2Mjk3NzcwNH0.4M4xgbYKE_3Im6BQLiSnrLtjgCnqEVie9T0xgbZRLdc', // keep this safe in production
);

class InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const InfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 4),
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class BottomTab extends StatelessWidget {
  final String text;
  final bool isActive;

  const BottomTab({required this.text, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          text,
          style: TextStyle(
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            color: isActive ? Colors.green : Colors.grey,
          ),
        ),
        if (isActive)
          Container(
            margin: const EdgeInsets.only(top: 4),
            height: 4,
            width: 40,
            color: Colors.green,
          )
      ],
    );
  }
}

void main() {
  runApp(MedInfoApp());
}

class MedInfoApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: MedPage(medName: 'Astatin'), // dynamic input here
      debugShowCheckedModeBanner: false,
    );
  }
}

class MedPage extends StatefulWidget {
  final String medName;

  const MedPage({super.key, required this.medName});

  @override
  State<MedPage> createState() => _MedPageState();
}

class _MedPageState extends State<MedPage> {
  String pregnancy = '';
  String avoidIf = '';
  String ciDrugs = '';
  String indication = '';
  String category = '';
  String pharmaName = '';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchMedicineData();
  }

  Future<void> fetchMedicineData() async {
    try {
      final response = await supabase
          .from('medicine')
          .select()
          .ilike('brand_names', '%${widget.medName}%') // case-insensitive substring match
          .single();

      setState(() {
        pregnancy = response['pregnancy'] ?? 'No data';
        avoidIf = response['avoid_if'] ?? 'No data';
        ciDrugs = response['CI_drug'] ?? 'No data';
        indication = response['indication'] ?? 'No data';
        category = response['category'] ?? 'No data';
        pharmaName = response['pharm_name'] ?? 'No data';
        loading = false;
      });
    } catch (e) {
      print('Error fetching data: $e');
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green[200],
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(1000000000)),
        ),
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
          children: [
            // Medication image area (static for now)
            Container(
              color: Colors.green[200],
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/zofran_box.png', // You could also fetch this path from Supabase
                      height: 120,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    decoration: BoxDecoration(
                      color: Colors.yellow[700],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      category,
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Medicine title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '${widget.medName} ($pharmaName)',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                indication,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.black87),
              ),
            ),

            // Warning icons from Supabase
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  InfoTile(
                    icon: Icons.pregnant_woman,
                    title: 'Pregnancy',
                    subtitle: pregnancy,
                    color: Colors.pink,
                  ),
                  InfoTile(
                    icon: Icons.warning,
                    title: 'Avoid if',
                    subtitle: avoidIf,
                    color: Colors.orange,
                  ),
                  InfoTile(
                    icon: Icons.medication,
                    title: 'May interact with',
                    subtitle: ciDrugs,
                    color: Colors.red,
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Bottom navigation mock
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey[300]!)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: const [
                  BottomTab(text: 'Overview', isActive: true),
                  BottomTab(text: 'Before taking', isActive: false),
                  BottomTab(text: 'Side effects', isActive: false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
