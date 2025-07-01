import 'package:flutter/material.dart';
import '../med_info.dart';
import '../supabase.dart';

class PregnancyInfoPage extends StatefulWidget {
  final String medName;

  const PregnancyInfoPage({super.key, required this.medName});

  @override
  State<PregnancyInfoPage> createState() => _PregnancyInfoPageState();
}

class _PregnancyInfoPageState extends State<PregnancyInfoPage> {
  String pregnancyText = '';
  String breastfeedingText = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPregnancyData();
  }

  Future<void> fetchPregnancyData() async {
    try {
      final response = await supabase
          .from('medicine')
          .select('pregnancy, breastfeeding')
          .ilike('brand_names', '%${widget.medName}%')
          .single();

      setState(() {
        pregnancyText = response['pregnancy'] ?? 'Not specified';
        breastfeedingText = response['breastfeeding'] ?? 'Not specified';
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        pregnancyText = 'Error loading data';
        breastfeedingText = 'Error loading data';
        isLoading = false;
      });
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
          // Top pink header with big pregnancy icon
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 60, bottom: 40),
            decoration: BoxDecoration(
              color: Colors.pink[100],
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(60)),
            ),
            child: const Icon(Icons.pregnant_woman, size: 60, color: Colors.white),
          ),
          const SizedBox(height: 16),
          const Text(
            "Pregnancy",
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.pink),
          ),
          const SizedBox(height: 8),
          const Text(
            "Pregnancy",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.pink),
          ),
          const SizedBox(height: 8),
          Text(
            pregnancyText,
            style: const TextStyle(fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          const Icon(Icons.child_friendly, size: 48, color: Colors.pink),
          const SizedBox(height: 8),
          const Text(
            "Breastfeeding",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.pink),
          ),
          const SizedBox(height: 8),
          Text(
            breastfeedingText,
            style: const TextStyle(fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          // Bottom tab bar
          Container(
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
                  _tabButton(context, 'Pregnancy', true, () {}),
                  _tabButton(context, 'Dosage', false, () {
                    Navigator.pushNamed(context, '/dosage', arguments: medicine);
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabButton(BuildContext context, String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                color: isActive ? Colors.pink : Colors.grey,
              ),
            ),
            if (isActive)
              Container(
                margin: const EdgeInsets.only(top: 4),
                height: 4,
                width: 40,
                color: Colors.pink,
              ),
          ],
        ),
      ),
    );
  }
}
