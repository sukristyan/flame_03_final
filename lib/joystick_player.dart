import 'package:flame/components.dart';

class JoystickPlayer extends SpriteComponent with HasGameReference {
  // kecepatan maksimal (pixel per detik)
  double maxSpeed = 300.0;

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
  }

  @override
  void update(double dt) {
    if (!joystick.delta.isZero()) {
      position.add(joystick.relativeDelta * maxSpeed * dt);
      angle = joystick.delta.screenAngle();
    }
  }
}
