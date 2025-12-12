import 'package:flutter/material.dart';
import '../supabase.dart';
import '../med_info.dart';

class SideEffectsPage extends StatefulWidget {
  final String medName;

  const SideEffectsPage({super.key, required this.medName});

  @override
  State<SideEffectsPage> createState() => _SideEffectsPageState();
}

class _SideEffectsPageState extends State<SideEffectsPage> {
  String seriousSideEffects = '';
  String commonSideEffects = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchSideEffectsData();
  }

  Future<void> fetchSideEffectsData() async {
    try {
      final response = await supabase
          .from('medicine')
          .select('serious_SE, common_SE')
          .ilike('brand_names', '%${widget.medName}%')
          .single();

      setState(() {
        seriousSideEffects = response['serious_SE'] ?? 'Not specified';
        commonSideEffects = response['common_SE'] ?? 'Not specified';
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        seriousSideEffects = 'Error loading data';
        commonSideEffects = 'Error loading data';
        isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> _parseSeriousSideEffects() {
    // Parse serious side effects - assuming comma-separated format
    final effects = seriousSideEffects.split(',').map((e) => e.trim()).toList();

    // Map effects to icons (you can customize this mapping)
    final iconMap = {
      'confusion': Icons.psychology_outlined,
      'agitation': Icons.psychology_outlined,
      'skin reactions': Icons.block,
      'severe skin': Icons.block,
      'fits': Icons.accessibility_new,
      'convulsions': Icons.accessibility_new,
      'seizures': Icons.accessibility_new,
      'feeling you may pass out': Icons.close,
      'fainting': Icons.close,
      'low blood pressure': Icons.favorite_border,
      'hypotension': Icons.favorite_border,
      'constipation': Icons.water_drop_outlined,
      'bloating': Icons.water_drop_outlined,
      'heart': Icons.favorite,
      'rhythm': Icons.favorite,
      'breathing': Icons.air,
      'respiratory': Icons.air,
    };

    List<Map<String, dynamic>> parsed = [];
    for (var effect in effects) {
      if (effect.isEmpty) continue;

      IconData icon = Icons.warning;
      for (var keyword in iconMap.keys) {
        if (effect.toLowerCase().contains(keyword)) {
          icon = iconMap[keyword]!;
          break;
        }
      }

      parsed.add({'text': effect, 'icon': icon});
    }

    return parsed;
  }

  List<Map<String, dynamic>> _parseCommonSideEffects() {
    // Parse common side effects - assuming comma-separated format
    final effects = commonSideEffects.split(',').map((e) => e.trim()).toList();

    final iconMap = {
      'diarrhea': Icons.water_drop,
      'diarrhoea': Icons.water_drop,
      'constipation': Icons.water_drop,
      'indigestion': Icons.water_drop,
      'headache': Icons.psychology,
      'head': Icons.psychology,
      'drowsy': Icons.bedtime,
      'tired': Icons.bedtime,
      'sleepy': Icons.bedtime,
      'dizzy': Icons.cyclone,
      'nausea': Icons.sick,
      'vomiting': Icons.sick,
    };

    List<Map<String, dynamic>> parsed = [];
    for (var effect in effects) {
      if (effect.isEmpty) continue;

      IconData icon = Icons.info_outline;
      for (var keyword in iconMap.keys) {
        if (effect.toLowerCase().contains(keyword)) {
          icon = iconMap[keyword]!;
          break;
        }
      }

      parsed.add({'text': effect, 'icon': icon});
    }

    return parsed;
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as String?;
    final String medicine = args ?? widget.medName;

    const primaryYellow = Color(0xFFFFC107);

    return Scaffold(
      backgroundColor: Colors.white,
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Top yellow header with icon
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 60, bottom: 40),
            decoration: const BoxDecoration(
              color: primaryYellow,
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
                const Icon(Icons.person, size: 80, color: Colors.white),
              ],
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            "Side effects",
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: primaryYellow,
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
                  // Serious side effects
                  const Text(
                    "Serious side effects:",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: primaryYellow,
                    ),
                  ),
                  const SizedBox(height: 8),
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(fontSize: 14, color: Colors.black87),
                      children: [
                        const TextSpan(
                          text: "The following side effects are serious. If you have any of the following ",
                        ),
                        TextSpan(
                          text: "stop taking ${medicine} at once",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: primaryYellow,
                          ),
                        ),
                        const TextSpan(text: " and contact your doctor:"),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Serious side effects grid
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 1.1,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: _parseSeriousSideEffects().length,
                    itemBuilder: (context, index) {
                      final effect = _parseSeriousSideEffects()[index];
                      return _sideEffectCard(
                        effect['icon'],
                        effect['text'],
                        primaryYellow,
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  // Common side effects
                  const Text(
                    "Common Side effects:",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: primaryYellow,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "The following side effects are mild. You don't need to stop medication if you experience these:",
                    style: TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                  const SizedBox(height: 16),

                  // Common side effects grid
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 0.9,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: _parseCommonSideEffects().length,
                    itemBuilder: (context, index) {
                      final effect = _parseCommonSideEffects()[index];
                      return _sideEffectCard(
                        effect['icon'],
                        effect['text'],
                        primaryYellow,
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
                    Navigator.pushNamed(context, '/overview', arguments: medicine);
                  }),
                  _tabButton(context, 'Before taking', false, () {
                    Navigator.pushNamed(context, '/before-taking', arguments: medicine);
                  }),
                  _tabButton(context, 'Side effects', true, () {}),
                  _tabButton(context, 'Pregnancy', false, () {
                    Navigator.pushNamed(context, '/pregnancy', arguments: medicine);
                  }),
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

  Widget _sideEffectCard(IconData icon, String text, Color color) {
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
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.white,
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
                color: isActive ? const Color(0xFFFFC107) : Colors.grey,
              ),
            ),
            if (isActive)
              Container(
                margin: const EdgeInsets.only(top: 4),
                height: 4,
                width: 40,
                color: const Color(0xFFFFC107),
              ),
          ],
        ),
      ),
    );
  }
}