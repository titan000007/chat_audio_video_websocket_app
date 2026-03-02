import 'package:audioplayers/audioplayers.dart';
import 'package:get/get.dart';

class RingtoneService extends GetxService {
  final AudioPlayer _incomingPlayer = AudioPlayer();
  final AudioPlayer _outgoingPlayer = AudioPlayer();

  RxBool isIncomingRinging = false.obs;
  RxBool isOutgoingRinging = false.obs;

  @override
  void onInit() {
    super.onInit();
    _setupPlayers();
  }

  void _setupPlayers() {
    // Incoming ringtone - loop
    _incomingPlayer.setReleaseMode(ReleaseMode.loop);
    _incomingPlayer.setVolume(1.0);

    // Outgoing ringtone - loop
    _outgoingPlayer.setReleaseMode(ReleaseMode.loop);
    _outgoingPlayer.setVolume(0.8);
  }

  // INCOMING CALL RINGTONE
  Future<void> playIncomingRingtone() async {
    if (isIncomingRinging.value) return;

    try {
      // ✅ UPDATED PATH - 'audio' instead of 'sounds'
      await _incomingPlayer.play(AssetSource('audio/tono_iphone_17.mp3'));
      isIncomingRinging.value = true;
      print('🔔 Incoming ringtone playing');
    } catch (e) {
      print('❌ Error playing incoming ringtone: $e');
    }
  }

  // OUTGOING CALL RINGTONE (dialing tone)
  Future<void> playOutgoingRingtone() async {
    if (isOutgoingRinging.value) return;

    try {
      // ✅ UPDATED PATH - 'audio' instead of 'sounds'
      await _outgoingPlayer.play(AssetSource('audio/tono_iphone_17.mp3'));
      isOutgoingRinging.value = true;
      print('📞 Outgoing ringtone playing');
    } catch (e) {
      print('❌ Error playing outgoing ringtone: $e');
    }
  }

  // STOP INCOMING RINGTONE
  Future<void> stopIncomingRingtone() async {
    if (!isIncomingRinging.value) return;

    try {
      await _incomingPlayer.stop();
      isIncomingRinging.value = false;
      print('🔇 Incoming ringtone stopped');
    } catch (e) {
      print('❌ Error stopping incoming ringtone: $e');
    }
  }

  // STOP OUTGOING RINGTONE
  Future<void> stopOutgoingRingtone() async {
    if (!isOutgoingRinging.value) return;

    try {
      await _outgoingPlayer.stop();
      isOutgoingRinging.value = false;
      print(' Outgoing ringtone stopped');
    } catch (e) {
      print(' Error stopping outgoing ringtone: $e');
    }
  }

  // STOP ALL RINGTONES
  Future<void> stopAllRingtones() async {
    await stopIncomingRingtone();
    await stopOutgoingRingtone();
  }

  @override
  void onClose() {
    _incomingPlayer.dispose();
    _outgoingPlayer.dispose();
    super.onClose();
  }
}
