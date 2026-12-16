import 'package:flutter/material.dart';

import 'screens/kolam_screen.dart';
import 'screens/ikan_screen.dart';
import 'screens/pakan_screen.dart';
import 'screens/pertumbuhan_screen.dart';

void main() {
  runApp(const SiBudidayaApp());
}

class SiBudidayaApp extends StatelessWidget {
  const SiBudidayaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SiBudidaya',
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int currentIndex = 0;

  final List<Widget> pages = const [
    DashboardPage(),
    KolamScreen(),
    IkanScreen(),
    PakanScreen(),
    PertumbuhanScreen(),
  ];

  final List<String> titles = [
    'SiBudidaya',
    'Data Kolam',
    'Data Ikan',
    'Pencatatan Pakan',
    'Pertumbuhan Ikan',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[currentIndex]),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: IndexedStack(
        index: currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.water_outlined),
            selectedIcon: Icon(Icons.water),
            label: 'Kolam',
          ),
          NavigationDestination(
            icon: Icon(Icons.set_meal_outlined),
            selectedIcon: Icon(Icons.set_meal),
            label: 'Ikan',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_outlined),
            selectedIcon: Icon(Icons.restaurant),
            label: 'Pakan',
          ),
          NavigationDestination(
            icon: Icon(Icons.trending_up),
            label: 'Pertumbuhan',
          ),
        ],
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Selamat Datang di SiBudidaya',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Aplikasi Monitoring Pemeliharaan dan '
            'Pertumbuhan Ikan Konsumsi.',
            style: TextStyle(fontSize: 15),
          ),
          const SizedBox(height: 24),
          const Text(
            'Menu Utama',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _menuCard(
            context,
            Icons.water,
            'Data Kolam',
            'Kelola informasi dan ukuran kolam',
            1,
          ),
          _menuCard(
            context,
            Icons.set_meal,
            'Data Ikan',
            'Catat jenis dan jumlah ikan',
            2,
          ),
          _menuCard(
            context,
            Icons.restaurant,
            'Pencatatan Pakan',
            'Catat pemberian pakan ikan',
            3,
          ),
          _menuCard(
            context,
            Icons.trending_up,
            'Pertumbuhan Ikan',
            'Pantau berat dan panjang ikan',
            4,
          ),
        ],
      ),
    );
  }

  Widget _menuCard(
    BuildContext context,
    IconData icon,
    String title,
    String description,
    int index,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.teal.shade50,
          child: Icon(icon, color: Colors.teal),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(description),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          final state = context.findAncestorStateOfType<_MainPageState>();
          state?.setState(() {
            state.currentIndex = index;
          });
        },
      ),
    );
  }
}

