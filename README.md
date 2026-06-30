# Meow-Chat 🐱💬

แอปแชทที่พัฒนาด้วย **Flutter** สำหรับการสื่อสารแบบเรียลไทม์บนมือถือ (รองรับ Android/iOS)

## ✨ Features
- สมัครสมาชิก / เข้าสู่ระบบ
- แชทแบบเรียลไทม์
- แสดงสถานะผู้ใช้งาน (ออนไลน์/ออฟไลน์) *(ถ้ามีในระบบ)*
- ส่งข้อความได้รวดเร็วผ่าน UI ที่ใช้งานง่าย
- รองรับหลายแพลตฟอร์มด้วย Flutter

## 🛠 Tech Stack
- **Flutter (Dart)** — พัฒนาแอปหลัก
- **Firebase** *(ถ้าใช้งานในโปรเจกต์)*  
  - Authentication  
  - Cloud Firestore / Realtime Database  
  - Cloud Messaging *(ถ้ามีแจ้งเตือน)*

## 📁 โครงสร้างโปรเจกต์ (ตัวอย่าง)
```txt
lib/
 ┣ main.dart
 ┣ screens/
 ┣ widgets/
 ┣ models/
 ┣ services/
 ┗ utils/
```

## 🚀 วิธีเริ่มต้นใช้งาน

### 1) Clone repository
```bash
git clone https://github.com/Peera-27/Meow-Chat.git
cd Meow-Chat
```

### 2) ติดตั้ง dependencies
```bash
flutter pub get
```

### 3) รันแอป
```bash
flutter run
```

## ⚙️ การตั้งค่า Environment (ถ้ามี)
หากโปรเจกต์ใช้ Firebase หรือ API ภายนอก ให้สร้างไฟล์ config ตามที่ทีมกำหนด เช่น:
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`
- `.env`

> แนะนำ: อย่า commit ไฟล์ secret ลง GitHub

## 🧪 การทดสอบ
```bash
flutter test
```

## 📦 การ build
### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

## 🤝 การมีส่วนร่วม (Contributing)
1. Fork โปรเจกต์
2. สร้าง branch ใหม่ (`feature/ชื่อฟีเจอร์`)
3. Commit การเปลี่ยนแปลง
4. Push และเปิด Pull Request

## 📌 Roadmap (ตัวอย่าง)
- [ ] เพิ่มระบบแจ้งเตือนข้อความใหม่
- [ ] รองรับการส่งรูปภาพ/ไฟล์
- [ ] เพิ่มระบบค้นหาห้องแชท
- [ ] ปรับปรุง UI/UX

## 📄 License
ระบุ License ที่ใช้งาน เช่น MIT License
```bash
MIT
```

---

พัฒนาโดย **Peera-27**
