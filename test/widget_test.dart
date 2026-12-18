import 'package:flutter_test/flutter_test.dart';
import 'package:memory_jin/state/app_state.dart';

void main() {
  test('UserAlbum JSON 왕복', () {
    final a = UserAlbum(id: '1', name: '여행', assetIds: ['x', 'y'], colorIndex: 2);
    final b = UserAlbum.fromJson(a.toJson());
    expect(b.name, '여행');
    expect(b.assetIds, ['x', 'y']);
    expect(b.colorIndex, 2);
  });
}
