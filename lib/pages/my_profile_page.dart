import 'package:flutter/material.dart';
import '../supabase.dart';
import 'register_medication_page.dart';

class MyProfilePage extends StatefulWidget {
  const MyProfilePage({Key? key}) : super(key: key);

  @override
  State<MyProfilePage> createState() => _MyProfilePageState();
}

class _MyProfilePageState extends State<MyProfilePage> {
  List<dynamic> userMeds = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUserMeds();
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
        isLoading = false;
      });
    } catch (e) {
      print("Fetch error: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF4C9A84);
    const double avatarRadius = 50;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header with green background, avatar, title, and back button
          Stack(
            children: [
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
                      radius: avatarRadius,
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
              Positioned(
                top: 40,
                left: 16,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
          const Text(
            "Register medications:",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryGreen),
            textAlign: TextAlign.center,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 32, vertical: 4),
            child: Text(
              "Register medications you take for easy access & reminders",
              textAlign: TextAlign.center,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(child: _addCard(context)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "Register allergies:",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryGreen),
            textAlign: TextAlign.center,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 32, vertical: 4),
            child: Text(
              "Register medications you are allergic to to receive warnings.",
              textAlign: TextAlign.center,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(child: _addCard(context)), // Placeholder — replace if needed
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget sectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 14, color: Colors.black54)),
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
          _addCard(context),
        ],
      ),
    );
  }

  Widget buildMedCard(Map<String, dynamic> med) {
    final name = med['medicine_name'] ?? 'Unknown';
    final imagePath = 'assets/images/${name.toLowerCase().replaceAll(' ', '')}.jpg';
    return SizedBox(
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
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.medication, size: 60),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4C9A84))),
          if (med['pharm_name'] != null)
            Text("(${med['pharm_name']})", style: const TextStyle(fontSize: 12, color: Color(0xFF4C9A84))),
        ],
      ),
    );
  }

  Widget _addCard(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RegisterMedicationPage()),
        );
        fetchUserMeds();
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
          child: const Center(child: Icon(Icons.add, size: 48, color: Colors.green)),
        ),
      ),
    );
  }
}
