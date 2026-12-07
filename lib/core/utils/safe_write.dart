import 'dart:async';

Future<bool> confirmedWrite(Future<Object?> write) async {
  try {
    await write.timeout(const Duration(seconds: 6));
    return true;
  } on TimeoutException {
    return false;
  }
}
