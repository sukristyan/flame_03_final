import 'package:flame/components.dart';
import 'package:flutter/material.dart';

// peluru pakai PositionComponent biar punya posisi dan sudut
class Bullet extends PositionComponent with HasGameReference {
  static final _paint = Paint()..color = Colors.white;
  // kecepatan peluru (pixel per detik)
  final double _speed = 150;
  late Vector2 _velocity;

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
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    canvas.drawRect(size.toRect(), _paint);
  }

  @override
  void update(double dt) {
    position.add(_velocity * dt);

    // hapus peluru kalau sudah keluar layar
    if (position.x < 0 ||
        position.y < 0 ||
        position.x > game.size.x ||
        position.y > game.size.y) {
      removeFromParent();
    }
  }
}
