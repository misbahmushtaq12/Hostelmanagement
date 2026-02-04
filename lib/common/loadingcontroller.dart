import 'package:flutter/material.dart';

class entercontroller extends ChangeNotifier {
  bool _loading = false;
  bool _loadingVerification = false;
  bool get loadingVerification => _loadingVerification;
  bool get loading => _loading;

  void setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  void setLoadingVerification(bool value) {
    _loadingVerification = value;
    notifyListeners();
  }

  void enter() {
    setLoading(true);
    // Simulate some asynchronous work, then set loading to false
    Future.delayed(Duration(seconds: 4), () {
      setLoading(false);
    });
  }

  void enterVerification() {
    setLoadingVerification(true);
    // Simulate some asynchronous work, then set loading to false
    Future.delayed(Duration(seconds: 2), () {
      setLoadingVerification(false);
    });
  }
}
