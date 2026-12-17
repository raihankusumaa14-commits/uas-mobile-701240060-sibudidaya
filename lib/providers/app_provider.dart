
import 'package:flutter/foundation.dart';

import '../models/kolam_model.dart';
import '../models/ikan_model.dart';
import '../services/database_helper.dart';

class AppProvider extends ChangeNotifier {
  int _currentIndex = 0;

  List<KolamModel> _kolamList = [];
  List<IkanModel> _ikanList = [];

  bool _isLoading = false;
  bool _isLoadingIkan = false;

  String? _errorMessage;
  String? _ikanErrorMessage;

  int get currentIndex => _currentIndex;
  List<KolamModel> get kolamList => List.unmodifiable(_kolamList);
  List<IkanModel> get ikanList => List.unmodifiable(_ikanList);

  bool get isLoading => _isLoading;
  bool get isLoadingIkan => _isLoadingIkan;

  String? get errorMessage => _errorMessage;
  String? get ikanErrorMessage => _ikanErrorMessage;

  void changePage(int index) {
    if (index < 0 || index > 5) return;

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

  Future<void> loadIkan() async {
    _isLoadingIkan = true;
    _ikanErrorMessage = null;
    notifyListeners();

    try {
      _ikanList = await DatabaseHelper.instance.getAllIkan();
    } catch (e) {
      _ikanErrorMessage = 'Gagal memuat data ikan: $e';
    } finally {
      _isLoadingIkan = false;
      notifyListeners();
    }
  }

  Future<void> refreshIkan() async {
    await loadIkan();
  }

  Future<void> refreshSemuaData() async {
    await loadKolam();
    await loadIkan();
  }
}
