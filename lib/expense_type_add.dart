import 'package:flutter/material.dart';
import 'package:hayami_apps/inbound_list.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:hayami_apps/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ExpenseTypeAdd extends StatefulWidget {
  // const ExpenseTypeAdd({super.key, required this.user, required this.grup});
  const ExpenseTypeAdd({super.key});

  // final String user, grup;
  // const ExpenseTypeAdd(user,{super.key});

  @override
  State<ExpenseTypeAdd> createState() => _ExpenseTypeAddState();
}

// void _logout(BuildContext context) {
//   // Implementasikan logika logout Anda di sini, misalnya membersihkan sesi
//   // Anda mungkin ingin menghapus token atau status pengguna dari penyimpanan lokal
//   // Setelah itu, navigasikan pengguna kembali ke layar login

//   Navigator.pushReplacementNamed(context, '/login');
// }

class _ExpenseTypeAddState extends State<ExpenseTypeAdd> {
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
        title: const Text("Add Expense"),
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
              "Pilih Jenis Pengeluaran",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF73461A),
              ),
            ),
            const SizedBox(height: 14),
            
            _buildExpenseCard(
              context: context,
              title: 'Bensin',
              subtitle: 'Catat pembelian bahan bakar kendaraan',
              icon: Icons.local_gas_station_rounded,
              color: const Color(0xFF73461A),
              onTap: () {
                Navigator.pushNamed(context, "/Bensin");
              },
            ),
            const SizedBox(height: 12),
            _buildExpenseCard(
              context: context,
              title: 'Toll',
              subtitle: 'Catat pembayaran tarif jalan tol',
              icon: Icons.toll_rounded,
              color: const Color(0xFFCA9B68),
              onTap: () {
                Navigator.pushNamed(context, "/Toll");
              },
            ),
            const SizedBox(height: 12),
            _buildExpenseCard(
              context: context,
              title: 'Service',
              subtitle: 'Catat perawatan berkala / perbaikan armada',
              icon: Icons.build_rounded,
              color: const Color(0xFF73461A),
              onTap: () {
                Navigator.pushNamed(context, "/Service");
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpenseCard({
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
      elevation: 2,
      shadowColor: Colors.black12,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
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
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
