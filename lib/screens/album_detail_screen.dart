import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'photo_picker_screen.dart';
import 'photo_viewer_screen.dart';

/// albumId 가 null 이면 즐겨찾기 앨범
class AlbumDetailScreen extends StatelessWidget {
  const AlbumDetailScreen({super.key, required this.albumId});
  final String? albumId;

  Future<void> _addPhotos(BuildContext context) async {
    final state = context.read<AppState>();
    final ids = await Navigator.of(context).push<List<String>>(
      MaterialPageRoute(builder: (_) => const PhotoPickerScreen()),
    );
    if (ids == null || ids.isEmpty) return;
    if (albumId == null) {
      for (final id in ids) {
        if (!state.isFavorite(id)) state.toggleFavorite(id);
      }
    } else {
      state.addToAlbum(albumId!, ids);
    }
  }

  Future<void> _menu(BuildContext context, String action) async {
    final state = context.read<AppState>();
    final album = state.albumById(albumId!);
    if (album == null) return;
    if (action == 'rename') {
      final name =
          await showNameDialog(context, title: '앨범 이름 변경', initial: album.name);
      if (name != null) state.renameAlbum(album.id, name);
    } else if (action == 'delete') {
      final ok = await confirmDialog(context,
          title: '앨범 삭제',
          message: '"${album.name}" 앨범을 삭제할까요?\n사진 원본은 지워지지 않아요.',
          ok: '삭제',
          danger: true);
      if (ok && context.mounted) {
        Navigator.pop(context);
        state.deleteAlbum(album.id);
      }
    }
  }

  void _removeSheet(BuildContext context, String assetId) {
    final state = context.read<AppState>();
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: ListTile(
          leading: const Icon(Icons.remove_circle_outline_rounded,
              color: AppColors.hotPink),
          title: Text(albumId == null ? '즐겨찾기 해제' : '앨범에서 빼기'),
          subtitle: const Text('사진 원본은 그대로 남아요'),
          onTap: () {
            if (albumId == null) {
              state.toggleFavorite(assetId);
            } else {
              state.removeFromAlbum(albumId!, [assetId]);
            }
            Navigator.pop(ctx);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final album = albumId == null ? null : s.albumById(albumId!);
    if (albumId != null && album == null) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final assets = album == null ? s.favoriteAssets : s.assetsOf(album);
    final title = album?.name ?? '즐겨찾기';
    final gradient = album == null
        ? AppColors.main
        : AppColors.albumGradients[
            album.colorIndex % AppColors.albumGradients.length];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 150,
            foregroundColor: Colors.white,
            backgroundColor: gradient.colors.first,
            actions: [
              if (album != null)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
                  onSelected: (v) => _menu(context, v),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'rename', child: Text('이름 변경')),
                    PopupMenuItem(value: 'delete', child: Text('앨범 삭제')),
                  ],
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.only(start: 56, bottom: 14),
              title: Text('$title · ${assets.length}',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w800)),
              background: DecoratedBox(
                decoration: BoxDecoration(gradient: gradient),
              ),
            ),
          ),
          if (assets.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyView(
                icon: album == null
                    ? Icons.favorite_border_rounded
                    : Icons.photo_album_outlined,
                title: album == null ? '즐겨찾기한 사진이 없어요' : '앨범이 비어 있어요',
                message: '아래 버튼으로 사진을 담아보세요',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 110),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => PhotoTile(
                    asset: assets[i],
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) =>
                          PhotoViewerScreen(assets: assets, initialIndex: i),
                    )),
                    onLongPress: () => _removeSheet(context, assets[i].id),
                  ),
                  childCount: assets.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 5,
                  crossAxisSpacing: 5,
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.pink,
        foregroundColor: Colors.white,
        onPressed: () => _addPhotos(context),
        icon: const Icon(Icons.add_photo_alternate_rounded),
        label: const Text('사진 담기',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}
