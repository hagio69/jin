import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// 여러 장 선택 화면 → 선택한 사진 ID 목록을 돌려줍니다.
class PhotoPickerScreen extends StatefulWidget {
  const PhotoPickerScreen({super.key});

  @override
  State<PhotoPickerScreen> createState() => _PhotoPickerScreenState();
}

class _PhotoPickerScreenState extends State<PhotoPickerScreen> {
  final List<String> _selected = [];

  @override
  Widget build(BuildContext context) {
    final assets = context.watch<AppState>().assets;
    return Scaffold(
      appBar: AppBar(
        title: Text(_selected.isEmpty ? '사진 선택' : '${_selected.length}장 선택'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.purple),
              onPressed: _selected.isEmpty
                  ? null
                  : () => Navigator.pop(context, List<String>.of(_selected)),
              child: const Text('완료'),
            ),
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
        itemCount: assets.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
        ),
        itemBuilder: (context, i) {
          final a = assets[i];
          final sel = _selected.contains(a.id);
          return PhotoTile(
            asset: a,
            selected: sel,
            onTap: () => setState(() {
              if (sel) {
                _selected.remove(a.id);
              } else {
                _selected.add(a.id);
              }
            }),
          );
        },
      ),
    );
  }
}
