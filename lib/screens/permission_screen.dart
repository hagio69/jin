import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class PermissionScreen extends StatelessWidget {
  const PermissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.soft),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              children: [
                const Spacer(),
                Image.asset('assets/images/heart.png', width: 140),
                const SizedBox(height: 28),
                const GradientText('추억앨범',
                    style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1)),
                const SizedBox(height: 12),
                const Text(
                  '흩어진 사진을 한곳에서 정리하고\n몇 년 전 오늘의 추억을 다시 만나보세요.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 16, height: 1.5, color: AppColors.ink),
                ),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.lock_rounded, color: AppColors.purple),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '사진은 휴대폰 밖으로 전송되지 않아요.\n앨범과 정리 기록도 이 휴대폰에만 저장돼요.',
                          style: TextStyle(
                              fontSize: 13, height: 1.45, color: AppColors.muted),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: GradientButton(
                    label: '사진 접근 허용하기',
                    icon: Icons.photo_library_rounded,
                    onPressed: () =>
                        context.read<AppState>().requestPermissionAndLoad(),
                  ),
                ),
                TextButton(
                  onPressed: () => PhotoManager.openSetting(),
                  child: const Text('설정에서 직접 허용하기',
                      style: TextStyle(color: AppColors.muted)),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
