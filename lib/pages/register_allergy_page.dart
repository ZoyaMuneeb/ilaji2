import 'package:flutter/material.dart';
import '../supabase.dart';
import 'ocr_scanner_page.dart';
import 'confirm_allergy_page.dart';

class RegisterAllergyPage extends StatefulWidget {
  const RegisterAllergyPage({Key? key}) : super(key: key);

  @override
  State<RegisterAllergyPage> createState() => _RegisterAllergyPageState();
}

class _RegisterAllergyPageState extends State<RegisterAllergyPage> {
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
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ConfirmAllergyPage(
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
      await _searchMedicine(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF4C9A84);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 48, bottom: 24),
            decoration: const BoxDecoration(
              color: primaryGreen,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
            ),
            child: const Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 50, color: Colors.grey),
                ),
                SizedBox(height: 16),
                Text(
                  "Register Allergies",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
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
          const SizedBox(height: 24),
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
            ),
        ],
      ),
    );
  }
}
