import 'package:shared_preferences/shared_preferences.dart';
import '../models/plant_identification.dart';
import '../models/diary_entry.dart';

class StorageService {
  static const String _identificationsKey = 'plant_identifications';
  static const String _diaryEntriesKey = 'diary_entries';
  static const String _milestonesKey = 'milestones';
  static const String _chatHistoryKey = 'chat_history';

  // ─── Plant Identifications ─────────────────────────────────────────────────

  static Future<List<PlantIdentification>> getIdentifications() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getString(_identificationsKey);
    if (encoded == null || encoded.isEmpty) return [];
    try {
      return PlantIdentification.decodeList(encoded);
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveIdentification(PlantIdentification plant) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getIdentifications();
    list.insert(0, plant);
    // Keep last 100 identifications
    final trimmed = list.take(100).toList();
    await prefs.setString(_identificationsKey, PlantIdentification.encodeList(trimmed));
  }

  static Future<void> deleteIdentification(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getIdentifications();
    list.removeWhere((p) => p.id == id);
    await prefs.setString(_identificationsKey, PlantIdentification.encodeList(list));
  }

  static Future<void> clearIdentifications() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_identificationsKey);
  }

  static Future<PlantIdentification?> getIdentification(String id) async {
    final list = await getIdentifications();
    try {
      return list.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  // ─── Diary Entries ─────────────────────────────────────────────────────────

  static Future<List<DiaryEntry>> getDiaryEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getString(_diaryEntriesKey);
    if (encoded == null || encoded.isEmpty) return [];
    try {
      return DiaryEntry.decodeList(encoded);
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveDiaryEntry(DiaryEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getDiaryEntries();
    list.insert(0, entry);
    await prefs.setString(_diaryEntriesKey, DiaryEntry.encodeList(list));
  }

  static Future<void> deleteDiaryEntry(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getDiaryEntries();
    list.removeWhere((e) => e.id == id);
    await prefs.setString(_diaryEntriesKey, DiaryEntry.encodeList(list));
  }

  static Future<List<DiaryEntry>> getTodaysEntries() async {
    final all = await getDiaryEntries();
    return all.where((e) => e.isToday).toList();
  }

  static Future<List<DiaryEntry>> getEntriesForPlant(String plantId) async {
    final all = await getDiaryEntries();
    return all.where((e) => e.plantId == plantId).toList();
  }

  // ─── Progress Milestones ───────────────────────────────────────────────────

  static Future<List<ProgressMilestone>> getMilestones() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getString(_milestonesKey);
    if (encoded == null || encoded.isEmpty) return [];
    try {
      return ProgressMilestone.decodeList(encoded);
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveMilestone(ProgressMilestone milestone) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getMilestones();
    list.insert(0, milestone);
    await prefs.setString(_milestonesKey, ProgressMilestone.encodeList(list));
  }

  static Future<void> deleteMilestone(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getMilestones();
    list.removeWhere((m) => m.id == id);
    await prefs.setString(_milestonesKey, ProgressMilestone.encodeList(list));
  }

  static Future<List<ProgressMilestone>> getMilestonesForPlant(String plantId) async {
    final all = await getMilestones();
    return all.where((m) => m.plantId == plantId).toList();
  }

  // ─── Chat History ──────────────────────────────────────────────────────────

  static Future<List<ChatMessage>> getChatHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getString(_chatHistoryKey);
    if (encoded == null || encoded.isEmpty) return [];
    try {
      return ChatMessage.decodeList(encoded);
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveChatMessage(ChatMessage message) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getChatHistory();
    list.add(message);
    // Keep last 200 messages
    final trimmed = list.length > 200 ? list.sublist(list.length - 200) : list;
    await prefs.setString(_chatHistoryKey, ChatMessage.encodeList(trimmed));
  }

  static Future<void> clearChatHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chatHistoryKey);
  }

  // ─── Stats ─────────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> getStats() async {
    final identifications = await getIdentifications();
    final diaryEntries = await getDiaryEntries();
    final milestones = await getMilestones();

    double avgHealth = 0;
    if (identifications.isNotEmpty) {
      avgHealth = identifications.map((p) => p.healthScore).reduce((a, b) => a + b) /
          identifications.length;
    }

    return {
      'totalIdentified': identifications.length,
      'totalDiaryEntries': diaryEntries.length,
      'totalMilestones': milestones.length,
      'averageHealthScore': avgHealth,
      'uniquePlants': identifications.map((p) => p.name).toSet().length,
    };
  }
}
