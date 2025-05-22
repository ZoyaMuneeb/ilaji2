import 'package:flutter/material.dart';
import 'package:supabase/supabase.dart';
import '../ocr_scanner_page.dart';
import 'confirm_medication_page.dart';

// Your direct SupabaseClient setup
final supabase = SupabaseClient(
  'https://rotfxfkenueckwaemhvw.supabase.co',
  'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJvdGZ4ZmtlbnVlY2t3YWVtaHZ3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc0MDE3MDQsImV4cCI6MjA2Mjk3NzcwNH0.4M4xgbYKE_3Im6BQLiSnrLtjgCnqEVie9T0xgbZRLdc',
);

class RegisterMedicationPage extends StatefulWidget {
  const RegisterMedicationPage({Key? key}) : super(key: key);

  @override
  State<RegisterMedicationPage> createState() => _RegisterMedicationPageState();
}

class _RegisterMedicationPageState extends State<RegisterMedicationPage> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;

  Future<void> _searchMedicine(String query) async {
    setState(() => _isLoading = true);

    try {
      final result = await supabase
          .from('medicine')
          .select()
          .or('pharm_name.ilike.%$query%,brand_names.ilike.%$query%')
          .limit(1);

      if (result.isNotEmpty) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ConfirmMedicationPage(
              medData: result.first,
              selectedBrand: query,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No matching medicine found')),
        );
      }
    } catch (e) {
      print("Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error searching medicine")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _navigateToOCR() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OCRScannerPage()),
    );

    if (result != null && result is String) {
      _controller.text = result;
      _searchMedicine(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF4C9A84);

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(color: Colors.black),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            height: 120,
            decoration: const BoxDecoration(
              color: primaryGreen,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
            ),
            child: const Center(
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 50, color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text("My profile", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          const Text("Register medications:", style: TextStyle(fontSize: 16)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: TextField(
              controller: _controller,
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                hintText: "Insert medications here",
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => _searchMedicine(_controller.text.trim()),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const Text("Or", style: TextStyle(fontSize: 16)),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _navigateToOCR,
            child: Container(
              height: 180,
              width: 180,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.camera_alt, color: Colors.white, size: 60),
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.only(top: 20),
              child: CircularProgressIndicator(),
            )
        ],
      ),
    );
  }
}
