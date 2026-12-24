import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';

import 'main.dart';

class JoystickPlayer extends SpriteComponent
    with HasGameReference<Spaceship02>, CollisionCallbacks, TapCallbacks {
  // kecepatan maksimal (pixel per detik)
  double maxSpeed = 300.0;

  // jeda maksimal antara dua ketukan supaya dihitung double tap
  static const _doubleTapGap = Duration(milliseconds: 300);
  DateTime? _lastTap;

  final JoystickComponent joystick;

  JoystickPlayer(this.joystick)
      : super(
          size: Vector2.all(50.0),
        ) {
    anchor = Anchor.center;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // gambar pesawat dari Kenney, posisi awal di tengah layar
    sprite = await game.loadSprite('asteroids_ship.png');
    position = game.size / 2;
    // hitbox lingkaran sedikit lebih kecil, mendekati bentuk pesawat
    add(CircleHitbox.relative(0.8, parentSize: size));
  }

  // ketuk pesawat 2x untuk pause / lanjut
  @override
  void onTapDown(TapDownEvent event) {
    final now = DateTime.now();
    final last = _lastTap;
    if (last != null && now.difference(last) <= _doubleTapGap) {
      _lastTap = null;
      game.togglePause();
    } else {
      _lastTap = now;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!joystick.delta.isZero()) {
      position.add(joystick.relativeDelta * maxSpeed * dt);
      angle = joystick.delta.screenAngle();
    }
  }
}
