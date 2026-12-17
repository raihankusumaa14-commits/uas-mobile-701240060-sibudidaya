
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

  bool _kolamSudahDimuat = false;
  bool _ikanSudahDimuat = false;

  String? _errorMessage;
  String? _ikanErrorMessage;

  Future<void>? _kolamLoadFuture;
  Future<void>? _ikanLoadFuture;

  int get currentIndex => _currentIndex;

  List<KolamModel> get kolamList =>
      List.unmodifiable(_kolamList);

  List<IkanModel> get ikanList =>
      List.unmodifiable(_ikanList);

  bool get isLoading => _isLoading;
  bool get isLoadingIkan => _isLoadingIkan;

  String? get errorMessage => _errorMessage;
  String? get ikanErrorMessage => _ikanErrorMessage;

  void changePage(int index) {
    if (index < 0 || index > 5) return;

    _currentIndex = index;
    notifyListeners();
  }

  Future<void> loadKolam() {
    if (_kolamLoadFuture != null) {
      return _kolamLoadFuture!;
    }

    if (_kolamSudahDimuat) {
      return Future<void>.value();
    }

    final future = _ambilKolam();
    _kolamLoadFuture = future;

    return future;
  }

  Future<void> _ambilKolam() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final hasil =
          await DatabaseHelper.instance.getAllKolam();

      _kolamList = hasil;
      _kolamSudahDimuat = true;
    } catch (e) {
      _errorMessage = 'Gagal memuat data kolam: $e';
      _kolamSudahDimuat = false;
    } finally {
      _isLoading = false;
      _kolamLoadFuture = null;
      notifyListeners();
    }
  }

  Future<void> refreshKolam() async {
    final proses = _kolamLoadFuture;

    if (proses != null) {
      await proses;
    }

    _kolamSudahDimuat = false;
    await loadKolam();
  }

  Future<void> loadIkan() {
    if (_ikanLoadFuture != null) {
      return _ikanLoadFuture!;
    }

    if (_ikanSudahDimuat) {
      return Future<void>.value();
    }

    final future = _ambilIkan();
    _ikanLoadFuture = future;

    return future;
  }

  Future<void> _ambilIkan() async {
    _isLoadingIkan = true;
    _ikanErrorMessage = null;
    notifyListeners();

    try {
      final hasil =
          await DatabaseHelper.instance.getAllIkan();

      _ikanList = hasil;
      _ikanSudahDimuat = true;
    } catch (e) {
      _ikanErrorMessage = 'Gagal memuat data ikan: $e';
      _ikanSudahDimuat = false;
    } finally {
      _isLoadingIkan = false;
      _ikanLoadFuture = null;
      notifyListeners();
    }
  }

  Future<void> refreshIkan() async {
    final proses = _ikanLoadFuture;

    if (proses != null) {
      await proses;
    }

    _ikanSudahDimuat = false;
    await loadIkan();
  }

  Future<void> refreshSemuaData() async {
    await refreshKolam();
    await refreshIkan();
  }
}
