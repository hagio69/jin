import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'photo_viewer_screen.dart';

class TimelineScreen extends StatelessWidget {
  const TimelineScreen({super.key});

  void _open(BuildContext context, List<AssetEntity> list, int index) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PhotoViewerScreen(assets: list, initialIndex: index),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final groups = s.monthGroups;
    final memories = s.todayMemories;

    return RefreshIndicator(
      color: AppColors.pink,
      onRefresh: s.loadAssets,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: GradientHeader(
              title: '추억앨범',
              subtitle: s.isLoading && s.assets.isEmpty
                  ? '사진을 불러오는 중…'
                  : '사진 ${s.assets.length}장 · 앨범 ${s.albums.length}개 · 즐겨찾기 ${s.favorites.length}',
              trailing: s.isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white),
                    )
                  : Image.asset('assets/images/heart.png', width: 44),
            ),
          ),
          if (s.limitedAccess)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Material(
                  color: AppColors.softPink,
                  borderRadius: BorderRadius.circular(16),
                  child: ListTile(
                    leading: const Icon(Icons.info_outline_rounded,
                        color: AppColors.hotPink),
                    title: const Text('일부 사진만 접근할 수 있어요',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text('탭해서 모든 사진 접근을 허용해 주세요'),
                    onTap: () => PhotoManager.openSetting(),
                  ),
                ),
              ),
            ),
          if (memories.isNotEmpty)
            SliverToBoxAdapter(
              child: _MemoriesCard(
                memories: memories,
                onTap: (i) => _open(context, memories, i),
              ),
            ),
          if (groups.isEmpty && !s.isLoading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyView(
                icon: Icons.photo_outlined,
                title: '아직 사진이 없어요',
                message: '아래 카메라 버튼으로 첫 추억을 남겨보세요',
              ),
            ),
          for (final g in groups) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                child: Row(
                  children: [
                    Text(g.label,
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                            letterSpacing: -0.4)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.softPink,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('${g.assets.length}',
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.hotPink)),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => PhotoTile(
                    asset: g.assets[i],
                    onTap: () => _open(context, g.assets, i),
                    onLongPress: () =>
                        showAddToAlbumSheet(context, [g.assets[i].id]),
                  ),
                  childCount: g.assets.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                ),
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 110)),
        ],
      ),
    );
  }
}

class _MemoriesCard extends StatelessWidget {
  const _MemoriesCard({required this.memories, required this.onTap});
  final List<AssetEntity> memories;
  final void Function(int index) onTap;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          gradient: AppColors.main,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const GradientText('✨ 몇 년 전 오늘',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w900)),
                  const Spacer(),
                  Text('${now.month}월 ${now.day}일 · ${memories.length}장',
                      style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 150,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: memories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, i) {
                    final a = memories[i];
                    final yearsAgo = now.year - a.createDateTime.year;
                    return GestureDetector(
                      onTap: () => onTap(i),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: SizedBox(
                          width: 118,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              AssetThumb(a, size: 360),
                              const DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [Colors.transparent, Colors.black54],
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 10,
                                bottom: 10,
                                child: Text('$yearsAgo년 전',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
