// main.dart

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:hayami_apps/add_expense_bensin.dart';
import 'package:hayami_apps/add_expense_service.dart';
import 'package:hayami_apps/add_expense_toll.dart';
import 'package:hayami_apps/add_po.dart';
import 'package:hayami_apps/check_stock_location.dart';
import 'package:hayami_apps/expense_list.dart';
import 'package:hayami_apps/expense_menu.dart';
import 'package:hayami_apps/expense_type.dart';
import 'package:hayami_apps/expense_type_add.dart';
import 'package:hayami_apps/homepage.dart';
import 'package:hayami_apps/login_screen.dart';
import 'package:hayami_apps/loginpage.dart';
import 'package:hayami_apps/outbound.dart';
import 'package:hayami_apps/outbound_last_check.dart';
import 'package:hayami_apps/outbound_pick.dart';
import 'package:hayami_apps/po_direct_list.dart';
import 'package:hayami_apps/splash_screen.dart';
import 'package:hayami_apps/move_stock_location.dart';
import 'package:hayami_apps/check_stock_sku.dart';
import 'package:http/http.dart' as http;
import 'db_helper.dart';
import 'inbound_todo_list.dart';
import 'inbound_list.dart';
import 'stock.dart';
import 'delivery_status_list.dart';
import 'outbound_todo_list.dart';
import 'outbound_pick_todo_list.dart';
import 'package:hayami_apps/opname_list.dart';
import 'package:hayami_apps/opname_add.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hayami Apps',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF73461A),
          primary: const Color(0xFF73461A),
          secondary: const Color(0xFFCA9B68),
          surface: const Color(0xFFFFFDF9),
        ),
        scaffoldBackgroundColor: const Color(0xFFFAF3EB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF73461A),
          shadowColor: Colors.transparent,
          elevation: 0.0,
          centerTitle: true,
          toolbarHeight: 56.0,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20.0,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
          actionsIconTheme: IconThemeData(color: Colors.white, size: 22.0),
        ),
      ),
      // home: const MyHomePage(title: 'Inbound To Do List'),
      home: SplashScreen(),
      routes: {
        // '/inbound_todo_list': (context) =>
        //     MyHomePage(title: "Inbound To Do List", grup: "gudang"),
        '/inbound_todo_list': (context) => InboundTodoList(),
        '/inbound_list': (context) => InboundList(user: '',),
        '/outbound': (context) => Outbound(),
        '/outbound_todo_list': (context) => OutboundTodoList(),
        '/outbound_pick_todo_list': (context) => OutboundPickTodoList(),
        '/outbound_last_check': (context) => OutboundLastCheck(),
        '/check_stock_location': (context) => CheckStockLocation(),
        '/move_stock_location': (context) => MoveStockLocation(),
        '/delivery_status_list': (context) => DeliveryStatus(),
        '/expense_list': (context) => ExpenseList(),
        '/expense_menu': (context) => ExpenseMenu(),
        '/Bensin': (context) => AddExpenseBensin(),
        '/Toll': (context) => AddExpenseToll(),
        '/Service': (context) => AddExpenseService(),
        '/stock': (context) => Stock(),
        '/login': (context) => LoginPage(),
        '/login_screen': (context) => LoginScreen(),
        '/expense_type': (context) => ExpenseType(),
        '/expense_type_add': (context) => ExpenseTypeAdd(),
        '/po_direct': (context) => PoDirect(),
        '/add_po_direct': (context) => AddPo(),
        '/opname_list': (context) => const OpnameList(),
        '/opname_add': (context) => const OpnameAdd(),
        '/check_stock_sku': (context) => const CheckStockSku(),
        // '/test_sqlite': (context) => DataPage(),
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Hayami',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          height: 518,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blueAccent, Colors.lightBlue],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Login',
                  style: TextStyle(
                    fontSize: 24.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16.0),
                Card(
                  elevation: 4.0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        TextField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: 'Username',
                          ),
                        ),
                        const SizedBox(height: 16.0),
                        TextField(
                          controller: _passwordController,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                          ),
                          obscureText: true,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: Size(400, 40),
                  ),
                  onPressed: () async {
                    final email = _emailController.text;
                    final password = _passwordController.text;
                    final result = await loginUser(email, password);
                    // final result_pesan = result['pesan'].toString();
                    // final result_grup = result['grup'].toString();
                    if (result['pesan'] == 'Sukses') {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Login Success'),
                          content: const Text('Your Login was successful!'),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context); // Close the dialog
                                // Navigator.pushReplacement(
                                //     context,
                                //     MaterialPageRoute(
                                //         builder: (context) =>
                                //             Home(user: result['user'],grup: result['grup'])));
                                // if (result['grup'] == 'gudang') {
                                //   // Navigator.pushReplacement(
                                //   //   context,
                                //   //   MaterialPageRoute(
                                //   //       builder: (context) => MyHomePage(
                                //   //           title: "Inbound To Do List",
                                //   //           grup: result['grup'])),
                                //   // ); // Navigate back to LoginPage
                                //   Navigator.pushReplacement(
                                //       context,
                                //       MaterialPageRoute(
                                //           builder: (context) =>
                                //               Home(grup: result['grup']))); // Navigate back to LoginPage
                                // } else if (result['grup'] == 'supir') {
                                //   Navigator.pushReplacement(
                                //     context,
                                //     MaterialPageRoute(
                                //         builder: (context) => DeliveryStatus()),
                                //   ); // Navigate back to LoginPage
                                // }
                              },
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                    } else {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Error'),
                          content: const Text('Invalid user or password'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                  child: const Text(
                    'Login',
                    style: TextStyle(color: Colors.blueGrey),
                  ),
                ),
                // const SizedBox(height: 16.0),
                // TextButton(
                //   onPressed: () {
                //     Navigator.push(
                //       context,
                //       MaterialPageRoute(builder: (context) => const RegistrationPage()),
                //     );
                //   },
                //   child: const Text('Register'),
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title, required this.grup});

  final String title, grup;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _selectedTab = 0;
  int myIndex = 0;

  _changeTab(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  bool _loading = true;

  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      // This call to setState tells the Flutter framework that something has
      // changed in this State, which causes it to rerun the build method below
      // so that the display can reflect the updated values. If we changed
      // _counter without calling setState(), then the build method would not be
      // called again, and so nothing would appear to happen.
      _counter++;
    });
  }

  // List<Widget> widgetList = const [
  //   InboundTodoList(),
  //   OutboundTodoList(),
  //   OutboundPickTodoList(),
  //   OutboundLastCheck(),
  //   CheckStockLocation(),
  //   DeliveryStatus(),
  //   ExpenseList(),
  //   // Center(
  //   //   child: Text("Inbound List"),
  //   // ),
  //   // Center(
  //   //   child: Text("Stock"),
  //   // ),
  // ];

  void _logout(BuildContext context) {
    // Implementasikan logika logout Anda di sini, misalnya membersihkan sesi
    // Anda mungkin ingin menghapus token atau status pengguna dari penyimpanan lokal
    // Setelah itu, navigasikan pengguna kembali ke layar login

    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          // backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: Text(widget.title),
          actions: <Widget>[
            IconButton(
              icon: Icon(Icons.logout),
              onPressed: () {
                _logout(context);
              },
            ),
          ],
        ),
        // bottomNavigationBar: BottomNavigationBar(
        //     type: BottomNavigationBarType.fixed,
        //     onTap: (index) {
        //       setState(() {
        //         myIndex = index;
        //       });
        //       switch (index) {
        //         case 0:
        //           Navigator.pushReplacementNamed(context, "/inbound_todo_list");
        //           break;
        //         case 1:
        //           Navigator.pushReplacementNamed(
        //               context, "/outbound_todo_list");
        //           break;
        //         case 2:
        //           Navigator.pushReplacementNamed(
        //               context, "/outbound_pick_todo_list");
        //           break;
        //         case 3:
        //           Navigator.pushReplacementNamed(
        //               context, "/outbound_last_check");
        //           break;
        //         case 4:
        //           Navigator.pushReplacementNamed(context, "/stock_location");
        //           break;
        //         // case 2:
        //         //   Navigator.pushReplacementNamed(context, "/delivery_status_list");
        //         //   break;
        //         // case 3:
        //         //   Navigator.pushReplacementNamed(context, "/expense_list");
        //         //   break;
        //         // case 2:
        //         //   Navigator.pushNamed(context, "/stock");
        //         //   break;
        //       }
        //     },
        //     currentIndex: myIndex,
        //     selectedItemColor: Colors.blue,
        //     unselectedItemColor: Colors.grey,
        //     items: _buildBottomNavBarItems(widget.grup)),
        // floatingActionButton: FloatingActionButton(
        //   child: Icon(Icons.add),
        //   onPressed: (){
        //     Navigator.push;
        //   },
        // ),
        body: Center(
          // child: widgetList[myIndex],
        )
        // body:
        );
  }

  List<BottomNavigationBarItem> _buildBottomNavBarItems(String role) {
    if (role == 'gudang') {
      return [
        BottomNavigationBarItem(
          icon: Icon(Icons.list_alt),
          label: 'Inbound To Do List',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.list_alt),
          label: 'Outbond To Do List',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.list_alt),
          label: 'Outbond Pick To Do List',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.list_alt),
          label: 'Outbond Last Check',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.list_alt),
          label: 'Stock Location',
        ),
      ];
    } else if (role == 'supir') {
      return [
        BottomNavigationBarItem(
          icon: Icon(Icons.delivery_dining),
          label: 'Delivery',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.outbond),
          label: 'Expense',
        ),
      ];
    }

    // Default jika tidak ada peran yang sesuai (seharusnya tidak terjadi dalam kondisi normal)
    return [];
  }
}
