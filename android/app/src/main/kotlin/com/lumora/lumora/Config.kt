package com.lumora.lumora

import android.content.Context

/** Configuração do filtro, guardada nativamente para funcionar sem o app aberto. */
data class Config(
    val filter: Int = 50,
    val dim: Int = 10,
    val manual: Boolean = false,
    val auto: Boolean = false,
    val startMin: Int = 20 * 60,
    val endMin: Int = 7 * 60,
    /** -1 = sem ajuste manual, 0 = forçado desligado, 1 = forçado ligado (até a próxima virada). */
    val override: Int = -1,
    /** Última situação conhecida da janela (-1 desconhecida, 0 fora, 1 dentro). */
    val lastInWindow: Int = -1,
    /** No automático, calcula sozinho a intensidade conforme a hora. */
    val smart: Boolean = true,
    /** Instante (ms) até o qual o filtro fica pausado, para o usuário tocar em diálogos do sistema. */
    val pausedUntil: Long = 0L,
) {
    fun save(c: Context) {
        c.getSharedPreferences(FILE, Context.MODE_PRIVATE).edit()
            .putInt("filter", filter).putInt("dim", dim)
            .putBoolean("manual", manual).putBoolean("auto", auto)
            .putInt("start", startMin).putInt("end", endMin)
            .putInt("override", override).putInt("lastInWindow", lastInWindow)
            .putBoolean("smart", smart)
            .putLong("pausedUntil", pausedUntil)
            .apply()
    }

    fun isPaused(now: Long = System.currentTimeMillis()): Boolean = now < pausedUntil

    /** `true` se o filtro deve aparecer agora. */
    fun shouldShow(inWindow: Boolean): Boolean = when {
        !auto -> manual
        override != -1 -> override == 1
        else -> inWindow
    }

    fun inWindow(nowMin: Int): Boolean = when {
        startMin == endMin -> false
        startMin < endMin -> nowMin in startMin until endMin
        else -> nowMin >= startMin || nowMin < endMin // atravessa a meia-noite
    }

    /** Intensidade (redução de luz azul, escurecimento) a aplicar agora. */
    fun levels(nowMin: Int): Pair<Int, Int> =
        if (auto && smart) smartLevels(nowMin) else Pair(filter, dim)

    /**
     * Curva "inteligente": começa suave ao entardecer, sobe aos poucos até o
     * meio da noite e desce na última hora, para acordar sem choque.
     * Limites conservadores (filtro até 70%, escurecimento até 20%): acima
     * disso a leitura cansa mais e as cores ficam muito distorcidas.
     * Luz e brilho menores à noite reduzem a supressão de melatonina; filtrar
     * a cor sem baixar o brilho funciona pouco.
     */
    private fun smartLevels(nowMin: Int): Pair<Int, Int> {
        val length = (endMin - startMin + 1440) % 1440
        if (length == 0) return Pair(filter, dim)
        val elapsed = ((nowMin - startMin + 1440) % 1440).coerceIn(0, length)
        val rampUp = minOf(120, length / 3)
        val mid = maxOf(rampUp, length / 2)
        val fadeStart = length - minOf(60, length / 6)
        val keys = listOf(
            Triple(0, 20, 0),
            Triple(rampUp, 55, 5),
            Triple(mid, 70, 20),
            Triple(fadeStart, 70, 20),
            Triple(length, 15, 0),
        )
        for (i in 1 until keys.size) {
            val (t0, f0, d0) = keys[i - 1]
            val (t1, f1, d1) = keys[i]
            if (elapsed <= t1) {
                if (t1 == t0) return Pair(f1, d1)
                val k = (elapsed - t0).toFloat() / (t1 - t0)
                return Pair((f0 + (f1 - f0) * k).toInt(), (d0 + (d1 - d0) * k).toInt())
            }
        }
        return Pair(keys.last().second, keys.last().third)
    }

    companion object {
        private const val FILE = "lumora_native"

        fun load(c: Context): Config {
            val p = c.getSharedPreferences(FILE, Context.MODE_PRIVATE)
            val d = Config()
            return Config(
                filter = p.getInt("filter", d.filter),
                dim = p.getInt("dim", d.dim),
                manual = p.getBoolean("manual", d.manual),
                auto = p.getBoolean("auto", d.auto),
                startMin = p.getInt("start", d.startMin),
                endMin = p.getInt("end", d.endMin),
                override = p.getInt("override", d.override),
                lastInWindow = p.getInt("lastInWindow", d.lastInWindow),
                smart = p.getBoolean("smart", d.smart),
                pausedUntil = p.getLong("pausedUntil", d.pausedUntil),
            )
        }

        fun nowMinutes(): Int {
            val cal = java.util.Calendar.getInstance()
            return cal.get(java.util.Calendar.HOUR_OF_DAY) * 60 + cal.get(java.util.Calendar.MINUTE)
        }

        fun fmt(min: Int) = "%02d:%02d".format(min / 60, min % 60)
    }
}
