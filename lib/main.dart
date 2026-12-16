
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/app_provider.dart';
import 'screens/kolam_screen.dart';
import 'screens/ikan_screen.dart';
import 'screens/pakan_screen.dart';
import 'screens/pertumbuhan_screen.dart';
import 'screens/kualitas_air_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: const SiBudidayaApp(),
    ),
  );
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

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          body: IndexedStack(
            index: provider.currentIndex,
            children: [
              DashboardPage(
                onNavigate: provider.changePage,
              ),
              const KolamScreen(),
              const IkanScreen(),
              const PakanScreen(),
              const PertumbuhanScreen(),
              const KualitasAirScreen(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: provider.currentIndex,
            onDestinationSelected: provider.changePage,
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
              NavigationDestination(
                icon: Icon(Icons.water_drop_outlined),
                selectedIcon: Icon(Icons.water_drop),
                label: 'Kualitas Air',
              ),
            ],
          ),
        );
      },
    );
  }
}

class DashboardPage extends StatelessWidget {
  final ValueChanged<int> onNavigate;

  const DashboardPage({
    super.key,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SiBudidaya'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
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
              Icons.water,
              'Data Kolam',
              'Kelola informasi dan ukuran kolam',
              1,
            ),
            _menuCard(
              Icons.set_meal,
              'Data Ikan',
              'Catat jenis dan jumlah ikan',
              2,
            ),
            _menuCard(
              Icons.restaurant,
              'Pencatatan Pakan',
              'Catat pemberian pakan ikan',
              3,
            ),
            _menuCard(
              Icons.trending_up,
              'Pertumbuhan Ikan',
              'Pantau berat dan panjang ikan',
              4,
            ),
            _menuCard(
              Icons.water_drop,
              'Kualitas Air',
              'Catat suhu dan pH air kolam',
              5,
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuCard(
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
        onTap: () => onNavigate(index),
      ),
    );
  }
}

