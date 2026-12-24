import 'package:flame_audio/flame_audio.dart';

// semua urusan suara game (Sesi 15)
class GameAudio {
  static const laser = 'laser_004.wav';
  static const ledakan = 'explosion.mp3';
  static const musik = 'race_to_mars.mp3';

  // dimatikan saat unit test karena plugin audio tidak ada di sana
  static bool aktif = true;

  static AudioPool? _laserPool;
  static AudioPool? _ledakanPool;

  // file suara dimuat ke cache dulu supaya tidak delay saat diputar
  static Future<void> loadAssets() async {
    if (!aktif) return;
    await FlameAudio.audioCache.loadAll([laser, ledakan, musik]);
    // pool: beberapa player dipakai bergantian untuk efek yang sering bunyi
    _laserPool = await FlameAudio.createPool(laser, maxPlayers: 4);
    _ledakanPool = await FlameAudio.createPool(ledakan, maxPlayers: 4);
  }

  static void playLaser() {
    if (aktif) _laserPool?.start(volume: 0.6);
  }

  static void playLedakan() {
    if (aktif) _ledakanPool?.start();
  }

  // musik latar, diputar berulang selama game berjalan
  static Future<void> startBgmMusic() async {
    if (!aktif) return;
    await FlameAudio.bgm.initialize();
    await FlameAudio.bgm.play(musik, volume: 0.4);
  }

  static void pauseMusic() {
    if (aktif) FlameAudio.bgm.pause();
  }

  static void resumeMusic() {
    if (aktif) FlameAudio.bgm.resume();
  }

  static void stopMusic() {
    if (aktif) FlameAudio.bgm.stop();
  }
}
