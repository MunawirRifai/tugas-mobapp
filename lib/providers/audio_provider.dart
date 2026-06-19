import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class AudioProvider with ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  bool _isMuted = false;

  bool get isMuted => _isMuted;

  AudioProvider() {
    _player.setReleaseMode(ReleaseMode.loop);
  }

  void toggleMute() {
    _isMuted = !_isMuted;
    _player.setVolume(_isMuted ? 0.0 : 1.0);
    notifyListeners();
  }

  Future<void> playMainMenuMusic() async {
    try {
      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(_isMuted ? 0.0 : 1.0);
      await _player.play(AssetSource('MainMenu_music.mp3'));
    } catch (e) {
      debugPrint('Error playing main menu music: $e');
    }
  }

  Future<void> playLobbyMusic() async {
    try {
      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(_isMuted ? 0.0 : 1.0);
      await _player.play(AssetSource('Lobby_Music.mp3'));
    } catch (e) {
      debugPrint('Error playing lobby music: $e');
    }
  }

  Future<void> playGameMusic() async {
    try {
      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(_isMuted ? 0.0 : 1.0);
      await _player.play(AssetSource('Game_Music.mp3'));
    } catch (e) {
      debugPrint('Error playing game music: $e');
    }
  }

  Future<void> stopMusic() async {
    try {
      await _player.stop();
    } catch (e) {
      debugPrint('Error stopping music: $e');
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
