import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _portfolioKey = 'portfolio_json';
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  List<Map<String, dynamic>>? getPortfolioJson() {
    final s = _prefs.getString(_portfolioKey);
    if (s == null) return null;
    final list = jsonDecode(s) as List<dynamic>;
    return list.cast<Map<String, dynamic>>();
  }

  Future<void> savePortfolio(List<Map<String, dynamic>> json) async {
    final s = jsonEncode(json);
    await _prefs.setString(_portfolioKey, s);
  }
}
