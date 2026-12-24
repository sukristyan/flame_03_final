import 'package:flame/game.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flame_02_component/bullet.dart';
import 'package:flame_02_component/game_audio.dart';
import 'package:flame_02_component/main.dart';
import 'package:flame_02_component/square.dart';

final down = Vector2(0, 1);

void main() {
  setUp(() => GameAudio.aktif = false);

  void testGame(String nama, Future<void> Function(Spaceship02 game) body) =>
      testWithGame<Spaceship02>(nama, Spaceship02.new, (game) async {
        await game.ready(); // tunggu pesawat dan lainnya selesai dimuat
        await body(game);
      });

  Square squareAt(double x, double y, [Vector2? direction]) =>
      Square(position: Vector2(x, y), direction: direction ?? down);

  testWithFlameGame('ukuran peluru 4x4', (game) async {
    final bullet = Bullet(Vector2(100, 100), Vector2(0, -1));
    await game.ensureAdd(bullet);
    expect(bullet.size, Vector2.all(4));
  });

  testGame('kotak bergerak dengan kecepatan 50 dan berputar', (game) async {
    final square = squareAt(100, 100, Vector2(3, 4));
    await game.ensureAdd(square);
    expect(square.velocity.length, closeTo(50, 0.001));
    game.update(1);
    expect(square.position.x, closeTo(130, 0.001));
    expect(square.position.y, closeTo(140, 0.001));
    expect(square.angle, closeTo(0.3, 0.001));
  });

  testGame('peluru kena kotak: keduanya hilang, skor +1', (game) async {
    final square = squareAt(100, 100);
    final bullet = Bullet(Vector2(100, 140), Vector2(0, -1));
    await game.ensureAddAll([square, bullet]);
    for (var i = 0; i < 30; i++) {
      game.update(1 / 60);
    }
    expect(game.score, 1);
    expect(square.isMounted, isFalse);
    expect(bullet.isMounted, isFalse);
  });

  testGame('satu peluru cuma menghancurkan satu kotak', (game) async {
    await game.ensureAddAll([
      squareAt(100, 100),
      squareAt(100, 100),
      Bullet(Vector2(100, 100), Vector2(0, -1)),
    ]);
    game.update(0.01);
    game.update(0.01);
    expect(game.score, 1);
    expect(game.children.whereType<Square>().length, 1);
  });

  testGame('sesama kotak bersentuhan: kuning dan berbalik', (game) async {
    final a = squareAt(100, 100);
    final b = squareAt(100, 142, Vector2(0, -1));
    await game.ensureAddAll([a, b]);
    game.update(0.01);
    expect(a.velocity.y, -50);
    expect(b.velocity.y, 50);
    game.update(0.01);
    expect(a.color, isSameColorAs(Colors.amber));
    for (var i = 0; i < 60; i++) {
      game.update(1 / 60);
    }
    expect(a.color, isSameColorAs(Colors.red));
  });

  testGame('kotak keluar layar dihitung lalu dihapus', (game) async {
    final square = squareAt(100, game.size.y + 44);
    await game.ensureAdd(square);
    game.update(0.1);
    game.update(0.1);
    expect(game.squaresOut, 1);
    expect(square.isMounted, isFalse);
  });

  testGame('kotak menabrak pesawat', (game) async {
    final p = game.player.position;
    await game.ensureAdd(squareAt(p.x, p.y - 40));
    for (var i = 0; i < 30; i++) {
      game.update(1 / 60);
    }
    expect(game.shipHits, 1);
    expect(game.score, 0);
  });

  testGame('peluru dihapus di tepi layar', (game) async {
    final bullet = Bullet(Vector2(100, 10), Vector2(0, -1));
    await game.ensureAdd(bullet);
    for (var i = 0; i < 10; i++) {
      game.update(1 / 60);
    }
    expect(bullet.isMounted, isFalse);
  });

  testGame('kotak baru muncul berkala', (game) async {
    for (var i = 0; i < 200; i++) {
      game.update(1 / 60);
    }
    await game.ready();
    expect(game.squaresCreated, 2);
    expect(game.squaresOut, 0);
    expect(game.children.whereType<Square>().length, 2);
  });

  testWidgets('ketuk layar, ketuk kotak, dan pause', (t) async {
    final game = Spaceship02();
    await t.runAsync(() async {
      await t.pumpWidget(GameWidget(
        game: game,
        overlayBuilderMap: {
          Spaceship02.pauseOverlay: (_, _) => const SizedBox(),
        },
      ));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await t.pump();
    await t.pump();
    expect(game.player.isMounted, isTrue);
    int bullets() => game.children.whereType<Bullet>().length;

    // ketuk tempat kosong: menembak
    await t.tapAt(const Offset(600, 100));
    await t.pump();
    await t.pump();
    expect(bullets(), 1);

    // ketuk kotak: kotak hilang, tidak menembak
    await game.add(squareAt(200, 200));
    await t.pump();
    await t.pump();
    await t.tapAt(const Offset(200, 200));
    await t.pump();
    await t.pump();
    expect(game.children.whereType<Square>(), isEmpty);
    expect(bullets(), 1);

    // ketuk pesawat 2x: pause, lalu 2x lagi: lanjut
    final ship = game.player.position.toOffset();
    await t.tapAt(ship);
    await t.tapAt(ship);
    expect(game.paused, isTrue);
    await t.tapAt(const Offset(600, 100));
    await t.tapAt(ship);
    await t.tapAt(ship);
    expect(game.paused, isFalse);
    await t.pump();
    expect(bullets(), 1);

    // habiskan timer gesture sebelum test selesai
    await t.pump(const Duration(milliseconds: 500));
    await t.pumpWidget(const SizedBox());
  });
}
