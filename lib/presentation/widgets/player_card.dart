import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../../domain/models/player.dart';

class PlayerCard extends StatefulWidget {
  final Player player;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const PlayerCard({
    super.key,
    required this.player,
    required this.onDelete,
    required this.onTap,
  });

  @override
  State<PlayerCard> createState() => _PlayerCardState();
}

class _PlayerCardState extends State<PlayerCard> {
  String? fullPath;

  @override
  void initState() {
    super.initState();
    _loadPath();
  }

  @override
  void didUpdateWidget(covariant PlayerCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.player.avatarFileName != widget.player.avatarFileName) {
      _loadPath(); // 🔥 reload khi avatar đổi
    }
  }

  Future<void> _loadPath() async {
    final dir = await getApplicationDocumentsDirectory();

    setState(() {
      fullPath = widget.player.avatarFileName != null
          ? "${dir.path}/${widget.player.avatarFileName}"
          : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final file = fullPath != null ? File(fullPath!) : null;
    final exists = file?.existsSync() ?? false;

    return GestureDetector(
      onTap: widget.onTap,
      child: Stack(
        children: [
          // 🔥 CARD
          SizedBox.expand(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Center(
                      child: exists
                          ? ClipOval(
                              child: Image.file(
                                file!,
                                key: ValueKey(fullPath),
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                              ),
                            )
                          : const Icon(Icons.person, size: 40),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.player.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),

          // 🔥 NÚT XOÁ (TRẢ LẠI)
          Positioned(
            top: 6,
            right: 6,
            child: GestureDetector(
              onTap: widget.onDelete,
              child: const CircleAvatar(
                radius: 12,
                backgroundColor: Colors.red,
                child: Icon(
                  Icons.close,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}