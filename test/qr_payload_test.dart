import 'package:flutter_test/flutter_test.dart';
import 'package:qr_facil/models/qr_payload.dart';

void main() {
  test('Wi-Fi: caracteres especiais sobrevivem à ida e volta', () {
    const wifi = WifiInfo(
      ssid: r'Casa;da:Ana,"2"',
      password: r'a\b;c',
      hidden: true,
    );
    final parsed = WifiInfo.tryParse(wifi.encode())!;
    expect(parsed.ssid, wifi.ssid);
    expect(parsed.password, wifi.password);
    expect(parsed.security, WifiSecurity.wpa);
    expect(parsed.hidden, isTrue);
  });

  test('Wi-Fi aberta não inclui senha', () {
    const wifi = WifiInfo(
      ssid: 'Praça',
      password: 'x',
      security: WifiSecurity.none,
    );
    expect(wifi.encode(), 'WIFI:T:nopass;S:Praça;;');
  });

  test('link sem esquema ganha https', () {
    expect(encodeUrl(' exemplo.com '), 'https://exemplo.com');
    expect(encodeUrl('http://a.com'), 'http://a.com');
  });

  test('tipos são reconhecidos', () {
    expect(detectType('https://a.com'), QrType.url);
    expect(detectType(encodePhone('(11) 9999-0000')), QrType.phone);
    expect(detectType(encodeEmail('a@b.com')), QrType.email);
    expect(detectType(encodeSms('123', 'oi')), QrType.sms);
    expect(detectType('olá'), QrType.text);
  });

  test('o resumo não expõe a senha do Wi-Fi', () {
    expect(summarize('WIFI:T:WPA;S:Rede;P:segredo;;'), 'Rede');
  });

  test('somente esquemas conhecidos podem ser abertos', () {
    expect(launchableUri('javascript:alert(1)'), isNull);
    expect(launchableUri('intent://x'), isNull);
    expect(launchableUri('file:///etc/passwd'), isNull);
    expect(launchableUri('https://a.com')?.host, 'a.com');
    expect(launchableUri('SMSTO:123:oi tudo')?.scheme, 'sms');
  });
}
