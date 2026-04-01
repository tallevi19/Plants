import 'dart:io';
import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static const String _apiKey = 'YOUR_GEMINI_API_KEY';

  static GenerativeModel get _visionModel => GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: _apiKey,
      );

  static GenerativeModel get _textModel => GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: _apiKey,
      );

  /// Identify a plant from an image file
  static Future<Map<String, dynamic>> identifyPlant(File imageFile) async {
    try {
      final imageBytes = await imageFile.readAsBytes();
      final imagePart = DataPart('image/jpeg', imageBytes);

      const prompt = '''
אתה מומחה לזיהוי צמחים. נתח את התמונה וזהה את הצמח.
ענה אך ורק בפורמט JSON תקני, ללא קוד markdown, ללא ```json:
{
  "name": "שם הצמח בעברית",
  "scientificName": "השם המדעי",
  "family": "משפחת הצמח",
  "confidence": 85,
  "description": "תיאור קצר של הצמח בעברית",
  "healthScore": 75,
  "careTips": ["טיפ 1", "טיפ 2", "טיפ 3"],
  "healthIssues": ["בעיה 1 אם קיימת"],
  "recommendations": ["המלצה 1", "המלצה 2"],
  "wateringFrequency": "פעם בשבוע",
  "sunlight": "אור עקיף בהיר",
  "humidity": "בינונית",
  "temperature": "18-25°C",
  "soilType": "אדמה מנקזת",
  "origin": "מקום מוצא",
  "toxicity": "לא רעיל / רעיל לחתולים",
  "growthRate": "בינוני",
  "bloomSeason": "אביב-קיץ"
}
אם אינך יכול לזהות צמח בתמונה, ענה:
{"error": "לא ניתן לזהות צמח בתמונה"}
''';

      final response = await _visionModel.generateContent([
        Content.multi([TextPart(prompt), imagePart]),
      ]);

      final text = response.text ?? '';
      final cleaned = _cleanJsonResponse(text);
      return jsonDecode(cleaned) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('שגיאה בזיהוי הצמח: $e');
    }
  }

  /// Get detailed health insights for a plant
  static Future<Map<String, dynamic>> getHealthInsights(
    String plantName,
    File? imageFile,
  ) async {
    try {
      final prompt = '''
אתה מומחה לבריאות צמחים. נתח את מצב הצמח "$plantName".
ענה אך ורק בפורמט JSON תקני, ללא קוד markdown:
{
  "overallScore": 78,
  "leavesScore": 80,
  "stemScore": 75,
  "rootsScore": 70,
  "soilScore": 85,
  "issues": [
    {"issue": "תיאור הבעיה", "severity": "high/medium/low", "solution": "פתרון"}
  ],
  "recommendations": ["המלצה 1", "המלצה 2", "המלצה 3"],
  "positives": ["דבר חיובי 1", "דבר חיובי 2"],
  "nextCheckIn": "מחר / בשבוע הבא"
}
''';

      List<Part> parts = [TextPart(prompt)];
      if (imageFile != null) {
        final imageBytes = await imageFile.readAsBytes();
        parts.add(DataPart('image/jpeg', imageBytes));
      }

      final response = await _visionModel.generateContent([Content.multi(parts)]);
      final text = response.text ?? '';
      final cleaned = _cleanJsonResponse(text);
      return jsonDecode(cleaned) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('שגיאה בניתוח הבריאות: $e');
    }
  }

  /// Get personalized care routine for a plant
  static Future<Map<String, dynamic>> getCareRoutine(String plantName) async {
    try {
      final prompt = '''
אתה מומחה לטיפוח צמחים. צור שגרת טיפוח מפורטת לצמח "$plantName".
ענה אך ורק בפורמט JSON תקני, ללא קוד markdown:
{
  "dailyRoutine": [
    {"task": "משימה יומית", "time": "בוקר/צהריים/ערב", "duration": "5 דקות", "priority": "high"}
  ],
  "weeklyRoutine": [
    {"day": "יום ראשון", "task": "משימה שבועית", "duration": "10 דקות"}
  ],
  "supplies": [
    {"name": "שם הציוד", "purpose": "למה צריך", "essential": true}
  ],
  "tips": [
    {"title": "כותרת הטיפ", "content": "תוכן הטיפ", "category": "כללי/עונתי/בעיות"}
  ],
  "seasonalAdvice": {
    "spring": "עצה לאביב",
    "summer": "עצה לקיץ",
    "autumn": "עצה לסתיו",
    "winter": "עצה לחורף"
  }
}
''';

      final response = await _textModel.generateContent([
        Content.text(prompt),
      ]);

      final text = response.text ?? '';
      final cleaned = _cleanJsonResponse(text);
      return jsonDecode(cleaned) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('שגיאה ביצירת שגרת הטיפוח: $e');
    }
  }

  /// Chat with the AI plant assistant
  static Future<String> chatWithAssistant(
    String userMessage,
    List<Map<String, String>> conversationHistory,
  ) async {
    try {
      final history = conversationHistory
          .map((msg) => Content(
                msg['role'] == 'user' ? 'user' : 'model',
                [TextPart(msg['content']!)],
              ))
          .toList();

      final chat = _textModel.startChat(
        history: history,
        generationConfig: GenerationConfig(
          temperature: 0.7,
          maxOutputTokens: 1024,
        ),
        systemInstruction: Content.system(
          'אתה עוזר חכם ומקצועי לטיפוח צמחים. '
          'אתה תמיד עונה בעברית בלבד. '
          'אתה ידידותי, מועיל ומסביר בשפה פשוטה וברורה. '
          'התמקד בנושאי צמחים, גינון, טיפוח וזיהוי צמחים. '
          'השתמש באמוג׳ים לעיתים קרובות להוסיף חיות לתשובות.',
        ),
      );

      final response = await chat.sendMessage(Content.text(userMessage));
      return response.text ?? 'מצטער, לא הצלחתי לענות. נסה שוב.';
    } catch (e) {
      throw Exception('שגיאה בשיחה עם העוזר: $e');
    }
  }

  static String _cleanJsonResponse(String text) {
    // Remove markdown code blocks if present
    String cleaned = text.trim();
    if (cleaned.startsWith('```json')) {
      cleaned = cleaned.substring(7);
    } else if (cleaned.startsWith('```')) {
      cleaned = cleaned.substring(3);
    }
    if (cleaned.endsWith('```')) {
      cleaned = cleaned.substring(0, cleaned.length - 3);
    }
    return cleaned.trim();
  }

  static bool get isConfigured => _apiKey != 'YOUR_GEMINI_API_KEY';
}
