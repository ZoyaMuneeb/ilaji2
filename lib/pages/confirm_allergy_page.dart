import 'package:flutter/material.dart';
import '../supabase.dart';

class ConfirmAllergyPage extends StatefulWidget {
  final Map<String, dynamic> medData;
  final String selectedBrand;

  const ConfirmAllergyPage({
    Key? key,
    required this.medData,
    required this.selectedBrand,
  }) : super(key: key);

  @override
  State<ConfirmAllergyPage> createState() => _ConfirmAllergyPageState();
}

class _ConfirmAllergyPageState extends State<ConfirmAllergyPage> {
  double severity = 2;
  final TextEditingController _reactionController = TextEditingController();
  bool _saving = false;

  Future<void> _saveAllergy() async {
    final userId = supabase.auth.currentUser?.id;

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User not logged in")),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      await supabase.from('user_allergies').insert({
        'user_id': userId,
        'medicine_name': widget.selectedBrand,
        'severity_level': severity.round(),
        'reaction': _reactionController.text.trim(),
      });

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Allergy set"),
          content: const Text("You will now be notified if a new medication has a similar component to this medication or possible allergy interaction."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop(); // Back to Register page
                Navigator.of(context).pop(); // Back to Profile
              },
              child: const Text("Done"),
            )
          ],
        ),
      );
    } catch (e) {
      print("Error inserting allergy: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to save allergy")),
      );
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF4C9A84);
    final brand = widget.selectedBrand;
    final pharma = widget.medData['pharm_name'] ?? '';
    final indication = widget.medData['indication'] ?? '';
    final cleanName = brand.replaceAll(' ', '');
    final imagePath = 'assets/images/${cleanName[0].toUpperCase()}${cleanName.substring(1)}.png';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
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
                    "Register allergies",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            Text("$brand ($pharma)", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                imagePath,
                width: 160,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.medication, size: 60),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                indication,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.black87),
              ),
            ),

            const Text("Level of severity:"),
            Slider(
              value: severity,
              min: 1,
              max: 5,
              divisions: 4,
              label: severity.round().toString(),
              activeColor: Colors.redAccent,
              onChanged: (value) => setState(() => severity = value),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: TextField(
                controller: _reactionController,
                decoration: const InputDecoration(
                  hintText: "Allergy reaction (e.g. rash, hives)",
                  border: OutlineInputBorder(),
                ),
              ),
            ),

            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _saving ? null : _saveAllergy,
                  child: _saving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Add medication", style: TextStyle(color: Colors.white)),
                ),
              ),
            ),

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Wrong medication? Scan again", style: TextStyle(decoration: TextDecoration.underline)),
            ),
          ],
        ),
      ),
    );
  }
}
