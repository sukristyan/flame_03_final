import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/palette.dart';
import 'package:flutter/material.dart';

import 'bullet.dart';
import 'joystick_player.dart';

void main() {
  final example = Spaceship02();
  runApp(
    GameWidget(game: example),
  );
}

class Spaceship02 extends FlameGame with TapCallbacks {
  static const String description = '''
    Pada contoh ini diperlihatkan bagaimana penggunaan joystick dengan menggunakan
    `CircleComponent` yang didalamnya terdapat knob / pengendali berbentuk lingkaran kecil
    dan penggunaan bullet dalam penembakan sesuai dengan sudut arah gerak dari pesawat
  ''';

  // pesawat yang digerakkan joystick
  late final JoystickPlayer player;
  late final JoystickComponent joystick;
  // teks sudut pesawat
  final TextPaint shipAngleTextPaint = TextPaint();

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // warna knob dan background joystick
    final knobPaint = BasicPalette.green.withAlpha(200).paint();
    final backgroundPaint = BasicPalette.green.withAlpha(100).paint();

    joystick = JoystickComponent(
      knob: CircleComponent(radius: 15, paint: knobPaint),
      background: CircleComponent(radius: 50, paint: backgroundPaint),
      margin: const EdgeInsets.only(left: 20, bottom: 20),
    );

    player = JoystickPlayer(joystick);

    add(player);
    add(joystick);
  }

  @override
  void update(double dt) {
    // debugPrint("current player angle: ${player.angle}");
    super.update(dt);
  }

  // tiap kali layar di-tap, pesawat nembak peluru
  @override
  void onTapUp(TapUpEvent event) {
    // arah lurus ke atas (0 radian), lalu diputar sesuai sudut pesawat
    var velocity = Vector2(0, -1);
    velocity.rotate(player.angle);
    add(Bullet(player.position.clone(), velocity));
    super.onTapUp(event);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    // tampilkan sudut pesawat dalam radian
    shipAngleTextPaint.render(
      canvas,
      '${player.angle.toStringAsFixed(5)} radians',
      Vector2(20, size.y - 24),
    );
  }
}
