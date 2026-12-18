import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class PhotoViewerScreen extends StatefulWidget {
  const PhotoViewerScreen({
    super.key,
    required this.assets,
    required this.initialIndex,
  });
  final List<AssetEntity> assets;
  final int initialIndex;

  @override
  State<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends State<PhotoViewerScreen> {
  late final List<AssetEntity> _list = List.of(widget.assets);
  late final PageController _controller =
      PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  AssetEntity get _current => _list[_index];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final ok = await confirmDialog(
      context,
      title: '사진 삭제',
      message: '이 사진을 휴대폰에서 삭제할까요?\n갤러리에서도 함께 지워져요.',
      ok: '삭제',
      danger: true,
    );
    if (!ok || !mounted) return;
    final state = context.read<AppState>();
    final id = _current.id;
    final n = await state.deleteAssets([id]);
    if (!mounted) return;
    if (n == 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('삭제가 취소됐어요')));
      return;
    }
    setState(() {
      _list.removeAt(_index);
      if (_index >= _list.length) _index = _list.length - 1;
    });
    if (_list.isEmpty) Navigator.pop(context);
  }

  void _showInfo() {
    final a = _current;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('사진 정보',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              _infoRow(Icons.event_rounded, '촬영일',
                  '${formatDate(a.createDateTime)} ${a.createDateTime.hour.toString().padLeft(2, '0')}:${a.createDateTime.minute.toString().padLeft(2, '0')}'),
              _infoRow(Icons.aspect_ratio_rounded, '크기',
                  '${a.width} × ${a.height}'),
              _infoRow(Icons.insert_drive_file_outlined, '파일',
                  a.title ?? '-'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.purple),
            const SizedBox(width: 12),
            SizedBox(
                width: 56,
                child: Text(label,
                    style: const TextStyle(color: AppColors.muted))),
            Expanded(
                child: Text(value,
                    style: const TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (_list.isEmpty) return const Scaffold(backgroundColor: Colors.black);
    final fav = context.select<AppState, bool>((s) => s.isFavorite(_current.id));
    final d = _current.createDateTime;

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.black38,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(formatDate(d),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700)),
            Text('${_index + 1} / ${_list.length}',
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _showInfo,
            icon: const Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: _list.length,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (context, i) {
          final a = _list[i];
          return InteractiveViewer(
            minScale: 1,
            maxScale: 5,
            child: Center(
              child: Image(
                image: AssetEntityImageProvider(
                  a,
                  isOriginal: false,
                  thumbnailSize: const ThumbnailSize(1600, 1600),
                ),
                fit: BoxFit.contain,
                gaplessPlayback: true,
                loadingBuilder: (context, child, progress) => progress == null
                    ? child
                    : const Center(
                        child: CircularProgressIndicator(color: AppColors.pink)),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: Container(
        color: Colors.black54,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _BarButton(
                  icon: fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  label: '즐겨찾기',
                  color: fav ? AppColors.pink : Colors.white,
                  onTap: () =>
                      context.read<AppState>().toggleFavorite(_current.id),
                ),
                _BarButton(
                  icon: Icons.add_photo_alternate_outlined,
                  label: '앨범에 추가',
                  onTap: () => showAddToAlbumSheet(context, [_current.id]),
                ),
                _BarButton(
                  icon: Icons.delete_outline_rounded,
                  label: '삭제',
                  onTap: _delete,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BarButton extends StatelessWidget {
  const _BarButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = Colors.white,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 4),
            Text(label,
                style: const TextStyle(color: Colors.white, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
