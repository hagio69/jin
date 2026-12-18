import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'album_detail_screen.dart';

class AlbumsScreen extends StatelessWidget {
  const AlbumsScreen({super.key});

  Future<void> _newAlbum(BuildContext context) async {
    final name = await showNameDialog(context, title: '새 앨범');
    if (name == null || !context.mounted) return;
    final album = context.read<AppState>().createAlbum(name);
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => AlbumDetailScreen(albumId: album.id)));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final favs = s.favoriteAssets;

    final cards = <Widget>[
      _AlbumCard(
        title: '즐겨찾기',
        count: favs.length,
        cover: favs.isEmpty ? null : favs.first,
        gradient: AppColors.main,
        icon: Icons.favorite_rounded,
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => const AlbumDetailScreen(albumId: null))),
      ),
      for (final a in s.albums)
        _AlbumCard(
          title: a.name,
          count: s.assetsOf(a).length,
          cover: s.assetsOf(a).firstOrNull,
          gradient: AppColors.albumGradients[
              a.colorIndex % AppColors.albumGradients.length],
          icon: Icons.photo_album_rounded,
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => AlbumDetailScreen(albumId: a.id))),
        ),
      _NewAlbumCard(onTap: () => _newAlbum(context)),
    ];

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: GradientHeader(
            title: '앨범',
            subtitle: '나만의 추억 모음 ${s.albums.length}개',
            trailing: IconButton.filled(
              style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.25)),
              onPressed: () => _newAlbum(context),
              icon: const Icon(Icons.add_rounded, color: Colors.white),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 110),
          sliver: SliverGrid(
            delegate: SliverChildListDelegate(cards),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.82,
            ),
          ),
        ),
      ],
    );
  }
}

class _AlbumCard extends StatelessWidget {
  const _AlbumCard({
    required this.title,
    required this.count,
    required this.cover,
    required this.gradient,
    required this.icon,
    required this.onTap,
  });
  final String title;
  final int count;
  final AssetEntity? cover;
  final LinearGradient gradient;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.purple.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (cover != null)
                AssetThumb(cover!, size: 500)
              else
                DecoratedBox(
                  decoration: BoxDecoration(gradient: gradient),
                  child: Icon(icon,
                      size: 48, color: Colors.white.withValues(alpha: 0.6)),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      gradient.colors.first.withValues(alpha: 0.85),
                    ],
                    stops: const [0.45, 1],
                  ),
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(icon, size: 16, color: Colors.white),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text('$count장',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NewAlbumCard extends StatelessWidget {
  const _NewAlbumCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
              color: AppColors.purple.withValues(alpha: 0.25), width: 1.5),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle_rounded, size: 44, color: AppColors.purple),
            SizedBox(height: 8),
            Text('새 앨범',
                style: TextStyle(
                    fontWeight: FontWeight.w700, color: AppColors.purple)),
          ],
        ),
      ),
    );
  }
}
