# QR Fácil

Gerador e leitor de QR Code em Flutter, para Android, iOS e web.

- Cria QR Codes de texto, link, Wi-Fi, telefone, e-mail, SMS e da área de transferência
- Lê pela câmera (e de uma imagem, no Android e no iOS)
- Histórico e favoritos salvos somente no dispositivo

## Rodar

```bash
flutter pub get
.\dev
```

`.\dev` (Windows) abre a versão web em http://localhost:8080. No VS Code, `F5` faz o mesmo.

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
