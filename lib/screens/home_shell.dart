import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme.dart';
import 'albums_screen.dart';
import 'cleanup_screen.dart';
import 'settings_screen.dart';
import 'timeline_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  bool _capturing = false;

  static const _pages = [
    TimelineScreen(),
    AlbumsScreen(),
    CleanupScreen(),
    SettingsScreen(),
  ];

  Future<void> _takePhoto() async {
    if (_capturing) return;
    setState(() => _capturing = true);
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 95,
      );
      if (file == null) return;
      final ok = await state.saveCapturedPhoto(file.path);
      messenger.showSnackBar(SnackBar(
        content: Text(ok ? '새로운 추억이 저장됐어요 📸' : '사진을 저장하지 못했어요'),
      ));
    } catch (e) {
      messenger.showSnackBar(
          const SnackBar(content: Text('카메라를 열 수 없어요')));
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final showFab = _index == 0 || _index == 1;
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      floatingActionButton: showFab
          ? GestureDetector(
              onTap: _takePhoto,
              child: Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  gradient: AppColors.main,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.pink.withValues(alpha: 0.45),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: _capturing
                    ? const Padding(
                        padding: EdgeInsets.all(18),
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: Colors.white),
                      )
                    : const Icon(Icons.photo_camera_rounded,
                        color: Colors.white, size: 28),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.photo_library_outlined),
            selectedIcon: Icon(Icons.photo_library_rounded),
            label: '타임라인',
          ),
          NavigationDestination(
            icon: Icon(Icons.collections_bookmark_outlined),
            selectedIcon: Icon(Icons.collections_bookmark_rounded),
            label: '앨범',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_fix_high_outlined),
            selectedIcon: Icon(Icons.auto_fix_high_rounded),
            label: '정리',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune_rounded),
            label: '설정',
          ),
        ],
      ),
    );
  }
}
