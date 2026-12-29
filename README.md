# QR Fácil

Gerador e leitor de QR Code em Flutter, para Android, iOS e web.

- Cria QR Codes de texto, link, Wi-Fi, telefone, e-mail, SMS e da área de transferência
- Lê pela câmera (e de uma imagem, no Android e no iOS)
- Histórico e favoritos salvos somente no dispositivo

## Telas

<p align="center">
  <img src="docs/screenshots/criar.png" alt="Criar QR Code" title="Criar QR Code" width="19%">
  <img src="docs/screenshots/wifi.png" alt="Formulário de Wi-Fi" title="Formulário de Wi-Fi" width="19%">
  <img src="docs/screenshots/resultado.png" alt="QR Code gerado" title="QR Code gerado" width="19%">
  <img src="docs/screenshots/historico.png" alt="Histórico" title="Histórico" width="19%">
  <img src="docs/screenshots/ajustes.png" alt="Ajustes" title="Ajustes" width="19%">
</p>

## Rodar

### Web no localhost

É preciso ter o [Flutter](https://docs.flutter.dev/get-started/install) (versão 3.50.4) no PATH
e o Google Chrome. Na pasta do projeto:

```bash
flutter pub get
flutter run -d chrome --web-port 8080
```

O Chrome abre sozinho em http://localhost:8080. A primeira compilação demora um pouco.

- No terminal, `r` faz hot reload, `R` reinicia o app e `q` encerra.
- Para usar o Edge, troque `-d chrome` por `-d edge`. Para abrir o endereço você mesmo, use `-d web-server`.
- O `-d chrome` usa um perfil temporário, então o histórico pode sumir entre execuções.
  Para testar o histórico, use `-d web-server`, sempre na mesma porta.
- A câmera funciona em `localhost` depois de permitida no navegador.
  Pelo IP da máquina (sem HTTPS), o navegador a bloqueia.
- No VS Code, `F5` usa a mesma porta.

### Android no emulador MEmu Play

Há duas formas de testar. A primeira não exige instalar o Android SDK.

**Instalar o APK do GitHub Actions**

1. Envie suas mudanças para a `main` e espere o build terminar.
2. Em **Actions → execução → Artifacts**, baixe `qr-facil-android` e extraia o zip.
3. Arraste o `app-release.apk` para a janela do MEmu.

Sem os secrets de [assinatura](#assinatura-android), uma versão nova pode ser recusada sobre a
anterior. Desinstale o app antes (isso apaga o histórico).

**Rodar direto do código, com hot reload**

1. Instale o [Android Studio](https://developer.android.com/studio) e, em
   **SDK Manager → SDK Tools**, marque **Android SDK Command-line Tools**.
2. Aceite as licenças: `flutter doctor --android-licenses`.
3. Com o MEmu aberto, na pasta do projeto:

```bash
adb connect 127.0.0.1:21503
flutter run
```

A porta `21503` é a padrão da primeira instância do MEmu. Se `flutter run` perguntar o
dispositivo, escolha o emulador. No terminal, `r` faz hot reload e `q` encerra.

A leitura pela câmera depende de o emulador conseguir usar a webcam do PC. Se não funcionar, use o
botão **Ler de uma imagem** e valide a câmera em um celular.

### Análise e testes

```bash
flutter analyze
flutter test
```

## GitHub Actions

O workflow [build.yml](.github/workflows/build.yml) roda em pushes na `main`, pull requests,
tags `v*` e manualmente. Os arquivos ficam em **Actions → execução → Artifacts**.

| Artifact | Conteúdo |
|---|---|
| `qr-facil-android` | `app-release.apk` (instalação direta) e `app-release.aab` (Play Store) |
| `qr-facil-ios-unsigned` | `qr-facil-unsigned.ipa` |

### Releases

Depois que os builds de Android e iOS passam, o workflow publica uma
[release](https://github.com/daeltondias/qr-facil/releases) com o APK, o AAB e o IPA:

- **Tag `v*`:** release oficial da versão.
- **Push na `main`:** pré-release `v<versão>-build.<número>`, com a versão do `pubspec.yaml`.

Para lançar uma versão, atualize `version` no `pubspec.yaml`, faça o commit e envie junto com a tag:

```bash
git tag -a v1.1.0 -m "QR Fácil 1.1.0"
git push --atomic origin main v1.1.0
```

### Assinatura Android

Sem secrets, o build usa a chave de debug: serve para testar, **não** para a Play Store.
Para publicar, gere uma keystore (guarde-a, ela não pode ser substituída facilmente):

```bash
keytool -genkey -v -keystore release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias qr-facil
```

Cadastre em **Settings → Secrets and variables → Actions**:
`ANDROID_KEYSTORE_BASE64` (o arquivo em base64), `ANDROID_KEYSTORE_PASSWORD`,
`ANDROID_KEY_ALIAS` e `ANDROID_KEY_PASSWORD`.

### iOS

O IPA sai **sem assinatura**, então não instala direto no iPhone. Para TestFlight ou App Store é
preciso uma conta Apple Developer, certificado e provisioning profile.

## Publicar a web na Vercel

1. Envie o repositório para o GitHub.
2. Na Vercel, **Add New → Project** e importe o repositório.
3. Clique em **Deploy**. O [vercel.json](vercel.json) já define o build e a pasta de saída.

A Vercel baixa o Flutter a cada build, então ele leva alguns minutos.
A câmera no navegador exige HTTPS, que a Vercel já fornece.

## Antes de publicar nas lojas

O identificador do app é `com.daelton.qrfacil`. Para mudá-lo, edite
`android/app/build.gradle.kts` e no Xcode.

Ao atualizar o Flutter, altere a versão em `build.yml` e em `tool/vercel_build.sh`.
