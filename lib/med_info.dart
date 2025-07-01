import 'package:flutter/material.dart';
import '../supabase.dart';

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
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            textAlign: TextAlign.center,
          ),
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
  final VoidCallback onTap;

  const BottomTab({
    required this.text,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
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
            ),
        ],
      ),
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
  String imagePath = '';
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
          .ilike('brand_names', '%${widget.medName}%')
          .single();

      final cleanName = widget.medName.replaceAll(' ', '');
      imagePath = 'assets/images/${cleanName[0].toUpperCase()}${cleanName.substring(1)}.png';

      setState(() {
        pregnancy = response['pregnancy'] ?? 'Not available';
        avoidIf = response['avoid_if'] ?? 'Not available';
        ciDrugs = response['CI_drug'] ?? 'Not available';
        indication = response['indication'] ?? 'Not available';
        category = response['category'] ?? 'General';
        pharmaName = response['pharm_name'] ?? 'Unknown';
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  Widget _tabButton(BuildContext context, String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
                color: active ? Colors.green : Colors.grey,
              ),
            ),
            if (active)
              Container(
                margin: const EdgeInsets.only(top: 4),
                height: 4,
                width: 40,
                color: Colors.green,
              ),
          ],
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF4C9A84);

    return Scaffold(
      backgroundColor: Colors.white,
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Header with image
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(top: 50, bottom: 16),
                  decoration: const BoxDecoration(
                    color: primaryGreen,
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(60)),
                  ),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.topLeft,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          imagePath,
                          height: 100,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.medication, size: 60),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.yellow[700],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          category,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Title
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '${widget.medName} (${pharmaName[0].toUpperCase()}${pharmaName.substring(1)})',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: primaryGreen,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                const SizedBox(height: 12),

                // Indication
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    indication,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ),

                const SizedBox(height: 24),

                // Warnings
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

                // Bottom scrollable nav
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: Colors.grey[300]!)),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _tabButton(context, 'Overview', true, () {}),
                        _tabButton(context, 'Before taking', false, () {
                          Navigator.pushNamed(context, '/before-taking', arguments: widget.medName);
                        }),
                        _tabButton(context, 'Side effects', false, () {}),
                        _tabButton(context, 'Pregnancy', false, () {
                          Navigator.pushNamed(context, '/pregnancy', arguments: widget.medName);
                        }),
                        _tabButton(context, 'Dosage', false, () {
                          Navigator.pushNamed(context, '/dosage', arguments: widget.medName);
                        }),
                      ],
                    ),
                  ),
                ),

              ],
            ),
    );
  }
}
