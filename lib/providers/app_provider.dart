
import 'package:flutter/foundation.dart';

import '../models/kolam_model.dart';
import '../services/database_helper.dart';

class AppProvider extends ChangeNotifier {
  int _currentIndex = 0;

  List<KolamModel> _kolamList = [];
  bool _isLoading = false;
  String? _errorMessage;

  int get currentIndex => _currentIndex;
  List<KolamModel> get kolamList => _kolamList;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void changePage(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  Future<void> loadKolam() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _kolamList = await DatabaseHelper.instance.getAllKolam();
    } catch (e) {
      _errorMessage = 'Gagal memuat data kolam: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshKolam() async {
    await loadKolam();
  }
}
