import 'package:flutter/material.dart';
import 'package:supabase/supabase.dart';

final supabase = SupabaseClient(
  'https://rotfxfkenueckwaemhvw.supabase.co',
  'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJvdGZ4ZmtlbnVlY2t3YWVtaHZ3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc0MDE3MDQsImV4cCI6MjA2Mjk3NzcwNH0.4M4xgbYKE_3Im6BQLiSnrLtjgCnqEVie9T0xgbZRLdc',
);

class ConfirmMedicationPage extends StatefulWidget {
  final Map<String, dynamic> medData;
  final String selectedBrand;

  const ConfirmMedicationPage({
    Key? key,
    required this.medData,
    required this.selectedBrand,
  }) : super(key: key);

  @override
  State<ConfirmMedicationPage> createState() => _ConfirmMedicationPageState();
}

class _ConfirmMedicationPageState extends State<ConfirmMedicationPage> {
  final TextEditingController _doseController = TextEditingController(text: '25 µg');
  String _frequency = 'Once a day';
  String _timeOfDay = 'Morning (daily)';
  bool _reminderOn = true;
  bool _isSaving = false;

  Future<void> _saveMedication() async {
    final userId = supabase.auth.currentUser?.id;

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User not logged in")),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await supabase.from('user_medications').insert({
        'user_id': userId,
        'medicine_name': widget.selectedBrand,
        'dosage': _doseController.text.trim(),
        'frequency': _frequency,
        'time_of_day': _timeOfDay,
        'reminder': _reminderOn,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Medication added successfully")),
      );

      Navigator.pop(context);
    } catch (e) {
      print("Error inserting medication: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to add medication")),
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF4C9A84);
    final String brandName = widget.selectedBrand;
    final String imagePath = 'assets/images/${brandName.toLowerCase().replaceAll(' ', '')}.jpg';

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(color: Colors.black),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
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
          const SizedBox(height: 20),
          const Text("Register medications:", style: TextStyle(fontSize: 16)),
          const SizedBox(height: 8),
          Text(
            "$brandName (${widget.medData['pharm_name'] ?? ''})",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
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
          const SizedBox(height: 16),
          Text(
            widget.medData['indication'] ?? 'Medication for your condition',
            style: const TextStyle(fontSize: 15, color: Colors.black87),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                _buildInputRow("What is your daily dose?", _doseController),
                const SizedBox(height: 12),
                _buildOptionRow("How many times do you take this a day?", _frequency, () {
                  setState(() {
                    _frequency = _frequency == 'Once a day' ? 'Twice a day' : 'Once a day';
                  });
                }),
                const SizedBox(height: 12),
                _buildOptionRow("What time of day do you take it?", _timeOfDay, () {
                  setState(() {
                    _timeOfDay = _timeOfDay == 'Morning (daily)' ? 'Evening' : 'Morning (daily)';
                  });
                }),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Set reminders?", style: TextStyle(fontSize: 15)),
                    Switch(
                      value: _reminderOn,
                      activeColor: primaryGreen,
                      onChanged: (val) {
                        setState(() => _reminderOn = val);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: _isSaving ? null : _saveMedication,
                    child: _isSaving
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Add medication", style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Text("Wrong medication? Scan again",
                      style: TextStyle(decoration: TextDecoration.underline)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputRow(String label, TextEditingController controller) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 10),
        SizedBox(
          width: 100,
          child: TextField(
            controller: controller,
            textAlign: TextAlign.center,
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 8),
              border: OutlineInputBorder(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOptionRow(String label, String value, VoidCallback onTap) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 10),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            backgroundColor: Colors.grey.shade200,
          ),
          onPressed: onTap,
          child: Text(value, style: const TextStyle(color: Colors.black)),
        )
      ],
    );
  }
}
