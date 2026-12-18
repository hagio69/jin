import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// 삭제 후보 확인 → 한 번에 삭제
class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key});

  Future<void> _deleteAll(BuildContext context) async {
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    final count = state.trashIds.length;
    final ok = await confirmDialog(
      context,
      title: '$count장 삭제',
      message: '삭제 후보 사진을 휴대폰에서 지울까요?\n'
          'Android 11 이상은 시스템 확인 창이 한 번 더 떠요.',
      ok: '삭제하기',
      danger: true,
    );
    if (!ok) return;
    final n = await state.emptyTrash();
    messenger.showSnackBar(SnackBar(
        content: Text(n > 0 ? '$n장을 정리했어요 ✨' : '삭제가 취소됐어요')));
    if (n > 0 && context.mounted && state.trashIds.isEmpty) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final list = s.trashAssets;
    return Scaffold(
      appBar: AppBar(title: Text('삭제 후보 ${list.length}장')),
      body: list.isEmpty
          ? const EmptyView(
              icon: Icons.check_circle_outline_rounded,
              title: '삭제 후보가 없어요')
          : Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: Text('사진을 탭하면 삭제 후보에서 빠져요 (보관으로 이동)',
                      style: TextStyle(color: AppColors.muted)),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: list.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 5,
                      crossAxisSpacing: 5,
                    ),
                    itemBuilder: (context, i) => PhotoTile(
                      asset: list[i],
                      onTap: () {
                        s.restoreFromTrash(list[i].id);
                        s.markKeep(list[i].id);
                      },
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                    child: SizedBox(
                      width: double.infinity,
                      child: GradientButton(
                        label: '${list.length}장 모두 삭제',
                        icon: Icons.delete_forever_rounded,
                        onPressed: () => _deleteAll(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
