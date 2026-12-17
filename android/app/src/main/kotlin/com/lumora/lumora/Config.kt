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
) {
    fun save(c: Context) {
        c.getSharedPreferences(FILE, Context.MODE_PRIVATE).edit()
            .putInt("filter", filter).putInt("dim", dim)
            .putBoolean("manual", manual).putBoolean("auto", auto)
            .putInt("start", startMin).putInt("end", endMin)
            .putInt("override", override).putInt("lastInWindow", lastInWindow)
            .apply()
    }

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
            )
        }

        fun nowMinutes(): Int {
            val cal = java.util.Calendar.getInstance()
            return cal.get(java.util.Calendar.HOUR_OF_DAY) * 60 + cal.get(java.util.Calendar.MINUTE)
        }

        fun fmt(min: Int) = "%02d:%02d".format(min / 60, min % 60)
    }
}
