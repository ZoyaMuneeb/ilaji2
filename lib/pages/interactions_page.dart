import 'package:flutter/material.dart';
import '../supabase.dart';

class InteractionsPage extends StatefulWidget {
  final String medName;

  const InteractionsPage({super.key, required this.medName});

  @override
  State<InteractionsPage> createState() => _InteractionsPageState();
}

class _InteractionsPageState extends State<InteractionsPage> {
  String avoidDrugs = '';
  String ciDrugs = '';
  bool isLoading = true;
  List<String> userMedications = [];
  List<String> foundInteractions = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchInteractionData();
    fetchUserMedications();
  }

  Future<void> fetchInteractionData() async {
    try {
      final response = await supabase
          .from('medicine')
          .select('avoid_drug, CI_drug')
          .ilike('brand_names', '%${widget.medName}%')
          .single();

      setState(() {
        avoidDrugs = response['avoid_drug'] ?? '';
        ciDrugs = response['CI_drug'] ?? '';
        isLoading = false;
      });

      checkInteractions();
    } catch (e) {
      setState(() {
        avoidDrugs = '';
        ciDrugs = '';
        isLoading = false;
      });
    }
  }

  Future<void> fetchUserMedications() async {
    try {
      // Fetch user's registered medications from user_medications table
      final response = await supabase
          .from('user_medications')
          .select('medication_name');

      setState(() {
        userMedications = (response as List)
            .map((item) => item['medication_name'].toString().toLowerCase())
            .toList();
      });

      checkInteractions();
    } catch (e) {
      // User might not have any medications registered
      setState(() {
        userMedications = [];
      });
    }
  }

  void checkInteractions() {
    if (avoidDrugs.isEmpty || userMedications.isEmpty) return;

    final avoidList = avoidDrugs
        .toLowerCase()
        .split(RegExp(r'[,\s]+'))
        .where((e) => e.isNotEmpty)
        .toList();

    final interactions = <String>[];
    for (var userMed in userMedications) {
      for (var avoidDrug in avoidList) {
        if (userMed.contains(avoidDrug) || avoidDrug.contains(userMed)) {
          interactions.add(userMed);
          break;
        }
      }
    }

    setState(() {
      foundInteractions = interactions;
    });
  }

  void addDrugToCheck(String drugName) {
    if (drugName.isEmpty) return;

    final drugLower = drugName.toLowerCase();
    final avoidList = avoidDrugs
        .toLowerCase()
        .split(RegExp(r'[,\s]+'))
        .where((e) => e.isNotEmpty)
        .toList();

    bool hasInteraction = false;
    for (var avoidDrug in avoidList) {
      if (drugLower.contains(avoidDrug) || avoidDrug.contains(drugLower)) {
        hasInteraction = true;
        break;
      }
    }

    setState(() {
      if (hasInteraction) {
        foundInteractions.add(drugName);
      }
    });

    _searchController.clear();
  }

  List<String> _parseAvoidDrugs() {
    if (avoidDrugs.isEmpty) return [];
    return avoidDrugs
        .split(RegExp(r'[,\s]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as String?;
    final String medicine = args ?? widget.medName;

    const primaryRed = Color(0xFFE53935);

    return Scaffold(
      backgroundColor: Colors.white,
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Top red header with icons
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 60, bottom: 40),
            decoration: const BoxDecoration(
              color: primaryRed,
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.warning,
                          size: 30, color: primaryRed),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.block,
                          size: 30, color: primaryRed),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.medication,
                          size: 30, color: primaryRed),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  const Center(
                    child: Text(
                      "Medications to avoid",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: primaryRed,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Subtitle
                  const Center(
                    child: Text(
                      "What medications to avoid:",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: primaryRed,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Description
                  RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      style: TextStyle(fontSize: 14, color: Colors.black87),
                      children: [
                        TextSpan(text: "Use the "),
                        TextSpan(
                          text: "interaction checker",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: primaryRed,
                          ),
                        ),
                        TextSpan(
                            text:
                            " below to check if they interact with this:"),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Add drug search box
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: primaryRed,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Add drug to check for interactions below:",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: "Insert medications here",
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.add_circle,
                                    color: primaryRed, size: 32),
                                onPressed: () {
                                  addDrugToCheck(_searchController.text);
                                },
                              ),
                            ),
                            onSubmitted: addDrugToCheck,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Display found interactions
                        if (foundInteractions.isNotEmpty)
                          ...foundInteractions.map((drug) => Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    drug,
                                    style: const TextStyle(
                                      color: primaryRed,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.arrow_forward,
                                    color: primaryRed),
                              ],
                            ),
                          )),

                        if (foundInteractions.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              "Interaction found: Avoid ${foundInteractions.join(', ')}",
                              style: const TextStyle(
                                color: primaryRed,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Registered medications section
                  const Text(
                    "Registered medications interactions:",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: primaryRed,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: foundInteractions.isEmpty
                        ? RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                        children: [
                          const TextSpan(text: "None of your "),
                          const TextSpan(
                            text: "current registered medications",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primaryRed,
                            ),
                          ),
                          TextSpan(
                              text:
                              " interacts with ${medicine}!"),
                        ],
                      ),
                    )
                        : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "⚠️ Warning: The following medications may interact:",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: primaryRed,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...foundInteractions.map((med) => Padding(
                          padding:
                          const EdgeInsets.only(bottom: 4),
                          child: Text("• $med"),
                        )),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // List of drugs to avoid
                  if (_parseAvoidDrugs().isNotEmpty) ...[
                    const Text(
                      "Complete list of medications to avoid:",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: primaryRed,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _parseAvoidDrugs()
                          .map((drug) => Chip(
                        label: Text(drug),
                        backgroundColor: primaryRed.withOpacity(0.1),
                        labelStyle: const TextStyle(
                          color: primaryRed,
                          fontSize: 12,
                        ),
                      ))
                          .toList(),
                    ),
                  ],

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
                  _tabButton(context, 'Dosage', false, () {
                    Navigator.pushNamed(context, '/dosage',
                        arguments: medicine);
                  }),
                  _tabButton(context, 'Avoid meds', true, () {}),
                  _tabButton(context, 'Pregnancy', false, () {
                    Navigator.pushNamed(context, '/pregnancy',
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
                color: isActive ? const Color(0xFFE53935) : Colors.grey,
              ),
            ),
            if (isActive)
              Container(
                margin: const EdgeInsets.only(top: 4),
                height: 4,
                width: 40,
                color: const Color(0xFFE53935),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}