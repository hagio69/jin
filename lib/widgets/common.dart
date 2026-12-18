import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme.dart';

/// 갤러리 썸네일
class AssetThumb extends StatelessWidget {
  const AssetThumb(this.asset, {super.key, this.size = 300, this.fit = BoxFit.cover});
  final AssetEntity asset;
  final int size;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image(
      image: AssetEntityImageProvider(
        asset,
        isOriginal: false,
        thumbnailSize: ThumbnailSize.square(size),
      ),
      fit: fit,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) => Container(
        color: AppColors.softPink,
        child: const Icon(Icons.broken_image_rounded, color: AppColors.muted),
      ),
      frameBuilder: (context, child, frame, sync) {
        if (sync || frame != null) return child;
        return Container(color: const Color(0xFFEDE7F8));
      },
    );
  }
}

/// 그리드 타일 (즐겨찾기 표시 · 선택 표시)
class PhotoTile extends StatelessWidget {
  const PhotoTile({
    super.key,
    required this.asset,
    this.onTap,
    this.onLongPress,
    this.selected,
  });
  final AssetEntity asset;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool? selected; // null 이면 선택 모드 아님

  @override
  Widget build(BuildContext context) {
    final fav = context.select<AppState, bool>((s) => s.isFavorite(asset.id));
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          fit: StackFit.expand,
          children: [
            AssetThumb(asset),
            if (fav)
              const Positioned(
                right: 4,
                bottom: 4,
                child: Icon(Icons.favorite_rounded,
                    size: 16, color: Colors.white,
                    shadows: [Shadow(blurRadius: 6, color: Colors.black45)]),
              ),
            if (selected != null)
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  color: selected! ? AppColors.purple.withValues(alpha: 0.35) : null,
                  border: selected!
                      ? Border.all(color: AppColors.pink, width: 3)
                      : null,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.topRight,
                padding: const EdgeInsets.all(5),
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: selected! ? AppColors.main : null,
                    color: selected! ? null : Colors.black26,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: selected!
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 보라→핑크 그라데이션 버튼
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = 54,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppColors.main,
          borderRadius: BorderRadius.circular(height / 2),
          boxShadow: [
            BoxShadow(
              color: AppColors.pink.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(height / 2),
            onTap: onPressed,
            child: SizedBox(
              height: height,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 그라데이션 글자
class GradientText extends StatelessWidget {
  const GradientText(this.text, {super.key, required this.style});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (r) => AppColors.main.createShader(r),
      child: Text(text, style: style),
    );
  }
}

/// 화면 상단 그라데이션 헤더
class GradientHeader extends StatelessWidget {
  const GradientHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.child,
  });
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      padding: EdgeInsets.fromLTRB(22, top + 18, 16, 24),
      decoration: const BoxDecoration(
        gradient: AppColors.main,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.8,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          if (child != null) ...[const SizedBox(height: 18), child!],
        ],
      ),
    );
  }
}

/// 흰색 둥근 섹션 카드
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.children, this.title});
  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(left: 6, bottom: 8),
              child: Text(title!,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.muted)),
            ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: AppColors.purple.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

/// 빈 화면 안내
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.icon, required this.title, this.message});
  final IconData icon;
  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                gradient: AppColors.soft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 38, color: AppColors.purple),
            ),
            const SizedBox(height: 16),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink)),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(message!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.muted, height: 1.4)),
            ],
          ],
        ),
      ),
    );
  }
}

String formatDate(DateTime d) =>
    '${d.year}년 ${d.month}월 ${d.day}일';

/// 앨범에 추가 바텀시트
Future<void> showAddToAlbumSheet(BuildContext context, List<String> ids) async {
  final state = context.read<AppState>();
  final messenger = ScaffoldMessenger.of(context);
  final albumId = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.white,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
              child: Text('앨범에 추가 (${ids.length}장)',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
            ),
            ListTile(
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                    gradient: AppColors.main,
                    borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.add_rounded, color: Colors.white),
              ),
              title: const Text('새 앨범 만들기',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              onTap: () async {
                final name = await showNameDialog(ctx, title: '새 앨범');
                if (name == null) return;
                final album = state.createAlbum(name);
                if (ctx.mounted) Navigator.pop(ctx, album.id);
              },
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final a in state.albums)
                    ListTile(
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: AppColors.albumGradients[
                              a.colorIndex % AppColors.albumGradients.length],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.photo_album_rounded,
                            color: Colors.white),
                      ),
                      title: Text(a.name),
                      subtitle: Text('${state.assetsOf(a).length}장'),
                      onTap: () => Navigator.pop(ctx, a.id),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
  if (albumId == null) return;
  final added = state.addToAlbum(albumId, ids);
  final name = state.albumById(albumId)?.name ?? '';
  messenger.showSnackBar(SnackBar(
      content: Text(added > 0 ? '"$name"에 $added장 추가했어요 💜' : '이미 앨범에 있는 사진이에요')));
}

/// 이름 입력 다이얼로그
Future<String?> showNameDialog(BuildContext context,
    {required String title, String initial = ''}) {
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      content: TextField(
        controller: controller,
        autofocus: true,
        maxLength: 20,
        decoration: InputDecoration(
          hintText: '앨범 이름',
          filled: true,
          fillColor: AppColors.lavender,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none),
        ),
        onSubmitted: (v) => Navigator.pop(ctx, v),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('확인')),
      ],
    ),
  );
}

/// 확인 다이얼로그
Future<bool> confirmDialog(BuildContext context,
    {required String title, required String message, String ok = '확인', bool danger = false}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      content: Text(message, style: const TextStyle(height: 1.4)),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false), child: const Text('취소')),
        FilledButton(
          style: danger
              ? FilledButton.styleFrom(backgroundColor: AppColors.hotPink)
              : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(ok),
        ),
      ],
    ),
  );
  return r ?? false;
}
