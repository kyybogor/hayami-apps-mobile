import 'package:flutter/material.dart';
import 'package:hayami_apps/inbound_list.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:hayami_apps/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ExpenseMenu extends StatefulWidget {
  // const ExpenseMenu({super.key, required this.user, required this.grup});
  const ExpenseMenu({super.key});

  // final String user, grup;
  // const ExpenseMenu(user,{super.key});

  @override
  State<ExpenseMenu> createState() => _ExpenseMenuState();
}

// void _logout(BuildContext context) {
//   // Implementasikan logika logout Anda di sini, misalnya membersihkan sesi
//   // Anda mungkin ingin menghapus token atau status pengguna dari penyimpanan lokal
//   // Setelah itu, navigasikan pengguna kembali ke layar login

//   Navigator.pushReplacementNamed(context, '/login');
// }

class _ExpenseMenuState extends State<ExpenseMenu> {
  String? _id_user, _grup;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _id_user = prefs.getString('id_user');
      _grup = prefs.getString('grup');
    });
  }

  Future<void> _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        title: const Text("Expense Menu"),
        backgroundColor: const Color(0xFF73461A),
        elevation: 0,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Logout',
            onPressed: () => _logout(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Pilih Menu Expense",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF73461A),
              ),
            ),
            const SizedBox(height: 14),

            // 2 Main Menu Cards Grid
            Row(
              children: [
                Expanded(
                  child: _buildMenuCard(
                    context: context,
                    title: 'Add New',
                    subtitle: 'Tambah pengeluaran baru',
                    icon: Icons.add_card_rounded,
                    color: const Color(0xFF73461A),
                    onTap: () {
                      Navigator.pushNamed(context, "/expense_type_add");
                    },
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _buildMenuCard(
                    context: context,
                    title: 'List',
                    subtitle: 'Daftar & riwayat pengeluaran',
                    icon: Icons.receipt_long_rounded,
                    color: const Color(0xFFCA9B68),
                    onTap: () {
                      Navigator.pushNamed(context, "/expense_list");
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 3,
      shadowColor: Colors.black12,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
