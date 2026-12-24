import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';

import 'bullet.dart';
import 'game_audio.dart';
import 'joystick_player.dart';
import 'main.dart';

// kotak yang bergerak sambil berputar, jadi "meteor" di game ini
class Square extends PositionComponent
    with HasGameReference<Spaceship02>, CollisionCallbacks, TapCallbacks {
  static const double squareSize = 45;
  // kecepatan kotak (pixel per detik), tugas kelompok Sesi 12
  static const double speed = 50;
  // kecepatan putar (radian per detik)
  static const double rotationSpeed = 0.3;

  static const _defaultColor = Colors.red;
  static const _collisionColor = Colors.amber;

  final Vector2 velocity;
  final _paint = Paint()
    ..color = _defaultColor
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  // supaya satu kotak tidak dihitung dua kali
  bool _isRemoved = false;

  // arah dinormalkan dulu (panjang 1) baru dikali kecepatan (Sesi 13)
  Square({required Vector2 position, required Vector2 direction})
      : velocity = direction.normalized() * speed,
        super(
          position: position,
          size: Vector2.all(squareSize),
          anchor: Anchor.center,
        );

  Color get color => _paint.color;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // isSolid: tetap kena walaupun peluru sudah ada di dalam kotak
    add(RectangleHitbox(isSolid: true));
  }

  @override
  void update(double dt) {
    super.update(dt);
    position += velocity * dt;
    // berputar searah jarum jam
    angle = (angle + rotationSpeed * dt) % (2 * pi);

    // warna berubah selama bersentuhan dengan kotak lain (Sesi 14)
    final kenaKotak = activeCollisions.any((other) => other is Square);
    _paint.color = kenaKotak ? _collisionColor : _defaultColor;

    // kotak sudah keluar layar
    if (position.x < -squareSize ||
        position.y < -squareSize ||
        position.x > game.size.x + squareSize ||
        position.y > game.size.y + squareSize) {
      if (_hapus()) game.squaresOut++;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    canvas.drawRect(size.toRect(), _paint);
  }

  // kotak diklik maka dihapus dari layar, tugas kelompok Sesi 13
  @override
  void onTapDown(TapDownEvent event) {
    if (!game.paused) _hapus();
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Square) {
      // sesama kotak: arah geraknya dibalik (Sesi 12)
      velocity.negate();
    } else if (other is Bullet && !_isRemoved && other.hit()) {
      _hapus();
      game.score++;
      GameAudio.playLedakan();
    } else if (other is JoystickPlayer && _hapus()) {
      game.shipHits++;
      GameAudio.playLedakan();
    }
  }

  // true kalau kotak baru dihapus sekarang
  bool _hapus() {
    if (_isRemoved) return false;
    _isRemoved = true;
    removeFromParent();
    return true;
  }
}
