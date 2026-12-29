package com.daelton.qrfacil

import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    // Desenha o app atrás da barra de navegação (transparente), para o menu e a
    // sombra do botão de leitura continuarem por baixo dela. O SystemUiMode.edgeToEdge
    // do Flutter só vale a partir do Android 10. Fica depois do super porque o
    // Flutter redefine as flags da janela aqui.
    override fun onPostResume() {
        super.onPostResume()
        WindowCompat.setDecorFitsSystemWindows(window, false)
    }
}
