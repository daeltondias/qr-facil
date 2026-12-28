/// Montagem e interpretação dos conteúdos codificados em um QR Code.
library;

enum QrType { text, url, wifi, phone, email, sms }

extension QrTypeLabel on QrType {
  String get label => switch (this) {
    QrType.text => 'Texto',
    QrType.url => 'Link',
    QrType.wifi => 'Wi-Fi',
    QrType.phone => 'Telefone',
    QrType.email => 'E-mail',
    QrType.sms => 'SMS',
  };
}

enum WifiSecurity {
  wpa('WPA', 'WPA/WPA2/WPA3'),
  wep('WEP', 'WEP'),
  none('nopass', 'Sem senha');

  const WifiSecurity(this.code, this.label);

  final String code;
  final String label;
}

class WifiInfo {
  const WifiInfo({
    required this.ssid,
    this.password = '',
    this.security = WifiSecurity.wpa,
    this.hidden = false,
  });

  final String ssid;
  final String password;
  final WifiSecurity security;
  final bool hidden;

  String encode() {
    final buffer = StringBuffer('WIFI:T:${security.code};S:${_escape(ssid)};');
    if (security != WifiSecurity.none) buffer.write('P:${_escape(password)};');
    if (hidden) buffer.write('H:true;');
    buffer.write(';');
    return buffer.toString();
  }

  static WifiInfo? tryParse(String raw) {
    if (!raw.toUpperCase().startsWith('WIFI:')) return null;

    final fields = <String, String>{};
    final current = StringBuffer();
    String? key;
    var escaped = false;

    for (final char in raw.substring(5).split('')) {
      if (escaped) {
        current.write(char);
        escaped = false;
      } else if (char == r'\') {
        escaped = true;
      } else if (char == ':' && key == null) {
        key = current.toString().toUpperCase();
        current.clear();
      } else if (char == ';') {
        if (key != null) fields[key] = current.toString();
        key = null;
        current.clear();
      } else {
        current.write(char);
      }
    }
    if (key != null) fields[key] = current.toString();

    final ssid = fields['S'];
    if (ssid == null || ssid.isEmpty) return null;

    final type = (fields['T'] ?? '').toUpperCase();
    final security = switch (type) {
      'WEP' => WifiSecurity.wep,
      '' || 'NOPASS' => WifiSecurity.none,
      _ => WifiSecurity.wpa,
    };

    return WifiInfo(
      ssid: ssid,
      password: fields['P'] ?? '',
      security: security,
      hidden: fields['H']?.toLowerCase() == 'true',
    );
  }

  static String _escape(String value) =>
      value.replaceAllMapped(RegExp(r'[\\;,:"]'), (m) => '\\${m[0]}');
}

QrType detectType(String content) {
  final lower = content.trimLeft().toLowerCase();
  if (WifiInfo.tryParse(content) != null) return QrType.wifi;
  if (lower.startsWith('http://') || lower.startsWith('https://')) {
    return QrType.url;
  }
  if (lower.startsWith('tel:')) return QrType.phone;
  if (lower.startsWith('mailto:') || lower.startsWith('matmsg:')) {
    return QrType.email;
  }
  if (lower.startsWith('smsto:') || lower.startsWith('sms:')) return QrType.sms;
  return QrType.text;
}

/// Texto curto para listas. Nunca expõe a senha do Wi-Fi.
String summarize(String content) {
  return switch (detectType(content)) {
    QrType.wifi => WifiInfo.tryParse(content)!.ssid,
    QrType.phone => content.trim().substring(4),
    QrType.email when content.toLowerCase().startsWith('mailto:') =>
      content.substring(7).split('?').first,
    QrType.sms => content.split(':').elementAtOrNull(1) ?? content,
    _ => content.replaceAll('\n', ' '),
  };
}

/// Endereço que pode ser aberto em outro app, ou `null`.
///
/// Só aceita esquemas conhecidos: um QR lido é um dado de terceiros.
Uri? launchableUri(String content) {
  final trimmed = content.trim();
  switch (detectType(trimmed)) {
    case QrType.url:
    case QrType.phone:
      return Uri.tryParse(trimmed);
    case QrType.email:
      return trimmed.toLowerCase().startsWith('mailto:')
          ? Uri.tryParse(trimmed)
          : null;
    case QrType.sms:
      final parts = trimmed.split(':');
      if (parts.length < 2) return null;
      if (parts.first.toLowerCase() == 'sms') return Uri.tryParse(trimmed);
      final body = parts.skip(2).join(':');
      return Uri.tryParse(
        'sms:${parts[1]}${body.isEmpty ? '' : '?body=${Uri.encodeComponent(body)}'}',
      );
    case QrType.text:
    case QrType.wifi:
      return null;
  }
}

String encodeUrl(String input) {
  final value = input.trim();
  return RegExp(r'^https?://', caseSensitive: false).hasMatch(value)
      ? value
      : 'https://$value';
}

String encodePhone(String number) =>
    'tel:${number.replaceAll(RegExp(r'[^0-9+*#]'), '')}';

String encodeSms(String number, String message) =>
    'SMSTO:${number.replaceAll(RegExp(r'[^0-9+*#]'), '')}:$message';

String encodeEmail(String address, {String subject = '', String body = ''}) {
  final query = [
    if (subject.isNotEmpty) 'subject=${Uri.encodeComponent(subject)}',
    if (body.isNotEmpty) 'body=${Uri.encodeComponent(body)}',
  ].join('&');
  return 'mailto:${address.trim()}${query.isEmpty ? '' : '?$query'}';
}
