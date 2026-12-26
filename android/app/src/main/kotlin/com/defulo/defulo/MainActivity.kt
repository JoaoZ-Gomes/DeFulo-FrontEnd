package com.defulo.defulo

import android.app.Activity
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** Além de abrir o app, salva um arquivo de texto onde a pessoa escolher. */
class MainActivity : FlutterActivity() {
    private var resposta: MethodChannel.Result? = null
    private var conteudo = ""

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "defulo/arquivos")
            .setMethodCallHandler { chamada, retorno ->
                when {
                    chamada.method != "salvar" -> retorno.notImplemented()
                    resposta != null -> retorno.error("ocupado", "Já há um arquivo sendo salvo.", null)
                    else -> {
                        resposta = retorno
                        conteudo = chamada.argument<String>("conteudo").orEmpty()
                        val pedido = Intent(Intent.ACTION_CREATE_DOCUMENT)
                            .addCategory(Intent.CATEGORY_OPENABLE)
                            .setType(chamada.argument<String>("tipo"))
                            .putExtra(Intent.EXTRA_TITLE, chamada.argument<String>("nome"))
                        try {
                            startActivityForResult(pedido, PEDIDO_SALVAR)
                        } catch (e: Exception) {
                            concluir { it.error("seletor", e.message, null) }
                        }
                    }
                }
            }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != PEDIDO_SALVAR) return
        val destino = data?.data
        if (resultCode != Activity.RESULT_OK || destino == null) {
            concluir { it.success(false) }
            return
        }
        try {
            val saida = contentResolver.openOutputStream(destino)
                ?: throw IllegalStateException("O arquivo não pôde ser aberto.")
            saida.use { it.write(conteudo.toByteArray()) }
            concluir { it.success(true) }
        } catch (e: Exception) {
            concluir { it.error("gravacao", e.message, null) }
        }
    }

    private fun concluir(responder: (MethodChannel.Result) -> Unit) {
        val retorno = resposta
        resposta = null
        conteudo = ""
        retorno?.let(responder)
    }

    private companion object {
        const val PEDIDO_SALVAR = 4107
    }
}
