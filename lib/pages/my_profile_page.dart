import 'package:flutter/material.dart';
import '../med_info.dart';
import '../supabase.dart';
import 'register_medication_page.dart';
import 'register_allergy_page.dart';

class MyProfilePage extends StatefulWidget {
  const MyProfilePage({Key? key}) : super(key: key);

  @override
  State<MyProfilePage> createState() => _MyProfilePageState();
}

class _MyProfilePageState extends State<MyProfilePage> {
  List<dynamic> userMeds = [];
  List<dynamic> userAllergies = [];
  bool isLoadingMeds = true;
  bool isLoadingAllergies = true;

  @override
  void initState() {
    super.initState();
    fetchUserMeds();
    fetchUserAllergies();
  }

  Future<void> fetchUserMeds() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception("User not logged in");

      final data = await supabase
          .from('user_medications')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      setState(() {
        userMeds = data;
        isLoadingMeds = false;
      });
    } catch (e) {
      setState(() => isLoadingMeds = false);
    }
  }

  Future<void> fetchUserAllergies() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception("User not logged in");

      final data = await supabase
          .from('user_allergies')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      setState(() {
        userAllergies = data;
        isLoadingAllergies = false;
      });
    } catch (e) {
      print("Fetch Allergies error: $e");
      setState(() => isLoadingAllergies = false);
    }
  }

  @override
  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF4C9A84);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Custom back button
            Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Color(0xFF4C9A84)),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  // Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.only(bottom: 40, top: 80),
                    decoration: const BoxDecoration(
                      color: primaryGreen,
                      borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
                    ),
                    child: Column(
                      children: const [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.person, size: 50, color: Colors.grey),
                        ),
                        SizedBox(height: 12),
                        Text(
                          "My profile",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  sectionTitle(
                    "Register medications:",
                    "Register medications you take for easy access & reminders.",
                  ),
                  medicationGrid(userMeds, isLoadingMeds),
                  sectionTitle(
                    "Register allergies:",
                    "Register medications you are allergic to to receive warnings.",
                  ),
                  allergyGrid(userAllergies, isLoadingAllergies),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget sectionTitle(String title, String subtitle) {
    final isAllergy = title.toLowerCase().contains('allerg');
    final titleColor = isAllergy ? Colors.red : const Color(0xFF4C9A84);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: titleColor,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }


  Widget medicationGrid(List meds, bool loading) {
    if (loading) return const Center(child: CircularProgressIndicator());
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          ...meds.map((med) => buildMedCard(med)).toList(),
          _addCard(context, isAllergy: false),
        ],
      ),
    );
  }

  Widget allergyGrid(List allergies, bool loading) {
    if (loading) return const Center(child: CircularProgressIndicator());
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          ...allergies.map((med) => buildAllergyCard(med)).toList(),
          _addCard(context, isAllergy: true),
        ],
      ),
    );
  }

  Widget buildMedCard(Map<String, dynamic> med) {
    final name = med['medicine_name'] ?? 'Unknown';
    final imagePath = 'assets/images/${name[0].toUpperCase()}${name.substring(1).replaceAll(' ', '')}.png';

    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => MedPage(medName: name)));
      },
      child: SizedBox(
        width: 140,
        child: Column(
          children: [
            Container(
              height: 100,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.grey.shade100,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.medication, size: 60),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4C9A84))),
          ],
        ),
      ),
    );
  }

  Widget buildAllergyCard(Map<String, dynamic> allergy) {
    final name = allergy['medicine_name'] ?? 'Unknown';
    final imagePath = 'assets/images/${name[0].toUpperCase()}${name.substring(1).replaceAll(' ', '')}.png';

    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => MedPage(medName: name)));
      },
      child: SizedBox(
        width: 140,
        child: Column(
          children: [
            Container(
              height: 100,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.red.shade50,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.warning, size: 60, color: Colors.red),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent)),
          ],
        ),
      ),
    );
  }

  Widget _addCard(BuildContext context, {required bool isAllergy}) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => isAllergy ? const RegisterAllergyPage() : const RegisterMedicationPage(),
          ),
        );
        fetchUserMeds();
        fetchUserAllergies();
      },
      child: SizedBox(
        width: 140,
        height: 140,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
          ),
          child: Center(
            child: Icon(Icons.add, size: 48, color: isAllergy ? Colors.red : Colors.green),
          ),
        ),
      ),
    );
  }
}
