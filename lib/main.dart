
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/app_provider.dart';
import 'services/database_helper.dart';
import 'screens/kolam_screen.dart';
import 'screens/ikan_screen.dart';
import 'screens/pakan_screen.dart';
import 'screens/pertumbuhan_screen.dart';
import 'screens/kualitas_air_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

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
                refreshKey: provider.currentIndex,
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

class DashboardPage extends StatefulWidget {
  final ValueChanged<int> onNavigate;
  final int refreshKey;

  const DashboardPage({
    super.key,
    required this.onNavigate,
    required this.refreshKey,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<Map<String, int>> statistik;

  @override
  void initState() {
    super.initState();
    statistik = ambilStatistik();
  }

  @override
  void didUpdateWidget(covariant DashboardPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.refreshKey != widget.refreshKey &&
        widget.refreshKey == 0) {
      muatStatistik();
    }
  }

  void muatStatistik() {
    if (!mounted) return;

    setState(() {
      statistik = ambilStatistik();
    });
  }

  Future<Map<String, int>> ambilStatistik() async {
    final db = await DatabaseHelper.instance.database;

    final kolam = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM kolam',
    );

    final ikan = await db.rawQuery(
      'SELECT COUNT(*) AS total, '
      'COALESCE(SUM(jumlah), 0) AS populasi FROM ikan',
    );

    final pakan = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM pakan',
    );

    final pertumbuhan = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM pertumbuhan',
    );

    final kualitasAir = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM kualitas_air',
    );

    return {
      'kolam': (kolam.first['total'] as num).toInt(),
      'ikan': (ikan.first['total'] as num).toInt(),
      'populasi': (ikan.first['populasi'] as num).toInt(),
      'pakan': (pakan.first['total'] as num).toInt(),
      'pertumbuhan': (pertumbuhan.first['total'] as num).toInt(),
      'kualitasAir': (kualitasAir.first['total'] as num).toInt(),
    };
  }

  Future<void> refreshStatistik() async {
    final hasil = ambilStatistik();

    if (!mounted) return;

    setState(() {
      statistik = hasil;
    });

    try {
      await hasil;
    } catch (_) {
      // FutureBuilder menampilkan kondisi error.
    }
  }

  Widget kartuStatistik(
    String judul,
    int jumlah,
    IconData ikon,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: Colors.teal.shade50,
              child: Icon(ikon, color: Colors.teal),
            ),
            const SizedBox(height: 12),
            Text(
              jumlah.toString(),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(judul),
          ],
        ),
      ),
    );
  }

  Widget menuCard(
    IconData ikon,
    String judul,
    String deskripsi,
    int index,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.teal.shade50,
          child: Icon(ikon, color: Colors.teal),
        ),
        title: Text(
          judul,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(deskripsi),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
        onTap: () => widget.onNavigate(index),
      ),
    );
  }

  Widget tampilanError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            const Text(
              'Gagal memuat statistik.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: muatStatistik,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget tampilanDashboard(Map<String, int> data) {
    return RefreshIndicator(
      onRefresh: refreshStatistik,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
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
            'Ringkasan Budidaya',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.45,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            children: [
              kartuStatistik(
                'Total Kolam',
                data['kolam'] ?? 0,
                Icons.water,
              ),
              kartuStatistik(
                'Data Penebaran Ikan',
                data['ikan'] ?? 0,
                Icons.set_meal,
              ),
              kartuStatistik(
                'Populasi Ikan',
                data['populasi'] ?? 0,
                Icons.groups,
              ),
              kartuStatistik(
                'Catatan Pakan',
                data['pakan'] ?? 0,
                Icons.restaurant,
              ),
              kartuStatistik(
                'Catatan Pertumbuhan',
                data['pertumbuhan'] ?? 0,
                Icons.trending_up,
              ),
              kartuStatistik(
                'Pemeriksaan Air',
                data['kualitasAir'] ?? 0,
                Icons.water_drop,
              ),
            ],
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
          menuCard(
            Icons.water,
            'Data Kolam',
            'Kelola informasi dan ukuran kolam',
            1,
          ),
          menuCard(
            Icons.set_meal,
            'Data Ikan',
            'Catat jenis dan jumlah ikan',
            2,
          ),
          menuCard(
            Icons.restaurant,
            'Pencatatan Pakan',
            'Catat pemberian pakan ikan',
            3,
          ),
          menuCard(
            Icons.trending_up,
            'Pertumbuhan Ikan',
            'Pantau berat dan panjang ikan',
            4,
          ),
          menuCard(
            Icons.water_drop,
            'Kualitas Air',
            'Catat suhu dan pH air kolam',
            5,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SiBudidaya'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: muatStatistik,
            icon: const Icon(Icons.refresh),
            tooltip: 'Perbarui statistik',
          ),
        ],
      ),
      body: FutureBuilder<Map<String, int>>(
        future: statistik,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return tampilanError();
          }

          final data = snapshot.data;

          if (data == null) {
            return tampilanError();
          }

          return tampilanDashboard(data);
        },
      ),
    );
  }
}
