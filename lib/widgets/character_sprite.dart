import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CharacterSprite extends StatefulWidget {
  final String username;
  final double targetX;
  final double targetY;
  final bool isMe;
  final String? currentMessage;
  final String skinAsset;
  final VoidCallback onTap;
  final bool showUI;
  final String? statusIcon; // ✨ 1. เพิ่มตัวรับค่าไอคอน

  const CharacterSprite({
    super.key,
    required this.username,
    required this.targetX,
    required this.targetY,
    required this.isMe,
    this.currentMessage,
    required this.skinAsset,
    required this.onTap,
    this.showUI = true,
    this.statusIcon, // ✨ 2. รับค่าเข้ามา
  });

  @override
  State<CharacterSprite> createState() => _CharacterSpriteState();
}

class _CharacterSpriteState extends State<CharacterSprite> {
  bool isFacingRight = true;

  @override
  void didUpdateWidget(covariant CharacterSprite oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.targetX > oldWidget.targetX) {
      isFacingRight = true;
    } else if (widget.targetX < oldWidget.targetX) {
      isFacingRight = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOutQuad,
      left: widget.targetX - 32,
      top: widget.targetY - 64,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Column(
          children: [
            // ✨ 3. แสดงไอคอนของเล่น (อยู่บนสุด)
            if (widget.showUI && widget.statusIcon != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))]
                  ),
                  child: Text(
                    widget.statusIcon!,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),

            // Chat Bubble
            if (widget.showUI && widget.currentMessage != null)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                constraints: const BoxConstraints(maxWidth: 160),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))
                  ],
                ),
                child: Text(
                  widget.currentMessage!,
                  style: GoogleFonts.vt323(color: Colors.black87, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),

            // ป้ายชื่อ
            if (widget.showUI)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(12),
                  border: widget.isMe ? Border.all(color: const Color(0xFF69F0AE), width: 1.5) : null,
                ),
                child: Text(
                  widget.username,
                  style: GoogleFonts.vt323(
                    color: widget.isMe ? const Color(0xFF69F0AE) : Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            // ตัวละคร
            Transform.scale(
              scaleX: isFacingRight ? 1 : -1,
              child: Image.asset(
                'assets/images/${widget.skinAsset}',
                width: 64,
                height: 64,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.person, size: 64, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}