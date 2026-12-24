import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import 'game_audio.dart';

// peluru pakai PositionComponent biar punya posisi dan sudut
class Bullet extends PositionComponent
    with HasGameReference, CollisionCallbacks {
  static final _paint = Paint()..color = Colors.white;
  // kecepatan peluru (pixel per detik)
  final double _speed = 150;
  late Vector2 _velocity;
  bool _isHit = false;

  Bullet(Vector2 position, Vector2 velocity)
      : _velocity = velocity,
        super(
          position: position,
          size: Vector2.all(4), // ukuran peluru 4x4 (tugas kelompok)
          anchor: Anchor.center,
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // velocity masih panjang 1, dikali kecepatan peluru
    _velocity = _velocity..scaleTo(_speed);
    add(RectangleHitbox());
    // suara tembakan (Sesi 15)
    GameAudio.playLaser();
  }

  // satu peluru cuma bisa kena satu kotak, true kalau peluru masih aktif
  bool hit() {
    if (_isHit) return false;
    _isHit = true;
    removeFromParent();
    return true;
  }

  // peluru dihapus kalau menyentuh tepi layar (Sesi 14)
  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is ScreenHitbox) hit();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    canvas.drawRect(size.toRect(), _paint);
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.add(_velocity * dt);

    // cadangan kalau peluru melompati tepi layar saat frame lambat
    if (position.x < 0 ||
        position.y < 0 ||
        position.x > game.size.x ||
        position.y > game.size.y) {
      hit();
    }
  }
}
