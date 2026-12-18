import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:provider/provider.dart';

import '../services/notification_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  String _time(int h, int m) {
    final ampm = h < 12 ? '오전' : '오후';
    final hh = h % 12 == 0 ? 12 : h % 12;
    return '$ampm $hh:${m.toString().padLeft(2, '0')}';
  }

  void _denied(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('알림 권한이 꺼져 있어요. 설정에서 허용해 주세요.')));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        GradientHeader(
          title: '설정',
          subtitle: '알림과 사진 정리 옵션',
          trailing: Image.asset('assets/images/heart.png', width: 44),
        ),
        const SizedBox(height: 20),
        SectionCard(
          title: '알림',
          children: [
            SwitchListTile(
              secondary: const _IconBadge(Icons.auto_awesome_rounded),
              title: const Text('오늘의 추억 알림',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('매일 ${_time(s.dailyHour, s.dailyMinute)}'),
              value: s.dailyMemoryOn,
              onChanged: (v) async {
                final ok = await s.setDailyMemory(v);
                if (!ok && context.mounted) _denied(context);
              },
            ),
            ListTile(
              leading: const _IconBadge(Icons.schedule_rounded),
              title: const Text('알림 시간'),
              trailing: Text(_time(s.dailyHour, s.dailyMinute),
                  style: const TextStyle(
                      color: AppColors.purple, fontWeight: FontWeight.w700)),
              onTap: () async {
                final t = await showTimePicker(
                  context: context,
                  initialTime:
                      TimeOfDay(hour: s.dailyHour, minute: s.dailyMinute),
                );
                if (t != null) await s.setDailyTime(t.hour, t.minute);
              },
            ),
            SwitchListTile(
              secondary: const _IconBadge(Icons.cleaning_services_rounded),
              title: const Text('주간 정리 알림',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('매주 일요일 오후 8:00'),
              value: s.weeklyCleanOn,
              onChanged: (v) async {
                final ok = await s.setWeeklyClean(v);
                if (!ok && context.mounted) _denied(context);
              },
            ),
            ListTile(
              leading: const _IconBadge(Icons.notifications_active_rounded),
              title: const Text('테스트 알림 보내기'),
              onTap: () async {
                final ok = await NotificationService.requestPermission();
                if (!ok) {
                  if (context.mounted) _denied(context);
                  return;
                }
                await NotificationService.showTest();
              },
            ),
          ],
        ),
        SectionCard(
          title: '사진',
          children: [
            ListTile(
              leading: const _IconBadge(Icons.photo_library_rounded),
              title: const Text('사진 접근 권한'),
              subtitle: Text(s.limitedAccess ? '일부 사진만 허용됨' : '모든 사진 허용됨'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => PhotoManager.openSetting(),
            ),
            ListTile(
              leading: const _IconBadge(Icons.refresh_rounded),
              title: const Text('사진 다시 불러오기'),
              subtitle: Text('현재 ${s.assets.length}장'),
              onTap: s.loadAssets,
            ),
            ListTile(
              leading: const _IconBadge(Icons.restart_alt_rounded),
              title: const Text('정리 진행 초기화'),
              subtitle: Text('보관 처리한 ${s.keptIds.length}장을 다시 정리 목록에 넣어요'),
              onTap: () async {
                final ok = await confirmDialog(context,
                    title: '정리 진행 초기화',
                    message: '보관 기록을 지우고 처음부터 다시 정리할까요?\n사진은 삭제되지 않아요.');
                if (ok) s.resetCleanupProgress();
              },
            ),
          ],
        ),
        const SectionCard(
          title: '정보',
          children: [
            ListTile(
              leading: _IconBadge(Icons.favorite_rounded),
              title: Text('추억앨범'),
              subtitle: Text('핸드폰 사진정리 앱 · 버전 1.0.0'),
            ),
            ListTile(
              leading: _IconBadge(Icons.lock_rounded),
              title: Text('개인정보'),
              subtitle: Text('사진과 앨범 정보는 이 휴대폰에만 저장돼요'),
            ),
          ],
        ),
        const SizedBox(height: 40),
      ],
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge(this.icon);
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        gradient: AppColors.soft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: AppColors.purple, size: 20),
    );
  }
}
