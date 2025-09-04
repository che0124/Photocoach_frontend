// controller/preference_controller.dart
import 'package:flutter/material.dart';
import '../services/user_pref_service.dart';
import '../models/user_pref.dart';

class UserPrefController extends ChangeNotifier {
  final UserPrefService userPrefService;

  UserPrefController({required this.userPrefService});

  bool isLoading = false;
  String? errorMessage;

  Future<void> savePreference({
    required UserPref pref,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await userPrefService.savePreference(pref);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
