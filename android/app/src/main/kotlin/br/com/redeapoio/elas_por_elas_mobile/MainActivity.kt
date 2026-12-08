package br.com.redeapoio.elas_por_elas_mobile

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Protege o conteúdo contra preview na tela de aplicativos recentes (US-02.2).
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }
}
