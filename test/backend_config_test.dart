import 'dart:convert';

import 'package:boop/core/backend/backend_config.dart';
import 'package:flutter_test/flutter_test.dart';

String _jwt(Map<String, Object> claims) {
  String part(Object o) => base64Url.encode(utf8.encode(jsonEncode(o)));
  return '${part({'alg': 'HS256'})}.${part(claims)}.signature';
}

List<String> _problems(String url, String key) =>
    BackendConfig(url: url, publishableKey: key).problems;

void main() {
  test('missing values are reported', () {
    expect(_problems('', ''), [
      'SUPABASE_URL is not set.',
      'SUPABASE_PUBLISHABLE_KEY is not set.',
    ]);
  });

  test('a hosted https project with a publishable or anon key is usable', () {
    expect(_problems('https://abc.supabase.co', 'sb_publishable_x'), isEmpty);
    expect(
      _problems('https://abc.supabase.co', _jwt({'role': 'anon'})),
      isEmpty,
    );
  });

  test('plain http is only allowed for a local Supabase', () {
    for (final local in [
      'http://localhost:54321',
      'http://127.0.0.1:54321',
      'http://10.0.2.2:54321',
    ]) {
      expect(_problems(local, 'sb_publishable_x'), isEmpty, reason: local);
    }
    expect(
      _problems('http://abc.supabase.co', 'sb_publishable_x').single,
      contains('https://'),
    );
    expect(_problems('abc.supabase.co', 'sb_publishable_x'), hasLength(1));
  });

  test('secret and service-role keys are rejected', () {
    expect(
      _problems('https://abc.supabase.co', 'sb_secret_x').single,
      contains('secret'),
    );
    expect(
      _problems(
        'https://abc.supabase.co',
        _jwt({'role': 'service_role'}),
      ).single,
      contains('secret'),
    );
  });

  test('the copied example file must be filled in', () {
    expect(
      _problems(
        'https://YOUR-PROJECT-REF.supabase.co',
        'sb_publishable_REPLACE_ME',
      ),
      hasLength(2),
    );
  });
}
