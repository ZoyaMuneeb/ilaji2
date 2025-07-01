import 'package:flutter/material.dart';
import '../med_info.dart';
import '../supabase.dart';

class DosagePage extends StatefulWidget {
  final String medName;

  const DosagePage({super.key, required this.medName});

  @override
  State<DosagePage> createState() => _DosagePageState();
}

class _DosagePageState extends State<DosagePage> {
  String dose = '';
  String whenToTake = '';
  String ifMissedDose = '';
  String ifOverdose = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchDosageInfo();
  }

  Future<void> fetchDosageInfo() async {
    try {
      final response = await supabase
          .from('medicine')
          .select('dose, when_to_take, if_missed_dose, if_overdose')
          .ilike('brand_names', '%${widget.medName}%')
          .single();

      setState(() {
        dose = response['dose'] ?? 'Not specified';
        whenToTake = response['when_to_take'] ?? 'Not specified';
        ifMissedDose = response['if_missed_dose'] ?? 'Not specified';
        ifOverdose = response['if_overdose'] ?? 'Not specified';
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as String?;
    final String medicine = args ?? widget.medName;

    return Scaffold(
      backgroundColor: Colors.white,
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Blue arc header with blue circle & white pill icon
          Stack(
            children: [
              Container(
                height: 160,
                decoration: const BoxDecoration(
                  color: Color(0xFFB9D8FF),
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(80)),
                ),
              ),
              Positioned.fill(
                top: 80,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.blue,
                    ),
                    child: const Icon(
                      Icons.medication,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          const Text(
            "Dosage",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
          ),
          const SizedBox(height: 24),

          _section("Dose:", dose),
          _section("When to take this drug:", whenToTake),
          _section("In case of missed dose:", ifMissedDose),
          _section("In case of overdose:", ifOverdose),

          const SizedBox(height: 24),

          ElevatedButton.icon(
            onPressed: () {
              // TODO: Add emergency call
            },
            icon: const Icon(Icons.local_hospital, color: Colors.white),
            label: const Text("Call 998", style: TextStyle(fontSize: 16, color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),

          const Spacer(),
          _bottomTabBar(context, medicine),
        ],
      ),
    );
  }

  Widget _section(String title, String content) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue),
              textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(content,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _bottomTabBar(BuildContext context, String medicine) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _tabButton(context, 'Overview', false, () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => MedPage(medName: medicine)),
              );
            }),
            _tabButton(context, 'Before taking', false, () {
              Navigator.pushNamed(context, '/before-taking', arguments: medicine);
            }),
            _tabButton(context, 'Side effects', false, () {
              Navigator.pushNamed(context, '/side-effects', arguments: medicine);
            }),
            _tabButton(context, 'Pregnancy', false, () {
              Navigator.pushNamed(context, '/pregnancy', arguments: medicine);
            }),
            _tabButton(context, 'Dosage', true, () {}),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(BuildContext context, String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                color: isActive ? Colors.blue : Colors.grey,
              ),
            ),
            if (isActive)
              Container(
                margin: const EdgeInsets.only(top: 4),
                height: 4,
                width: 40,
                color: Colors.blue,
              ),
          ],
        ),
      ),
    );
  }
}
