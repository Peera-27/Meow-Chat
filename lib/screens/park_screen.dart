import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';

import '../core/supabase.dart';
import '../widgets/character_sprite.dart';
import 'auth_screen.dart';
import '../core/local_db.dart';
import '../core/wise_cat_service.dart'; // ✨ Import บริการสมองแมว (ต้องสร้างไฟล์นี้ก่อนนะ)

class ParkPage extends StatefulWidget {
  const ParkPage({super.key});
  @override
  State<ParkPage> createState() => _ParkPageState();
}

class _ParkPageState extends State<ParkPage> with WidgetsBindingObserver {
  final myUserId = supabase.auth.currentUser?.id;
  final _msgController = TextEditingController();
  final _audioPlayer = AudioPlayer();

  final DateTime _appStartTime = DateTime.now().toUtc();
  Timer? _heartbeatTimer;

  Map<String, String> _activeBubbles = {};
  double _bgmVolume = 0.5;
  bool _showUI = true;
  String _currentRoom = 'Lobby';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkCurrentRoom();
    _subscribeToMessages();
    _playBGM();
    _startHeartbeat();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _audioPlayer.dispose();
    _heartbeatTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.paused) {
      _audioPlayer.pause();
    } else if (state == AppLifecycleState.resumed) {
      _audioPlayer.resume();
    }
  }

  // ===========================================================================
  // 😼 Wise Cat AI System (Gemini)
  // ===========================================================================
  void _talkToWiseCat() {
    final questionController = TextEditingController();
    String? answer;
    bool isThinking = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              backgroundColor: Colors.white,
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.purple[50],
                      shape: BoxShape.circle,
                    ),
                    child: const Text("😼", style: TextStyle(fontSize: 30)),
                  ),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "ท่านแมวปราชญ์",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "Gemini AI",
                        style: TextStyle(fontSize: 12, color: Colors.purple),
                      ),
                    ],
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (answer != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.purple[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.purple.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        answer!,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    )
                  else if (isThinking)
                    const Column(
                      children: [
                        CircularProgressIndicator(color: Colors.purple),
                        SizedBox(height: 10),
                        Text("กำลังเพ่งกระแสจิต..."),
                      ],
                    )
                  else
                    const Text(
                      "เจ้ามีคำถามอะไรจะถามข้ารึ? รีบถามมา ข้าจะนอน...",
                      style: TextStyle(color: Colors.grey),
                    ),

                  const SizedBox(height: 16),

                  if (!isThinking)
                    TextField(
                      controller: questionController,
                      decoration: InputDecoration(
                        hintText: "พิมพ์คำถาม...",
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                ],
              ),
              actions: [
                if (!isThinking)
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "ไม่กวนละ",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                if (!isThinking)
                  ElevatedButton(
                    onPressed: () async {
                      if (questionController.text.trim().isEmpty) return;

                      // 1. เริ่มคิด
                      setDialogState(() => isThinking = true);

                      // 2. เรียก API Gemini (ผ่าน WiseCatService)
                      // ⚠️ ถ้ายังไม่สร้างไฟล์ wise_cat_service.dart จะแดงตรงนี้
                      final result = await WiseCatService.chatWithCat(
                        questionController.text,
                      );

                      // 3. ตอบกลับ
                      setDialogState(() {
                        isThinking = false;
                        answer = result;
                        questionController.clear();
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                    ),
                    child: const Text(
                      "ส่งคำถาม",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  // ===========================================================================
  // 📖 Diary System (English UI)
  // ===========================================================================

  void _showWriteDiaryDialog() {
    final noteController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text("New Entry ✍️"),
          content: TextField(
            controller: noteController,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: "How was your day? Who did you meet?",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (noteController.text.trim().isNotEmpty) {
                  await LocalDB.instance.addNote(
                    myUserId!,
                    noteController.text.trim(),
                  );
                  if (mounted) {
                    Navigator.pop(context);
                    _showDiaryHistory();
                  }
                }
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  void _showDiaryHistory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.8,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "My Diary 📖",
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const Divider(height: 30),

                  Expanded(
                    child: FutureBuilder<List<Map<String, dynamic>>>(
                      future: LocalDB.instance.getNotesByUser(myUserId!),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final notes = snapshot.data ?? [];
                        if (notes.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.auto_stories_rounded,
                                  size: 80,
                                  color: Colors.grey[200],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  "No stories yet...",
                                  style: TextStyle(color: Colors.grey[400]),
                                ),
                                Text(
                                  "Tap below to write one!",
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return ListView.separated(
                          itemCount: notes.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final note = notes[index];
                            final date = DateTime.parse(
                              note['created_at'],
                            ).toLocal();
                            final dateStr =
                                "${date.day}/${date.month}/${date.year}";
                            final timeStr =
                                "${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";

                            return Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9F9F9),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.grey[200]!),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(16),
                                title: Text(
                                  note['content'],
                                  style: const TextStyle(
                                    fontSize: 16,
                                    height: 1.5,
                                  ),
                                ),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today_rounded,
                                        size: 12,
                                        color: Colors.grey[500],
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        "$dateStr • $timeStr",
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[500],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.redAccent,
                                  ),
                                  onPressed: () async {
                                    await LocalDB.instance.deleteNote(
                                      note['id'],
                                    );
                                    setModalState(() {});
                                  },
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _showWriteDiaryDialog();
                      },
                      icon: const Icon(Icons.edit_note_rounded),
                      label: const Text("Write New Entry"),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ===========================================================================
  // ⚙️ Core System
  // ===========================================================================

  Future<void> _deleteAccount() async {
    try {
      await supabase.from('profiles').delete().eq('id', myUserId!);
      _audioPlayer.stop();
      await supabase.auth.signOut();
      if (mounted) {
        Navigator.pop(context);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AuthPage()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Future<void> _checkCurrentRoom() async {
    try {
      final data = await supabase
          .from('profiles')
          .select('room_id')
          .eq('id', myUserId!)
          .single();
      if (data['room_id'] != null && mounted) {
        setState(() => _currentRoom = data['room_id']);
      }
    } catch (e) {
      debugPrint("Check room error: $e");
    }
  }

  void _showRoomSelector() {
    final roomController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text("Switch Room 🚪"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Join a specific room to meet your friends."),
              const SizedBox(height: 16),
              TextField(
                controller: roomController,
                decoration: const InputDecoration(
                  hintText: "e.g. Lobby, VIP, Beach",
                  prefixIcon: Icon(Icons.meeting_room_rounded),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                final newRoom = roomController.text.trim();
                if (newRoom.isNotEmpty) {
                  await supabase
                      .from('profiles')
                      .update({'room_id': newRoom})
                      .eq('id', myUserId!);
                  setState(() => _currentRoom = newRoom);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Welcome to $_currentRoom!")),
                  );
                }
              },
              child: const Text("Join Room"),
            ),
          ],
        );
      },
    );
  }

  void _showStatusSelector() {
    final statusList = [
      {'icon': '🧶', 'label': 'Playful', 'desc': 'Ready to play!'},
      {'icon': '📦', 'label': 'Hiding', 'desc': 'Do not disturb'},
      {'icon': '🥒', 'label': 'Shocked', 'desc': 'Omg!'},
      {'icon': '🐁', 'label': 'Hunting', 'desc': 'Focus Mode'},
      {'icon': '🐟', 'label': 'Hungry', 'desc': 'Need food'},
      {'icon': '💤', 'label': 'Sleepy', 'desc': 'AFK / Sleeping'},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "How are you feeling?",
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 130,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: statusList.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 16),
                  itemBuilder: (context, index) {
                    final item = statusList[index];
                    return GestureDetector(
                      onTap: () async {
                        await supabase
                            .from('profiles')
                            .update({'status_icon': item['icon']})
                            .eq('id', myUserId!);
                        if (mounted) Navigator.pop(context);
                      },
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.orange[50],
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.orange.withOpacity(0.3),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.orange.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Text(
                              item['icon']!,
                              style: const TextStyle(fontSize: 32),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            item['label']!,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            item['desc']!,
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const Divider(),
              TextButton.icon(
                onPressed: () async {
                  await supabase
                      .from('profiles')
                      .update({'status_icon': null})
                      .eq('id', myUserId!);
                  if (mounted) Navigator.pop(context);
                },
                icon: const Icon(Icons.clear, size: 18, color: Colors.grey),
                label: const Text(
                  "Clear Status",
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _playBGM() async {
    await _audioPlayer.setAudioContext(
      AudioContext(
        android: AudioContextAndroid(
          isSpeakerphoneOn: true,
          stayAwake: true,
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.media,
          audioFocus: AndroidAudioFocus.gain,
        ),
        iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
      ),
    );
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    await _audioPlayer.setVolume(_bgmVolume);
    await _audioPlayer.play(AssetSource('music/bgm.mp3'));
  }

  void _startHeartbeat() {
    _updateActivity();
    _heartbeatTimer = Timer.periodic(const Duration(minutes: 2), (timer) {
      _updateActivity();
    });
  }

  Future<void> _updateActivity() async {
    if (!mounted) return;
    try {
      await supabase
          .from('profiles')
          .update({'last_active': DateTime.now().toUtc().toIso8601String()})
          .eq('id', myUserId!);
    } catch (e) {
      debugPrint("Heartbeat error: $e");
    }
  }

  void _subscribeToMessages() {
    supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .order('created_at')
        .limit(1)
        .listen((data) {
          if (data.isNotEmpty && mounted) {
            final msg = data.last;
            final msgTime = DateTime.parse(msg['created_at']);
            if (msgTime.isBefore(_appStartTime)) return;
            setState(() => _activeBubbles[msg['user_id']] = msg['content']);
            Timer(const Duration(seconds: 6), () {
              if (mounted)
                setState(() => _activeBubbles.remove(msg['user_id']));
            });
          }
        });
  }

  Future<void> _sendMessage() async {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;
    _msgController.clear();
    await supabase.from('messages').insert({
      'user_id': myUserId,
      'content': text,
    });
    _updateActivity();
  }

  Future<void> _walkTo(TapUpDetails details) async {
    FocusScope.of(context).unfocus();
    final double headerHeight =
        MediaQuery.of(context).padding.top + kToolbarHeight;
    const double charHeight = 64.0;
    final double safeY = headerHeight + charHeight + 10;
    double targetY = details.localPosition.dy;
    if (targetY < safeY) targetY = safeY;
    await supabase
        .from('profiles')
        .update({
          'x_position': details.localPosition.dx,
          'y_position': targetY,
          'last_active': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', myUserId!);
  }

  void _showUserCard(Map<String, dynamic> user) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        shape: BoxShape.circle,
                      ),
                      child: Image.asset(
                        'assets/images/${user['avatar_config']?['skin'] ?? 'char_1.png'}',
                        width: 80,
                        height: 80,
                        fit: BoxFit.contain,
                      ),
                    ),
                    if (user['status_icon'] != null)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(blurRadius: 5, color: Colors.black12),
                            ],
                          ),
                          child: Text(
                            user['status_icon'],
                            style: const TextStyle(fontSize: 24),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  user['username'] ?? 'Unknown',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Text(
                        "BIO",
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        (user['bio'] == null || user['bio'].toString().isEmpty)
                            ? "No bio available."
                            : user['bio'],
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[800]),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[200],
                      foregroundColor: Colors.black87,
                      elevation: 0,
                    ),
                    child: const Text("Close"),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showProfileModal() async {
    final userData = await supabase
        .from('profiles')
        .select()
        .eq('id', myUserId!)
        .single();
    String currentSkin = userData['avatar_config']?['skin'] ?? 'char_1.png';
    final nameController = TextEditingController(text: userData['username']);
    final bioController = TextEditingController(text: userData['bio'] ?? '');
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final skins = [
              'char_1.png',
              'char_2.png',
              'char_3.png',
              'char_4.png',
              'char_5.png',
              'char_6.png',
            ];
            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: EdgeInsets.fromLTRB(
                24,
                24,
                24,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      "Edit Profile",
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 32),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF4CAF50),
                          width: 4,
                        ),
                      ),
                      child: Image.asset(
                        'assets/images/$currentSkin',
                        width: 80,
                        height: 80,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: "Display Name",
                        prefixIcon: Icon(Icons.person_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: bioController,
                      maxLength: 50,
                      decoration: const InputDecoration(
                        labelText: "Bio / Status",
                        hintText: "Say something nice...",
                        prefixIcon: Icon(Icons.edit_rounded),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Choose Avatar",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: skins.map((skin) {
                        final isSelected = skin == currentSkin;
                        return GestureDetector(
                          onTap: () => setModalState(() => currentSkin = skin),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF4CAF50).withOpacity(0.1)
                                  : Colors.grey[100],
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF4CAF50)
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Image.asset(
                              'assets/images/$skin',
                              width: 50,
                              height: 50,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          await supabase
                              .from('profiles')
                              .update({
                                'username': nameController.text.trim(),
                                'bio': bioController.text.trim(),
                                'avatar_config': {'skin': currentSkin},
                              })
                              .eq('id', myUserId!);
                          if (mounted) Navigator.pop(context);
                        },
                        child: const Text("Save Changes"),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showSettingsModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Settings",
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _bgmVolume == 0
                              ? Icons.volume_off_rounded
                              : Icons.volume_up_rounded,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Music Volume",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Slider(
                                value: _bgmVolume,
                                activeColor: const Color(0xFF4CAF50),
                                inactiveColor: Colors.grey[200],
                                onChanged: (value) {
                                  setModalState(() => _bgmVolume = value);
                                  _audioPlayer.setVolume(value);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      "Clean Mode",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text("Hide UI for screenshots"),
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        color: Colors.green,
                      ),
                    ),
                    activeColor: const Color(0xFF4CAF50),
                    value: !_showUI,
                    onChanged: (val) {
                      setModalState(() => _showUI = !val);
                      setState(() {});
                    },
                  ),
                  const Divider(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        _audioPlayer.stop();
                        await supabase.auth.signOut();
                        if (mounted) {
                          Navigator.pop(context);
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => const AuthPage()),
                          );
                        }
                      },
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: Colors.black54,
                      ),
                      label: const Text(
                        "Logout",
                        style: TextStyle(color: Colors.black87),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text("Delete Account?"),
                            content: const Text(
                              "This action cannot be undone. All your data will be lost.",
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text("Cancel"),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  _deleteAccount();
                                },
                                child: const Text(
                                  "Delete",
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.delete_forever_rounded,
                        color: Colors.redAccent,
                      ),
                      label: const Text(
                        "Delete Account",
                        style: TextStyle(color: Colors.redAccent),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      extendBodyBehindAppBar: true,
      appBar: _showUI
          ? AppBar(
              backgroundColor: Colors.white.withOpacity(0.85),
              elevation: 0,
              toolbarHeight: 70,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
              ),
              title: GestureDetector(
                onTap: _showRoomSelector,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _currentRoom,
                        style: GoogleFonts.poppins(
                          color: Colors.black87,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Colors.black54,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
              centerTitle: true,
              actions: [
                IconButton(
                  icon: const Icon(
                    Icons.book_rounded,
                    color: Color(0xFF795548),
                    size: 28,
                  ),
                  onPressed: _showDiaryHistory,
                ),
                IconButton(
                  icon: const Icon(
                    Icons.add_reaction_rounded,
                    color: Colors.black87,
                    size: 28,
                  ),
                  onPressed: _showStatusSelector,
                ),
                IconButton(
                  icon: const Icon(
                    Icons.account_circle_rounded,
                    color: Colors.black87,
                    size: 28,
                  ),
                  onPressed: _showProfileModal,
                ),
                IconButton(
                  icon: const Icon(
                    Icons.settings_rounded,
                    color: Colors.black87,
                  ),
                  onPressed: _showSettingsModal,
                ),
                const SizedBox(width: 8),
              ],
            )
          : null,
      floatingActionButton: !_showUI
          ? FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white.withOpacity(0.8),
              elevation: 0,
              onPressed: _showSettingsModal,
              child: const Icon(Icons.settings, color: Colors.black87),
            )
          : null,
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: supabase
                  .from('profiles')
                  .stream(primaryKey: ['id'])
                  .eq('room_id', _currentRoom),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.green),
                  );
                final allUsers = snapshot.data!;
                final onlineUsers = allUsers.where((user) {
                  if (user['last_active'] == null) return true;
                  final lastActive = DateTime.parse(user['last_active']);
                  return DateTime.now()
                          .toUtc()
                          .difference(lastActive)
                          .inMinutes <
                      5;
                }).toList();

                return GestureDetector(
                  onTapUp: _walkTo,
                  child: Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: const BoxDecoration(
                      color: Color(0xFFC8E6C9),
                      image: DecorationImage(
                        image: AssetImage('assets/images/garden_bg.png'),
                        fit: BoxFit.cover,
                        opacity: 0.5,
                      ),
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // ✨✨✨ NPC แมวปราชญ์ (ยืนรออยู่ในสวนแล้ว!) ✨✨✨
                        Positioned(
                          left: 100, // ปรับตำแหน่ง X ตามชอบ
                          top: 150, // ปรับตำแหน่ง Y ตามชอบ
                          child: GestureDetector(
                            onTap: _talkToWiseCat,
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.8),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.purple),
                                  ),
                                  child: const Text(
                                    "คุยกับข้าสิ",
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.purpleAccent,
                                        blurRadius: 20,
                                        spreadRadius: -5,
                                      ),
                                    ],
                                  ),
                                  child: const Text(
                                    "😼",
                                    style: TextStyle(fontSize: 60),
                                  ), // หรือใส่รูป Image.asset แทน Emoji
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Render ผู้เล่นคนอื่นๆ
                        for (final user in onlineUsers)
                          CharacterSprite(
                            key: ValueKey(user['id']),
                            username: user['username'] ?? 'User',
                            targetX: (user['x_position'] ?? 0).toDouble(),
                            targetY: (user['y_position'] ?? 0).toDouble(),
                            isMe: user['id'] == myUserId,
                            currentMessage: _activeBubbles[user['id']],
                            skinAsset:
                                user['avatar_config']?['skin'] ?? 'char_1.png',
                            showUI: _showUI,
                            statusIcon: user['status_icon'],
                            onTap: () => _showUserCard(user),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (_showUI)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _msgController,
                        decoration: InputDecoration(
                          hintText: "Say something...",
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                          ),
                          suffixIcon: IconButton(
                            onPressed: _sendMessage,
                            icon: const Icon(
                              Icons.send_rounded,
                              color: Color(0xFF4CAF50),
                            ),
                          ),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
