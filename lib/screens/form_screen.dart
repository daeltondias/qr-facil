import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../data/app_store.dart';
import '../models/qr_payload.dart';
import '../widgets/common.dart';
import 'result_screen.dart';

/// Formulário de criação para cada tipo de QR Code.
class FormScreen extends StatefulWidget {
  const FormScreen({
    required this.store,
    required this.type,
    this.initialValue = '',
    super.key,
  });

  final AppStore store;
  final QrType type;
  final String initialValue;

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _main = TextEditingController(text: widget.initialValue);
  final _second = TextEditingController();
  final _third = TextEditingController();

  WifiSecurity _security = WifiSecurity.wpa;
  bool _hidden = false;
  bool _showPassword = false;

  @override
  void dispose() {
    _main.dispose();
    _second.dispose();
    _third.dispose();
    super.dispose();
  }

  String _encode() => switch (widget.type) {
    QrType.text => _main.text,
    QrType.url => encodeUrl(_main.text),
    QrType.phone => encodePhone(_main.text),
    QrType.sms => encodeSms(_main.text, _second.text),
    QrType.email => encodeEmail(
      _main.text,
      subject: _second.text,
      body: _third.text,
    ),
    QrType.wifi => WifiInfo(
      ssid: _main.text,
      password: _second.text,
      security: _security,
      hidden: _hidden,
    ).encode(),
  };

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final content = _encode();

    final validation = QrValidator.validate(
      data: content,
      version: QrVersions.auto,
    );
    if (validation.status != QrValidationStatus.valid) {
      showMessage(context, 'Conteúdo grande demais para um QR Code.');
      return;
    }

    final entry = widget.store.add(content, EntrySource.generated);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(store: widget.store, entry: entry),
      ),
    );
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Preencha este campo' : null;

  String? _validPhone(String? value) =>
      (value ?? '').contains(RegExp(r'\d')) ? null : 'Informe um número';

  String? _validUrl(String? value) {
    if (_required(value) != null) return 'Preencha este campo';
    final uri = Uri.tryParse(encodeUrl(value!));
    final valid =
        uri != null &&
        uri.host.isNotEmpty &&
        !value.trim().contains(RegExp(r'\s'));
    return valid ? null : 'Link inválido';
  }

  String? _validEmail(String? value) =>
      RegExp(r'^[^@\s?&]+@[^@\s?&]+\.[^@\s?&]+$').hasMatch((value ?? '').trim())
      ? null
      : 'E-mail inválido';

  Widget _field(
    TextEditingController controller,
    String label, {
    String? Function(String?)? validator,
    TextInputType? keyboard,
    int lines = 1,
    bool obscure = false,
    Widget? suffix,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboard ?? (lines > 1 ? TextInputType.multiline : null),
        obscureText: obscure,
        minLines: lines,
        maxLines: lines == 1 ? 1 : lines + 4,
        autocorrect: !obscure,
        enableSuggestions: !obscure,
        decoration: InputDecoration(labelText: label, suffixIcon: suffix),
      ),
    );
  }

  List<Widget> _fields() => switch (widget.type) {
    QrType.text => [_field(_main, 'Texto', validator: _required, lines: 4)],
    QrType.url => [
      _field(
        _main,
        'Endereço (ex.: exemplo.com.br)',
        validator: _validUrl,
        keyboard: TextInputType.url,
      ),
    ],
    QrType.phone => [
      _field(
        _main,
        'Número de telefone',
        validator: _validPhone,
        keyboard: TextInputType.phone,
      ),
    ],
    QrType.sms => [
      _field(
        _main,
        'Número de telefone',
        validator: _validPhone,
        keyboard: TextInputType.phone,
      ),
      _field(_second, 'Mensagem (opcional)', lines: 3),
    ],
    QrType.email => [
      _field(
        _main,
        'E-mail',
        validator: _validEmail,
        keyboard: TextInputType.emailAddress,
      ),
      _field(_second, 'Assunto (opcional)'),
      _field(_third, 'Mensagem (opcional)', lines: 3),
    ],
    QrType.wifi => [
      _field(_main, 'Nome da rede (SSID)', validator: _required),
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: SegmentedButton<WifiSecurity>(
          segments: const [
            ButtonSegment(value: WifiSecurity.wpa, label: Text('WPA')),
            ButtonSegment(value: WifiSecurity.wep, label: Text('WEP')),
            ButtonSegment(value: WifiSecurity.none, label: Text('Aberta')),
          ],
          selected: {_security},
          onSelectionChanged: (value) =>
              setState(() => _security = value.first),
        ),
      ),
      if (_security != WifiSecurity.none)
        _field(
          _second,
          'Senha',
          // A senha pode conter apenas espaços.
          validator: (v) => (v ?? '').isEmpty ? 'Preencha este campo' : null,
          obscure: !_showPassword,
          suffix: IconButton(
            tooltip: _showPassword ? 'Ocultar senha' : 'Mostrar senha',
            onPressed: () => setState(() => _showPassword = !_showPassword),
            icon: Icon(
              _showPassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
            ),
          ),
        ),
      SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        title: const Text('Rede oculta'),
        value: _hidden,
        onChanged: (value) => setState(() => _hidden = value),
      ),
    ],
  };

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      title: widget.type.label,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ..._fields(),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.qr_code_2_rounded),
                label: const Text('Gerar QR Code'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
