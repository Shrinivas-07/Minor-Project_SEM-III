import 'package:flutter_test/flutter_test.dart';
import 'package:clearpath_mobile/config/app_config.dart';

void main() {
  test('AppConfig targets live Vercel web app URL for instant UI sync', () {
    expect(AppConfig.webAppUrl, 'https://sahichayan.vercel.app');
    expect(AppConfig.apiBaseUrl, 'https://sahichayan.onrender.com');
  });
}
