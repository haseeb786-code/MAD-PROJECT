import 'dart:convert';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

// Public demo accounts only. No password or session is saved in SQLite.
Future<bool> verifyDemo(String role, String password) =>
    compute(_verify, (role, password));

Future<bool> _verify((String,String) input) async {
  final record = _accounts[input.$1];
  if (record == null || input.$2.isEmpty || input.$2.length > 64) return false;
  final kdf = Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: 100000, bits: 256);
  final key = await kdf.deriveKey(
    secretKey: SecretKey(utf8.encode(input.$2)), nonce: base64Decode(record.$1));
  final actual = await key.extractBytes();
  final expected = base64Decode(record.$2);
  var difference = 0;
  for(var i=0;i<expected.length;i++){
    difference |= actual[i] ^ expected[i];
  }
  return difference == 0;
}

const _accounts = {
  'parent': ('64Dbz0xUAXDCJon8wjI2oQ==', '0Q99UwL5uz+6dWcXynPIfzC07x9GzgN6TvBbuSVq7sI='),
  'caretaker': ('kKC15LGj8XViSPDh4Y5tkQ==', 'di2tlzMg/ANSU8TLH6sZFCJTxewKahJb1n3MUqHWp0I='),
  'therapist': ('BBSoOdRDH7g4LeUkbxHS5g==', 'KHkzUtSnZeQCuUtGPAE7ZLpIDtmNQ6MX3/XfbgyGN7Y='),
  'physician': ('m96Ukht/V1xIzyB5SwoucQ==', '6MBBa/fbsmEm9gVbYy1Nisot8/zP8Cg+26R/9rY+lg0='),
};
