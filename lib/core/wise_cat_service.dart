import 'package:google_generative_ai/google_generative_ai.dart';

class WiseCatService {
  // ⚠️ API Key ของคุณ
  static const String _apiKey = 'AIzaSyB8seNlp-oVpGvZksUazw-6ynW9XhmcYFc';

  static Future<String> chatWithCat(String userMessage) async {
    try {
      final model = GenerativeModel(
        // ✨ แก้เป็นตัวนี้ครับ (ใหม่และเสถียรที่สุดตอนนี้)
        model: 'gemini-1.5-flash',
        apiKey: _apiKey,
        generationConfig: GenerationConfig(
          temperature: 0.9,
          maxOutputTokens: 100,
        ),
      );

      final prompt =
          '''
        บทบาทของคุณ: คุณคือ "ท่านแมวปราชญ์" (Wise Cat) ที่อาศัยอยู่ในสวน Meow Chat มานานกว่า 100 ปี
        นิสัย: รอบรู้, ขี้เซา, ปากจัดนิดๆ, ชอบพูดจาเป็นปรัชญาผสมกวนประสาท
        
        กฎการตอบ:
        1. ตอบสั้นๆ ไม่เกิน 2-3 ประโยค
        2. ต้องลงท้ายประโยคด้วยคำว่า "เหมียว" หรือ "เจ้ามนุษย์" เสมอ
        3. ถ้าคำถามไร้สาระ ให้ตอบแบบแมวๆ (เช่น "ข้าจะนอน อย่ากวน", "เอาปลาทูมาแลกก่อนสิ")
        4. ตอบเป็นภาษาไทย

        มนุษย์ถามว่า: $userMessage
      ''';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      return response.text ?? "เมี๊ยวว... (หลับไปแล้ว)";
    } catch (e) {
      print("Gemini Error: $e");
      return "ระบบขัดข้อง... ดาวแมวสื่อสารไม่ได้ชั่วคราว เหมียว ($e)";
    }
  }
}
