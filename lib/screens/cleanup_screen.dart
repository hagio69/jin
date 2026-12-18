import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'trash_screen.dart';

/// 스와이프 정리: 왼쪽 = 삭제 후보, 오른쪽 = 보관
class CleanupScreen extends StatefulWidget {
  const CleanupScreen({super.key});

  @override
  State<CleanupScreen> createState() => _CleanupScreenState();
}

class _CleanupScreenState extends State<CleanupScreen> {
  bool _oldestFirst = true;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final queue = s.cleanupQueue(oldestFirst: _oldestFirst);
    final top = queue.isNotEmpty ? queue[0] : null;
    final next = queue.length > 1 ? queue[1] : null;

    return Column(
      children: [
        GradientHeader(
          title: '사진 정리',
          subtitle: '왼쪽으로 밀면 삭제 후보, 오른쪽으로 밀면 보관',
          child: Row(
            children: [
              _Stat(label: '남은 사진', value: queue.length),
              _Stat(label: '보관', value: s.keptIds.length),
              _Stat(label: '삭제 후보', value: s.trashIds.length),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('오래된 사진부터'),
                selected: _oldestFirst,
                selectedColor: AppColors.softPink,
                onSelected: (_) => setState(() => _oldestFirst = true),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('최근 사진부터'),
                selected: !_oldestFirst,
                selectedColor: AppColors.softPink,
                onSelected: (_) => setState(() => _oldestFirst = false),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: top == null
                ? EmptyView(
                    icon: Icons.celebration_rounded,
                    title: s.assets.isEmpty ? '정리할 사진이 없어요' : '모두 정리했어요! 🎉',
                    message: s.trashIds.isEmpty
                        ? '깔끔해진 앨범을 즐겨보세요'
                        : '아래 버튼으로 삭제 후보를 비워주세요',
                  )
                : Stack(
                    children: [
                      if (next != null)
                        Positioned.fill(
                          child: Transform.scale(
                            scale: 0.94,
                            child: Opacity(
                                opacity: 0.7, child: _PhotoCard(asset: next)),
                          ),
                        ),
                      Positioned.fill(
                        child: Dismissible(
                          key: ValueKey('clean_${top.id}'),
                          direction: DismissDirection.horizontal,
                          background: const _SwipeHint(
                            alignment: Alignment.centerLeft,
                            color: Color(0xFF8B5CF6),
                            icon: Icons.favorite_rounded,
                            label: '보관',
                          ),
                          secondaryBackground: const _SwipeHint(
                            alignment: Alignment.centerRight,
                            color: AppColors.hotPink,
                            icon: Icons.delete_rounded,
                            label: '삭제 후보',
                          ),
                          onDismissed: (dir) {
                            if (dir == DismissDirection.endToStart) {
                              s.markTrash(top.id);
                            } else {
                              s.markKeep(top.id);
                            }
                          },
                          child: _PhotoCard(asset: top),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _RoundButton(
                icon: Icons.close_rounded,
                color: AppColors.hotPink,
                onTap: top == null ? null : () => s.markTrash(top.id),
              ),
              _RoundButton(
                icon: Icons.undo_rounded,
                color: AppColors.muted,
                small: true,
                onTap: s.canUndo ? s.undoLast : null,
              ),
              _RoundButton(
                icon: Icons.favorite_rounded,
                color: AppColors.purple,
                onTap: top == null ? null : () => s.markKeep(top.id),
              ),
            ],
          ),
        ),
        if (s.trashIds.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
            child: SizedBox(
              width: double.infinity,
              child: GradientButton(
                label: '삭제 후보 ${s.trashIds.length}장 확인하기',
                icon: Icons.delete_sweep_rounded,
                height: 50,
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const TrashScreen())),
              ),
            ),
          )
        else
          const SizedBox(height: 12),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text('$value',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900)),
            Text(label,
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85), fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _PhotoCard extends StatelessWidget {
  const _PhotoCard({required this.asset});
  final AssetEntity asset;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.purple.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          fit: StackFit.expand,
          children: [
            AssetThumb(asset, size: 900),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black54],
                  stops: [0.6, 1],
                ),
              ),
            ),
            Positioned(
              left: 18,
              bottom: 16,
              child: Text(
                formatDate(asset.createDateTime),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwipeHint extends StatelessWidget {
  const _SwipeHint({
    required this.alignment,
    required this.color,
    required this.icon,
    required this.label,
  });
  final Alignment alignment;
  final Color color;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(28),
      ),
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 44),
          const SizedBox(height: 6),
          Text(label,
              style: TextStyle(color: color, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.small = false,
  });
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final size = small ? 48.0 : 64.0;
    return Opacity(
      opacity: onTap == null ? 0.4 : 1,
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        elevation: 4,
        shadowColor: color.withValues(alpha: 0.3),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, color: color, size: small ? 24 : 32),
          ),
        ),
      ),
    );
  }
}
