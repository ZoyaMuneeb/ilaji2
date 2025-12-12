import 'package:flutter/material.dart';
import '../supabase.dart';
import '../med_info.dart';

class BeforeTakingPage extends StatefulWidget {
  final String medName;

  const BeforeTakingPage({super.key, required this.medName});

  @override
  State<BeforeTakingPage> createState() => _BeforeTakingPageState();
}

class _BeforeTakingPageState extends State<BeforeTakingPage> {
  String avoidIf = '';
  String informDrIf = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBeforeTakingData();
  }

  Future<void> fetchBeforeTakingData() async {
    try {
      final response = await supabase
          .from('medicine')
          .select('avoid_if, inform_dr_if')
          .ilike('brand_names', '%${widget.medName}%')
          .single();

      setState(() {
        avoidIf = response['avoid_if'] ?? 'Not specified';
        informDrIf = response['inform_dr_if'] ?? 'Not specified';
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        avoidIf = 'Error loading data';
        informDrIf = 'Error loading data';
        isLoading = false;
      });
    }
  }

  List<String> _parseAvoidIf() {
    // Parse avoid_if - assuming comma or newline separated format
    return avoidIf
        .split(RegExp(r'[,\n]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  List<Map<String, dynamic>> _parseInformDrIf() {
    // Parse inform_dr_if and map to icons
    final conditions = informDrIf
        .split(RegExp(r'[,\n]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final iconMap = {
      'liver': {'icon': Icons.medication, 'color': Color(0xFF9C27B0)},
      'heart': {'icon': Icons.favorite, 'color': Color(0xFFE91E63)},
      'digestive': {'icon': Icons.local_dining, 'color': Color(0xFFFFA726)},
      'stomach': {'icon': Icons.local_dining, 'color': Color(0xFFFFA726)},
      'electrolyte': {'icon': Icons.water_drop, 'color': Color(0xFF2196F3)},
      'kidney': {'icon': Icons.water_drop, 'color': Color(0xFF2196F3)},
      'blood': {'icon': Icons.bloodtype, 'color': Color(0xFFE91E63)},
      'diabetes': {'icon': Icons.health_and_safety, 'color': Color(0xFFFFA726)},
      'thyroid': {'icon': Icons.health_and_safety, 'color': Color(0xFF9C27B0)},
    };

    List<Map<String, dynamic>> parsed = [];
    for (var condition in conditions) {
      IconData icon = Icons.medical_services;
      Color color = const Color(0xFF9C27B0);

      for (var keyword in iconMap.keys) {
        if (condition.toLowerCase().contains(keyword)) {
          icon = iconMap[keyword]!['icon'] as IconData;
          color = iconMap[keyword]!['color'] as Color;
          break;
        }
      }

      parsed.add({
        'text': condition,
        'icon': icon,
        'color': color,
      });
    }

    return parsed;
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as String?;
    final String medicine = args ?? widget.medName;

    const primaryOrange = Color(0xFFFF9800);

    return Scaffold(
      backgroundColor: Colors.white,
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Top orange header with warning icon
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 60, bottom: 40),
            decoration: const BoxDecoration(
              color: primaryOrange,
              borderRadius:
              BorderRadius.vertical(bottom: Radius.circular(60)),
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
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.warning,
                    size: 60,
                    color: primaryOrange,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            "Before taking",
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: primaryOrange,
            ),
          ),

          const SizedBox(height: 24),

          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avoid if section
                  const Text(
                    "Avoid if:",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: primaryOrange,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Avoid if list
                  ..._parseAvoidIf().map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.play_arrow,
                          color: primaryOrange,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                              children: _highlightText(item, medicine),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),

                  const SizedBox(height: 24),

                  // To make sure section
                  const Text(
                    "To make sure it is safe to take, tell your doctor if you have:",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primaryOrange,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Conditions grid
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 1.3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: _parseInformDrIf().length,
                    itemBuilder: (context, index) {
                      final condition = _parseInformDrIf()[index];
                      return _conditionCard(
                        condition['icon'],
                        condition['text'],
                        condition['color'],
                      );
                    },
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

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
                    Navigator.pop(context);
                  }),
                  _tabButton(context, 'Before taking', true, () {}),
                  _tabButton(context, 'Side effects', false, () {
                    Navigator.pushNamed(context, '/side-effects',
                        arguments: medicine);
                  }),
                  _tabButton(context, 'Pregnancy', false, () {
                    Navigator.pushNamed(context, '/pregnancy',
                        arguments: medicine);
                  }),
                  _tabButton(context, 'Dosage', false, () {
                    Navigator.pushNamed(context, '/dosage',
                        arguments: medicine);
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<TextSpan> _highlightText(String text, String medicine) {
    // Highlight medicine name and certain keywords in orange
    final keywords = [
      medicine,
      'Should not be',
      'similar to',
      'allergies',
      medicine.toLowerCase(),
    ];

    List<TextSpan> spans = [];
    String remaining = text;

    while (remaining.isNotEmpty) {
      bool foundKeyword = false;

      for (var keyword in keywords) {
        final index = remaining.toLowerCase().indexOf(keyword.toLowerCase());
        if (index != -1) {
          // Add text before keyword
          if (index > 0) {
            spans.add(TextSpan(text: remaining.substring(0, index)));
          }

          // Add highlighted keyword
          final keywordEnd = index + keyword.length;
          spans.add(TextSpan(
            text: remaining.substring(index, keywordEnd),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFFFF9800),
            ),
          ));

          remaining = remaining.substring(keywordEnd);
          foundKeyword = true;
          break;
        }
      }

      if (!foundKeyword) {
        spans.add(TextSpan(text: remaining));
        break;
      }
    }

    return spans;
  }

  Widget _conditionCard(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 36, color: Colors.white),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabButton(
      BuildContext context, String label, bool isActive, VoidCallback onTap) {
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
                color: isActive ? const Color(0xFFFF9800) : Colors.grey,
              ),
            ),
            if (isActive)
              Container(
                margin: const EdgeInsets.only(top: 4),
                height: 4,
                width: 40,
                color: const Color(0xFFFF9800),
              ),
          ],
        ),
      ),
    );
  }
}