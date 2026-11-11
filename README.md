# Flame Component (Tugas Kelompok)

**IF224 - Pemrograman Aplikasi Mobile**

**Authors:**
- Muhammad Farid Zaki (1003240010)
- Galih Sukristyan Saputra (1003240006)
- Tarmidi Jaelani (1003240052)

**Pengajar:** BAMBANG WIDODO S.Kom., M.T.I

Contoh komponen dari modul "Sesi 11 Membuat Game dengan Flame (3) Components". Pesawat digerakkan dengan joystick, tap layar untuk menembak peluru.

Tugas kelompok: ukuran peluru diubah dari 2x2 menjadi 4x4 (`size: Vector2.all(4)` di `lib/bullet.dart`).

## Jalankan

```bash
flutter pub get
flutter run
```

## File utama

- `lib/main.dart` - class game `Spaceship02`, joystick, dan tap untuk menembak
- `lib/joystick_player.dart` - pesawat yang digerakkan joystick
- `lib/bullet.dart` - peluru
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
- Test bawaan (counter) diganti test sederhana dengan `flame_test`: cek ukuran peluru 4x4.

Catatan: di modul tertulis `size: Vector2.all(4), // 2x2 bullet`. Angka dan komentarnya tidak sama. Di sini angka dan komentar sudah sama-sama 4x4.
