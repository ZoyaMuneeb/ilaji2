import 'package:flutter/material.dart';
import '../supabase.dart';

class PregnancyInfoPage extends StatelessWidget {
  final String medName;

  const PregnancyInfoPage({super.key, required this.medName});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as String?;
    final String medicine = args ?? medName;

    // Dummy data for now, to be replaced with real data lookup if needed
    final String pregnancyText = 'Not recommended in first trimester';
    final String breastfeedingText = 'Not recommended';

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Top pink header with big pregnancy icon
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 60, bottom: 40),
            decoration: BoxDecoration(
              color: Colors.pink[100],
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(60)),
            ),
            child: Column(
              children: const [
                Icon(Icons.pregnant_woman, size: 60, color: Colors.white),
              ],
            ),
          ),

          const SizedBox(height: 16),
          const Text(
            "Pregnancy",
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.pink,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Pregnancy",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.pink,
            ),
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
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.pink,
            ),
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
                    Navigator.popUntil(context, ModalRoute.withName('/'));
                  }),
                  _tabButton(context, 'Before taking', false, () {
                    Navigator.pushNamed(context, '/before-taking', arguments: medicine);
                  }),
                  _tabButton(context, 'Side effects', false, () {
                    // Add logic here later
                  }),
                  _tabButton(context, 'Pregnancy', true, () {}),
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