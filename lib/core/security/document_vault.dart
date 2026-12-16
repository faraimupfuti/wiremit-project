import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';

/// Encrypts a selected sample document before writing it to temporary storage.
/// The encryption key is kept in the platform's secure key store.
class DocumentVault {
  DocumentVault({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _keyName = 'wiremit_demo_document_key';
  final FlutterSecureStorage _storage;
  final AesGcm _cipher = AesGcm.with256bits();

  Future<String> encryptToTemporaryFile(List<int> documentBytes) async {
    final key = await _loadOrCreateKey();
    final secretKey = SecretKey(key);
    final box = await _cipher.encrypt(documentBytes, secretKey: secretKey);

    // Store nonce + MAC + ciphertext together. The nonce is not secret.
    final encryptedBytes = <int>[...box.nonce, ...box.mac.bytes, ...box.cipherText];
    final directory = await getTemporaryDirectory();
    final fileName = 'wiremit_${DateTime.now().microsecondsSinceEpoch}.enc';
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(encryptedBytes, flush: true);
    return file.path;
  }

  Future<List<int>> _loadOrCreateKey() async {
    final storedKey = await _storage.read(key: _keyName);
    if (storedKey != null) return base64Decode(storedKey);

    final random = Random.secure();
    final key = List<int>.generate(32, (_) => random.nextInt(256));
    await _storage.write(key: _keyName, value: base64Encode(key));
    return key;
  }

  /// Removes the encrypted temporary file when the flow ends.
  Future<void> deleteTemporaryFile(String? path) async {
    if (path == null) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
