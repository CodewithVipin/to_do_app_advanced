import 'package:audioplayers/audioplayers.dart';

class SoundHelper {
  static final AudioPlayer _player = AudioPlayer();

  static Future<void> playCheck() async {
    // 🔑 Stop & rewind before playing again
    await _player.stop();

    await _player.play(AssetSource('sounds/check.mp3'), volume: 0.4);
  }
}
