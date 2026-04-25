import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/idea.dart';

class StorageService {
  static const String _key = 'ideas';

  Future<List<Idea>> loadIdeas() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    return raw
        .map((e) => Idea.fromJson(json.decode(e) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> saveIdeas(List<Idea> ideas) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = ideas.map((e) => json.encode(e.toJson())).toList();
    await prefs.setStringList(_key, encoded);
  }
}
