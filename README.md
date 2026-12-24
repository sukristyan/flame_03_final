# Flame Component (Tugas Kelompok)

**IF140 - Pemrograman Game Mobile**

**Authors:**
- Muhammad Farid Zaki (1003240010)
- Galih Sukristyan Saputra (1003240006)

**Pengajar:** BAMBANG WIDODO S.Kom., M.T.I

Game pesawat dari modul Sesi 11, dikembangkan dengan materi Sesi 12 sampai 15.
Pesawat digerakkan dengan joystick, kotak merah berdatangan dari atas layar dan
harus ditembak.

## Cara main

- Geser joystick: menggerakkan pesawat
- Ketuk layar: menembak peluru
- Ketuk kotak: kotak dihapus
- Ketuk pesawat 2x: pause / lanjut

## Penerapan materi

| Sesi | Materi | Di project ini |
| --- | --- | --- |
| 11 Components | Joystick, peluru | Tugas: ukuran peluru 4x4 (`lib/bullet.dart`) |
| 12 Position Element | Velocity, `negate()`, pause, jumlah kotak | Tugas: kecepatan kotak 50 (`speed` di `lib/square.dart`). Arah dibalik saat kotak bertabrakan |
| 13 Position Element | `normalized()`, random, rotasi, anchor | Tugas: kotak diklik maka dihapus (`onTapDown` di `lib/square.dart`). Posisi dan arah kotak acak, kotak berputar |
| 14 Collision Detection | Hitbox, collision callback | Peluru dan pesawat vs kotak, kotak berubah kuning saat bersentuhan, `ScreenHitbox` di tepi layar |
| 15 Sound Game | `flame_audio`, cache, bgm | Suara tembakan, ledakan, dan musik latar (`lib/game_audio.dart`) |

## Jalankan

```bash
flutter pub get
flutter run
```

## File utama

- `lib/main.dart` - class game `Spaceship02`, joystick, dan tap untuk menembak
- `lib/joystick_player.dart` - pesawat yang digerakkan joystick
- `lib/bullet.dart` - peluru
- `lib/square.dart` - kotak yang bergerak, berputar, dan bisa ditabrak
- `lib/game_audio.dart` - suara tembakan, ledakan, dan musik latar
- `assets/audio/` - file suara
- `assets/images/asteroids_ship.png` - gambar pesawat dari link asset di modul

## Perbedaan dengan kode di modul

Modul memakai Flame 1.0.0 yang sudah lama. Di sini memakai Flame versi baru (`^1.38.2`), jadi ada beberapa yang diganti:

- `HasDraggables` dan `HasTappables` sudah tidak ada di Flame baru. Game cukup pakai `TapCallbacks`, joystick sudah bisa di-drag sendiri.
- `onTapUp(int pointerId, TapUpInfo info)` diganti `onTapUp(TapUpEvent event)`.
- `HasGameRef` dan `gameRef` sudah deprecated, diganti `HasGameReference` dan `game`.
- Peluru dibuat dengan `player.position.clone()` supaya posisi peluru tidak ikut berubah saat pesawat bergerak.
- Ditambah: peluru dihapus (`removeFromParent()`) kalau sudah keluar layar, supaya peluru tidak menumpuk terus.
- `print()` sudut pesawat di `update()` dijadikan komentar karena dipanggil setiap frame.
- Komentar diterjemahkan ke Bahasa Indonesia.
- SDK di `pubspec.yaml` diubah dari `">=2.15.0-178.1.beta <3.0.0"` menjadi `^3.11.5` karena versi lama tidak bisa dipakai dengan Flutter sekarang.
- Test bawaan (counter) diganti test untuk peluru, kotak, tabrakan, dan pause.
- `HasCollidables`, `Collidable`, `HasHitboxes`, `ScreenCollidable` diganti
  `HasCollisionDetection`, `CollisionCallbacks`, `RectangleHitbox` / `CircleHitbox`,
  dan `ScreenHitbox`.
- `FlameAudio.audioCache.play()` sudah tidak ada, diganti `FlameAudio.createPool()`
  supaya player dipakai ulang saat menembak cepat.
- Di modul, ketuk layar memunculkan kotak. Di sini ketuk layar sudah dipakai untuk
  menembak, jadi kotak muncul sendiri tiap 1,5 detik.
- Di modul, ketuk layar 2x untuk pause. Di sini harus tepat di pesawat, supaya
  menembak cepat tidak ikut mem-pause game.
- Di modul rotasi memakai `angle - angleDelta` (berlawanan jarum jam). Di sini
  memakai `+` supaya searah jarum jam seperti penjelasannya.
- File suara dari modul tidak disertakan di PDF, jadi `laser_004.wav`,
  `explosion.mp3`, dan `race_to_mars.mp3` di sini dibuat sendiri. Kalau punya file
  aslinya, tinggal ditimpa dengan nama yang sama.

Catatan: di modul tertulis `size: Vector2.all(4), // 2x2 bullet`. Angka dan komentarnya tidak sama. Di sini angka dan komentar sudah sama-sama 4x4.
