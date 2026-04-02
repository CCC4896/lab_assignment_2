import 'package:shared_preferences/shared_preferences.dart';
import '../models/fair_model.dart';
import 'package:intl/intl.dart';

class StorageService {
  static const String _pointsKey = 'totalPoints';
  static const String _historyKey = 'history';

  static Future<int> getTotalPoints() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_pointsKey) ?? 0;
  }

  static Future<List<String>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_historyKey) ?? [];
  }

  static Future<void> addParticipation(Fair fair) async {
    final prefs = await SharedPreferences.getInstance();
    int totalPoints = prefs.getInt(_pointsKey) ?? 0;
    totalPoints += fair.points;
    await prefs.setInt(_pointsKey, totalPoints);

    String timestamp = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    List<String> history = prefs.getStringList(_historyKey) ?? [];
    history.add('${fair.name} - ${fair.points} pts - $timestamp');
    await prefs.setStringList(_historyKey, history);
  }
}