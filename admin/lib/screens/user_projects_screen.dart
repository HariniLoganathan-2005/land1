import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// NOTE: Import your project detail screen here later!
import 'temple_detail_screen.dart';

class UserProjectsScreen extends StatefulWidget {
  final String userId;
  final String userName;

  const UserProjectsScreen({
    Key? key,
    required this.userId,
    required this.userName,
  }) : super(key: key);

  @override
  State<UserProjectsScreen> createState() => _UserProjectsScreenState();
}

class _UserProjectsScreenState extends State<UserProjectsScreen> {
  // --- Locked Aranpani Theme ---
  static const Color primaryMaroon = Color(0xFF6D1B1B);
  static const Color primaryAccentGold = Color(0xFFD4AF37);
  static const Color secondaryGold = Color(0xFFB8962E);
  static const Color backgroundCream = Color(0xFFFFF7E8);
  static const Color darkMaroonText = Color(0xFF4A1010);
  static const Color lightGoldText = Color(0xFFFFF4D6);

  List<Map<String, dynamic>> userProjects = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserProjects();
  }

  Future<void> _loadUserProjects() async {
    setState(() => isLoading = true);
    try {
      // Fetch all projects submitted by THIS specific user
      final snapshot = await FirebaseFirestore.instance
          .collection('projects')
          .where('userId', isEqualTo: widget.userId)
          .orderBy('dateCreated', descending: true)
          .get();

      if (mounted) {
        setState(() {
          userProjects = snapshot.docs.map((doc) {
            return {'docId': doc.id, ...doc.data()};
          }).where((project) {
            // Hide rejected projects from this main list
            return (project['status'] ?? '').toString().toLowerCase() != 'rejected';
          }).toList();
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading user projects: $e');
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundCream,
      body: Column(
        children: [
          // HEADER SECTION
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(bottom: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [primaryMaroon, Color(0xFF4A1010)],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: lightGoldText),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Text(
                        'User Projects',
                        style: TextStyle(color: primaryAccentGold, fontSize: 14),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.userName,
                          style: const TextStyle(
                            color: lightGoldText,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${userProjects.length} Total Submissions',
                          style: const TextStyle(color: primaryAccentGold, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // LIST SECTION
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator(color: primaryMaroon))
                : userProjects.isEmpty
                    ? const Center(child: Text('This user has no active projects.', style: TextStyle(color: darkMaroonText)))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: userProjects.length,
                        itemBuilder: (context, index) => _buildProjectCard(userProjects[index]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectCard(Map<String, dynamic> project) {
    final String status = (project['status'] ?? 'pending').toString().toLowerCase();
    final String place = project['place'] ?? 'Unknown Place';
    final String district = project['district'] ?? 'Unknown District';
    
    // Status UI Logic
    Color statusColor = secondaryGold;
    String statusText = "PENDING";
    if (status == 'approved' || project['isSanctioned'] == true) {
      statusColor = Colors.green.shade700;
      statusText = "APPROVED";
    } else if (status == 'ongoing') {
      statusColor = Colors.blue.shade700;
      statusText = "ONGOING";
    }

    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: secondaryGold, width: 0.5),
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        onTap: () {
          // Navigates to your existing TempleDetailScreen!
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TempleDetailScreen(
                templeId: project['docId'],      // Passes the Firebase document ID
                initialTempleData: project,      // Passes the data we already downloaded
              ),
            ),
          );
        },
        title: Text(
          place,
          style: const TextStyle(fontWeight: FontWeight.bold, color: darkMaroonText, fontSize: 18),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.location_on, size: 14, color: primaryMaroon),
                const SizedBox(width: 4),
                Text(district, style: TextStyle(color: Colors.grey.shade700)),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: statusColor.withOpacity(0.5)),
              ),
              child: Text(
                statusText,
                style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right, color: primaryAccentGold),
      ),
    );
  }
}