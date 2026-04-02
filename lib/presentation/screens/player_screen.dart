import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/models/player.dart';
import '../providers/player_provider.dart';
import '../widgets/player_card.dart';

import '../screens/game_setup_screen.dart';

// ---------------- VIEW MODE ----------------
enum ViewMode { grid, list }

final viewModeProvider = StateProvider((ref) => ViewMode.grid);

class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final players = ref.watch(playerProvider);
    final viewMode = ref.watch(viewModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Quản lý người chơi"),
        actions: [
          IconButton(
            icon: const Icon(Icons.play_arrow),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GameSetupScreen()),
              );
            },
          ),
          IconButton(
            icon: Icon(
              viewMode == ViewMode.grid
                  ? Icons.view_list
                  : Icons.grid_view,
            ),
            onPressed: () {
              ref.read(viewModeProvider.notifier).state =
                  viewMode == ViewMode.grid
                      ? ViewMode.list
                      : ViewMode.grid;
            },
          )
        ],
      ),
      body: viewMode == ViewMode.grid
          ? _buildGrid(players, ref)
          : _buildList(players, ref),
          
      // 🔥 FOOTER
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: players.isEmpty
              ? null
              : () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const GameSetupScreen()),
                  );
                },
          child: const Text("Tiếp tục"),
        ),
      ),

    );
  }

  // ---------------- GRID ----------------
  Widget _buildGrid(List<Player> players, WidgetRef ref) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: players.length + 1,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.8,
      ),
      itemBuilder: (context, index) {
        if (index == players.length) {
          return _AddCard(onTap: () {
            _showPlayerDialog(context, ref);
          });
        }

        final player = players[index];

        return PlayerCard(
          player: player,
          onDelete: () =>
              ref.read(playerProvider.notifier).removePlayer(player.id),
          onTap: () => _showPlayerDialog(context, ref, player: player),
        );
      },
    );
  }

  // ---------------- LIST ----------------
  Widget _buildList(List<Player> players, WidgetRef ref) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: players.length + 1,
      itemBuilder: (context, index) {
        if (index == players.length) {
          return _AddListItem(
            onTap: () => _showPlayerDialog(context, ref),
          );
        }

        final player = players[index];

        return FutureBuilder<String?>(
          future: _getFullPath(player.avatarFileName),
          builder: (context, snapshot) {
            final path = snapshot.data;
            final file =
                path != null ? File(path) : null;

            final exists = file?.existsSync() ?? false;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                tileColor: Colors.grey[900],
                leading: exists
                    ? ClipOval(
                        child: Image.file(
                          file!,
                          key: ValueKey(path),
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                        ),
                      )
                    : const CircleAvatar(
                        child: Icon(Icons.person),
                      ),
                title: Text(player.name),
                trailing: IconButton(
                  icon:
                      const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    ref
                        .read(playerProvider.notifier)
                        .removePlayer(player.id);
                  },
                ),
                onTap: () =>
                    _showPlayerDialog(context, ref, player: player),
              ),
            );
          },
        );
      },
    );
  }

  // ---------------- BUILD PATH ----------------
  Future<String?> _getFullPath(String? fileName) async {
    if (fileName == null) return null;
    final dir = await getApplicationDocumentsDirectory();
    return "${dir.path}/$fileName";
  }

  // ---------------- DIALOG ----------------

  Future<void> _showPlayerDialog(
    BuildContext context,
    WidgetRef ref, {
    Player? player,
  }) async {
    final nameController =
        TextEditingController(text: player?.name ?? "");
    String? newAvatarPath;
    String? oldAvatarFileName = player?.avatarFileName;
    String? oldFullPath;

    final picker = ImagePicker();

    Future<void> loadOldPath() async {
      if (oldAvatarFileName == null) return;
      final dir = await getApplicationDocumentsDirectory();
      oldFullPath = "${dir.path}/$oldAvatarFileName";
    }

    await loadOldPath();

    await showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(player == null
                  ? "Thêm người chơi"
                  : "Chỉnh sửa"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(40),
                    onTap: () async {
                      final file = await picker.pickImage(
                        source: ImageSource.gallery,
                      );

                      if (file != null) {
                        setState(() {
                          newAvatarPath = file.path;
                        });
                      }
                    },
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // 🔥 AVATAR
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.grey[800],
                          child: ClipOval(
                            child: newAvatarPath != null
                                ? Image.file(
                                    File(newAvatarPath!),
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                  )
                                : (oldFullPath != null &&
                                      File(oldFullPath!).existsSync())
                                ? Image.file(
                                    File(oldFullPath!),
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(Icons.person, size: 40),
                          ),
                        ),

                        // 🔥 ICON CAMERA (overlay)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 1),
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameController,
                    decoration:
                        const InputDecoration(hintText: "Tên"),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Huỷ"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    if (name.isEmpty) return;

                    if (player == null) {
                      await ref
                          .read(playerProvider.notifier)
                          .addPlayer(name, newAvatarPath);
                    } else {
                      await ref
                          .read(playerProvider.notifier)
                          .updatePlayer(
                            player.copyWith(name: name),
                            newAvatarPath, // 🔥 FIX
                          );
                    }

                    Navigator.pop(context);
                  },
                  child: const Text("Lưu"),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// ---------------- ADD GRID ----------------
class _AddCard extends StatelessWidget {
  final VoidCallback onTap;

  const _AddCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white24),
        ),
        child: const Center(
          child: Icon(Icons.add, size: 40),
        ),
      ),
    );
  }
}

// ---------------- ADD LIST ----------------
class _AddListItem extends StatelessWidget {
  final VoidCallback onTap;

  const _AddListItem({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      tileColor: Colors.grey[850],
      leading: const Icon(Icons.add),
      title: const Text("Thêm người chơi"),
      onTap: onTap,
    );
  }
}