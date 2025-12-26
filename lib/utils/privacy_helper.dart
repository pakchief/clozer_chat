import 'package:encrypt/encrypt.dart';

class PrivacyHelper {
  static final _key = Key.fromUtf8('my32characterylongsecretkey12345'); // 32 chars
  static final _iv = IV.fromLength(16);
  static final _encrypter = Encrypter(AES(_key));

  static String encrypt(String text) {
    return _encrypter.encrypt(text, iv: _iv).base64;
  }

  static String decrypt(String encryptedText) {
    return _encrypter.decrypt64(encryptedText, iv: _iv);
  }
}
