import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ConfirmMedicationPage extends StatefulWidget {
  final Map<String, dynamic> medData;

  const ConfirmMedicationPage({Key? key, required this.medData}) : super(key: key);

  @override
  State<ConfirmMedicationPage> createState() => _ConfirmMedicationPageState();
}

class _ConfirmMedicationPageState extends State<ConfirmMedicationPage> {
  String dosage = "25 µg";
  String frequency = "Once a day";
  String timeOfDay = "Morning";
  bool reminder = true;

  @override
  Widget build(BuildContext context) {
    final medName = widget.medData['pharm_name'] ?? 'Unknown';
    final indication = widget.medData['indication'] ?? 'No indication';

    const Color primaryGreen = Color(0xFF4C9A84);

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
          Text("Register medications: $medName",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                const Icon(Icons.medication_outlined, size: 50),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.medData['indication'] ?? 'No indication provided',
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          _pillDropdown("What is your daily dose?", ["25 µg", "50 µg", "75 µg"], dosage, (val) {
            setState(() => dosage = val!);
          }),
          _pillDropdown("How many times do you take this a day?", ["Once a day", "Twice a day"], frequency, (val) {
            setState(() => frequency = val!);
          }),
          _pillDropdown("What time of day do you take it?", ["Morning", "Night"], timeOfDay, (val) {
            setState(() => timeOfDay = val!);
          }),
          SwitchListTile(
            value: reminder,
            onChanged: (val) => setState(() => reminder = val),
            title: const Text("Set reminders?"),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: ElevatedButton(
              onPressed: () async {
                final medName = widget.medData['pharm_name'];

                try {
                  final response = await Supabase.instance.client
                      .from('user_medications')
                      .insert({
                    'medicine_name': medName,
                    'dosage': dosage,
                    'frequency': frequency,
                    'time_of_day': timeOfDay,
                    'set_reminder': reminder,
                  });

                  print("Insert response: $response");

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Medication saved successfully!")),
                  );

                  Navigator.popUntil(context, (route) => route.isFirst);
                } catch (e) {
                  print("Error saving medication: $e"); // 👈 important
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Failed to save medication.")),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("Add medication"),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Wrong medication? Scan again"),
          )
        ],
      ),
    );
  }

  Widget _pillDropdown(
      String label,
      List<String> items,
      String selected,
      ValueChanged<String?> onChanged,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(20),
            ),
            child: DropdownButton<String>(
              value: selected,
              isExpanded: true,
              underline: const SizedBox(),
              items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
