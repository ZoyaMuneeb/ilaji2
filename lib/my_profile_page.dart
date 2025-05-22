import 'package:flutter/material.dart';
import 'package:supabase/supabase.dart';
import 'register_medication_page.dart';

// Supabase client defined directly (same as your other pages)
final supabase = SupabaseClient(
  'https://rotfxfkenueckwaemhvw.supabase.co',
  'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJvdGZ4ZmtlbnVlY2t3YWVtaHZ3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDc0MDE3MDQsImV4cCI6MjA2Mjk3NzcwNH0.4M4xgbYKE_3Im6BQLiSnrLtjgCnqEVie9T0xgbZRLdc',
);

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
      final userId = supabase.auth.currentUser?.id;

      if (userId == null) {
        print("No user logged in");
        setState(() => isLoading = false);
        return;
      }

      final response = await supabase
          .from('user_medications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      setState(() {
        userMeds = response;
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
      appBar: AppBar(
        leading: const BackButton(color: Colors.black),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Stack(
            alignment: Alignment.topCenter,
            children: [
              Container(
                height: 120,
                decoration: const BoxDecoration(
                  color: primaryGreen,
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
                ),
              ),
              Positioned(
                top: 20,
                child: CircleAvatar(
                  radius: avatarRadius,
                  backgroundColor: Colors.white,
                  child: const Icon(Icons.person, size: 50, color: Colors.grey),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text("My profile", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 32),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text("Register medications:", style: TextStyle(fontSize: 16)),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(child: _addCard(context)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : userMeds.isEmpty
                ? const Center(child: Text("No medications added yet."))
                : ListView.builder(
              itemCount: userMeds.length,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemBuilder: (context, index) {
                final med = userMeds[index];
                final String medName = med['medicine_name'] ?? 'Unknown';
                final String imagePath =
                    'assets/images/${medName.toLowerCase().replaceAll(' ', '')}.jpg';

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.asset(
                        imagePath,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.medication_outlined),
                      ),
                    ),
                    title: Text(medName),
                    subtitle: Text(
                        "${med['dosage']} • ${med['frequency']} • ${med['time_of_day']}"),
                  ),
                );
              },
            ),
          ),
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
        fetchUserMeds(); // Refresh after returning
      },
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: const Center(
          child: Icon(Icons.add, size: 36, color: Colors.black45),
        ),
      ),
    );
  }
}
