import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'failure.dart';

Failure toFailure(Object e) {
  switch (e) {
    case Failure():
      return e;
    case SocketException() || TimeoutException() || ClientException() || AuthRetryableFetchException():
      return Failure(FailureKind.offline, '$e');
    case PostgrestException():
      final named = Failure.fromCode(e.message);
      if (named != null) return Failure(named);
      if (e.code == '42501') return Failure(FailureKind.notAllowed, e.message);
      if (e.code == '23505') return Failure(FailureKind.duplicate, e.message);
      if (e.code == 'PGRST301' || e.code == 'PGRST303') return Failure(FailureKind.signedOut, e.message);
      return Failure(FailureKind.unknown, '${e.code} ${e.message}');
    case AuthException():
      if (e.message.contains('email_not_allowed')) return const Failure(FailureKind.emailNotAllowed);
      if (e.statusCode == '429') return const Failure(FailureKind.tooManyTries);
      if (e.code == 'otp_expired' || e.message.contains('invalid')) return const Failure(FailureKind.codeWrong);
      return Failure(FailureKind.unknown, e.message);
    case StorageException():
      return Failure(e.statusCode == '403' ? FailureKind.notAllowed : FailureKind.unknown, e.message);
    default:
      return Failure(FailureKind.unknown, '$e');
  }
}

/// Runs a server call, with a time limit, and turns any error into a [Failure].
Future<T> guard<T>(Future<T> Function() call, {Duration limit = const Duration(seconds: 15)}) async {
  try {
    return await call().timeout(limit);
  } catch (e) {
    throw toFailure(e);
  }
}
