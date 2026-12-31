package dev.quickchat.quick_chat

/** Widget number rules. Pure, so they are unit tested without Android. */
object DialState {
    const val MIN_DIGITS = 7
    const val MAX_DIGITS = 15
    const val CLEAR = "clear"
    const val DEL = "del"

    fun press(digits: String, key: String): String = when {
        key == CLEAR -> ""
        key == DEL -> digits.dropLast(1)
        key.length != 1 || key[0] !in '0'..'9' -> digits
        digits.length >= MAX_DIGITS -> digits
        digits.isEmpty() && key == "0" -> digits // no country code starts with 0
        else -> digits + key
    }

    fun canOpen(digits: String) = digits.length in MIN_DIGITS..MAX_DIGITS

    fun link(digits: String) = "https://wa.me/$digits"
}
