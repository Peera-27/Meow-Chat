# Meow-Chat 🐱🌳

**โลกสวนเสมือน (Virtual Park) แบบเรียลไทม์** ที่ผู้เล่นสวมบทบาทเป็นตัวละครแมว เดินเล่น พูดคุย และใช้ชีวิตอยู่ในสวนเดียวกัน พัฒนาด้วย **Flutter** ขับเคลื่อนด้วย **Supabase Realtime** และมี AI แมวปราชญ์จาก **Google Gemini** คอยตอบคำถาม

> ชื่อภายในโปรเจกต์คือ `park_with_me` — เป็นแอปแนว social sandbox / avatar world ไม่ใช่แชทแบบห้องข้อความทั่วไป

---

## ✨ Features

| ฟีเจอร์ | รายละเอียด |
|---|---|
| 🐾 **Virtual Park แบบเรียลไทม์** | ผู้เล่นทุกคนปรากฏเป็นตัวละครแมวในสวนเดียวกัน เห็นกันแบบสด ๆ ผ่าน Supabase Realtime |
| 👆 **Tap-to-Walk** | แตะที่พื้นเพื่อสั่งให้ตัวละครเดินไป ตำแหน่งถูกซิงก์ให้ผู้เล่นคนอื่นเห็นทันที |
| 💬 **Chat Bubble** | พิมพ์ข้อความแล้วลอยเป็นบับเบิลเหนือหัวตัวละคร (แสดง 6 วินาที) |
| 🚪 **ระบบห้อง (Rooms)** | สลับเข้าห้องต่าง ๆ ได้ เช่น Lobby, VIP, Beach เพื่อไปเจอเพื่อนในห้องเดียวกัน |
| 😼 **Wise Cat AI** | "ท่านแมวปราชญ์" แชทบอทที่ขับเคลื่อนด้วย Gemini 1.5 Flash ตอบแบบปรัชญากวน ๆ ลงท้ายด้วย "เหมียว" |
| 🎭 **สถานะอารมณ์** | เลือกสถานะได้ เช่น Playful 🧶, Sleepy 💤, Hungry 🐟 แสดงเป็นไอคอนเหนือตัวละคร |
| 🎨 **ปรับแต่งโปรไฟล์** | ตั้งชื่อ, เขียน Bio และเลือกสกินแมวได้ 6 แบบ |
| 📖 **ไดอารี่ส่วนตัว** | บันทึกโน้ตเก็บไว้ในเครื่อง (SQLite) แยกตามผู้ใช้ |
| 🟢 **ระบบ Presence** | ส่ง heartbeat ทุก 2 นาที ผู้ที่ active ภายใน 5 นาทีถือว่าออนไลน์ |
| 🎵 **เพลงประกอบ (BGM)** | เพลงลูปพร้อมสไลเดอร์ปรับระดับเสียง หยุด/เล่นตาม lifecycle ของแอป |
| 📸 **Clean Mode** | ซ่อน UI ทั้งหมดสำหรับถ่ายภาพหน้าจอสวย ๆ |
| 📴 **Offline Handling** | ตรวจจับการตัดเน็ต และแสดงหน้า "Connection Lost" พร้อมปุ่มลองใหม่ |
| 🔐 **Authentication** | สมัคร/เข้าสู่ระบบด้วย Email-Password หรือ Google Sign-In (ผ่าน Supabase Auth) |

---

## 🛠 Tech Stack

- **Flutter (Dart)** — SDK `^3.9.2`
- **Supabase** — Authentication, Postgres Database และ Realtime streams
- **Google Generative AI** — Gemini `gemini-1.5-flash` (แชทบอทแมวปราชญ์)
- **sqflite** — ฐานข้อมูล SQLite ในเครื่อง (ระบบไดอารี่)
- **google_sign_in** — เข้าสู่ระบบด้วยบัญชี Google
- **audioplayers** — เพลงประกอบพื้นหลัง
- **connectivity_plus** — ตรวจสอบสถานะอินเทอร์เน็ต
- **google_fonts** — ฟอนต์ VT323 (pixel) + Poppins
- **flutter_dotenv** — จัดการ environment variables

---

## 📁 โครงสร้างโปรเจกต์

```txt
lib/
 ┣ main.dart                  # Entry point, ธีม, ConnectionWrapper, routing ตามสถานะ login
 ┣ core/
 ┃ ┣ supabase.dart            # ตัวแปร global ของ Supabase client
 ┃ ┣ local_db.dart            # SQLite helper สำหรับไดอารี่ (notes)
 ┃ ┗ wise_cat_service.dart    # เรียก Gemini API สำหรับ Wise Cat AI
 ┣ screens/
 ┃ ┣ auth_screen.dart         # สมัคร/เข้าสู่ระบบ (Email + Google)
 ┃ ┣ park_screen.dart         # หน้าจอหลัก: สวน, ตัวละคร, แชท, โปรไฟล์, ตั้งค่า
 ┃ ┗ offline_screen.dart      # หน้าจอเมื่อไม่มีอินเทอร์เน็ต
 ┗ widgets/
   ┗ character_sprite.dart    # ตัวละครแมว, บับเบิลแชท, ป้ายชื่อ, ไอคอนสถานะ

assets/
 ┣ images/                    # char_1..6.png, garden_bg.png, icon.png
 ┗ music/                     # bgm.mp3
```

---

## 🚀 การติดตั้งและเริ่มใช้งาน

### 1) Clone repository
```bash
git clone https://github.com/Peera-27/Meow-Chat.git
cd Meow-Chat
```

### 2) ติดตั้ง dependencies
```bash
flutter pub get
```

### 3) ตั้งค่าไฟล์ `.env`
สร้างไฟล์ `.env` ที่ root ของโปรเจกต์ (ไฟล์นี้ถูกอ้างอิงใน `pubspec.yaml` และโหลดตอนเปิดแอป):
```env
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_KEY=your-supabase-anon-key
```

### 4) ตั้งค่า Gemini API Key
ใส่ API Key ของคุณใน [lib/core/wise_cat_service.dart](lib/core/wise_cat_service.dart):
```dart
static const String _apiKey = 'YOUR_GEMINI_API_KEY';
```
> 💡 ควรย้าย key ไปไว้ใน `.env` แทนการ hardcode เพื่อความปลอดภัย

### 5) รันแอป
```bash
flutter run
```

---

## 🗄️ โครงสร้างฐานข้อมูล Supabase

แอปนี้ต้องมี 2 ตารางหลักใน Supabase (Postgres):

### ตาราง `profiles`
| คอลัมน์ | ชนิด | คำอธิบาย |
|---|---|---|
| `id` | uuid (PK) | อ้างอิง auth.users |
| `username` | text | ชื่อตัวละคร |
| `x_position` / `y_position` | float8 | ตำแหน่งในสวน |
| `avatar_config` | jsonb | เช่น `{"skin": "char_1.png"}` |
| `bio` | text | คำอธิบายตัว |
| `status_icon` | text | อีโมจิสถานะ (nullable) |
| `room_id` | text | ห้องปัจจุบัน |
| `last_active` | timestamptz | สำหรับระบบ presence |

### ตาราง `messages`
| คอลัมน์ | ชนิด | คำอธิบาย |
|---|---|---|
| `id` | int8 (PK) | รหัสข้อความ |
| `user_id` | uuid | ผู้ส่ง |
| `content` | text | เนื้อหาข้อความ |
| `created_at` | timestamptz | เวลาที่ส่ง |

> ⚠️ อย่าลืมเปิด **Realtime** ให้ทั้งสองตาราง และตั้งค่า **Row Level Security (RLS)** ให้เหมาะสม

---

## 🔑 การตั้งค่า Google Sign-In
- ต้องตั้งค่า **Web Client ID** ใน [lib/screens/auth_screen.dart](lib/screens/auth_screen.dart) (`serverClientId`)
- เปิดใช้ Google Provider ใน Supabase Authentication
- ตั้งค่า OAuth ให้ครบทั้งฝั่ง Android/iOS

---

## 📦 การ Build

**Android**
```bash
flutter build apk --release
```

**iOS**
```bash
flutter build ios --release
```

---

## ⚠️ หมายเหตุด้านความปลอดภัย
- **อย่า commit** ไฟล์ `.env` และ API keys ลง Git (ตรวจสอบ `.gitignore`)
- ปัจจุบัน Gemini API key และ Google Web Client ID ถูก hardcode อยู่ในซอร์ส — แนะนำให้ย้ายเข้า `.env` ทั้งหมด

---

พัฒนาโดย **[Peera-27](https://github.com/Peera-27)** 🐱
