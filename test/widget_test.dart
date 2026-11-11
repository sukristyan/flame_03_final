import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flame_02_component/bullet.dart';

void main() {
  testWithFlameGame('ukuran peluru 4x4', (game) async {
    final bullet = Bullet(Vector2(100, 100), Vector2(0, -1));
    await game.ensureAdd(bullet);
    expect(bullet.size, Vector2.all(4));
  });
}
