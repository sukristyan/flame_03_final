import 'dart:async';
import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/palette.dart';
import 'package:flutter/material.dart';

import 'bullet.dart';
import 'game_audio.dart';
import 'joystick_player.dart';
import 'square.dart';

void main() {
  final example = Spaceship02();
  runApp(
    GameWidget(
      game: example,
      overlayBuilderMap: {
        // tulisan saat game di-pause, ketukan tetap diteruskan ke game
        Spaceship02.pauseOverlay: (context, game) => const IgnorePointer(
              child: Align(
                alignment: Alignment(0, -0.4),
                child: Text(
                  'PAUSE\nketuk pesawat 2x untuk lanjut',
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(color: Colors.white, fontSize: 20),
                ),
              ),
            ),
      },
    ),
  );
}

class Spaceship02 extends FlameGame
    with TapCallbacks, HasCollisionDetection {
  static const String description = '''
    Pada contoh ini diperlihatkan bagaimana penggunaan joystick dengan menggunakan
    `CircleComponent` yang didalamnya terdapat knob / pengendali berbentuk lingkaran kecil
    dan penggunaan bullet dalam penembakan sesuai dengan sudut arah gerak dari pesawat.
    Kotak merah muncul dari atas layar, bisa ditembak atau diketuk supaya hilang.
  ''';

  static const pauseOverlay = 'pause';
  // jeda muncul kotak baru (detik)
  static const double spawnInterval = 1.5;

  // pesawat yang digerakkan joystick
  late final JoystickPlayer player;
  late final JoystickComponent joystick;
  // teks sudut pesawat
  final TextPaint shipAngleTextPaint = TextPaint();
  // teks jumlah kotak dan skor
  final TextPaint infoTextPaint = TextPaint(
    style: const TextStyle(fontSize: 14, color: Colors.white),
  );

  final _random = Random();

  int score = 0; // kotak yang kena tembak
  int squaresCreated = 0; // kotak yang telah dibuat
  int squaresOut = 0; // kotak yang keluar dari layar
  int shipHits = 0; // pesawat ditabrak kotak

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

    // pembatas di tepi layar untuk collision detection
    add(ScreenHitbox());
    add(player);
    add(joystick);
    add(TimerComponent(
      period: spawnInterval,
      repeat: true,
      onTick: spawnSquare,
    ));

    await GameAudio.loadAssets();
    // tidak ditunggu, supaya game langsung jalan
    unawaited(GameAudio.startBgmMusic());
  }

  // kotak baru dari atas layar, posisi dan arahnya acak
  void spawnSquare() {
    const half = Square.squareSize / 2;
    final x = half + _random.nextDouble() * max(0, size.x - Square.squareSize);
    final direction = Vector2(_random.nextDouble() - 0.5, 1);
    add(Square(position: Vector2(x, -half), direction: direction));
    squaresCreated++;
  }

  void togglePause() {
    if (paused) {
      overlays.remove(pauseOverlay);
      resumeEngine();
      GameAudio.resumeMusic();
    } else {
      overlays.add(pauseOverlay);
      pauseEngine();
      GameAudio.pauseMusic();
    }
  }

  @override
  void onRemove() {
    GameAudio.stopMusic();
    super.onRemove();
  }

  @override
  void update(double dt) {
    // debugPrint("current player angle: ${player.angle}");
    super.update(dt);
  }

  // tiap kali layar di-tap, pesawat nembak peluru
  @override
  void onTapUp(TapUpEvent event) {
    if (paused) return;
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
    infoTextPaint.render(
      canvas,
      'Skor: $score\n'
      'Kotak dibuat: $squaresCreated\n'
      'Kotak aktif: ${children.whereType<Square>().length}\n'
      'Kotak keluar layar: $squaresOut\n'
      'Pesawat tertabrak: $shipHits',
      Vector2(20, 40),
    );
  }
}
