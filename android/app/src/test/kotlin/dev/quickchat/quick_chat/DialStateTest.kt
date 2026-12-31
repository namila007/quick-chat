package dev.quickchat.quick_chat

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class DialStateTest {
    private fun type(digits: String, vararg keys: String) =
        keys.fold(digits) { acc, key -> DialState.press(acc, key) }

    @Test
    fun digitsAreAppendedInOrder() {
        assertEquals("94771", type("", "9", "4", "7", "7", "1"))
    }

    @Test
    fun zeroAsFirstDigitIsIgnored() {
        assertEquals("", type("", "0"))
        assertEquals("", type("", "0", "0"))
        assertEquals("10", type("", "1", "0"))
    }

    @Test
    fun digitsBeyondFifteenAreIgnored() {
        val full = "123456789012345"
        assertEquals(full, DialState.press(full, "6"))
        assertEquals(full, DialState.press(full.dropLast(1), "5"))
    }

    @Test
    fun deleteRemovesLastDigitAndIsSafeWhenEmpty() {
        assertEquals("947", type("9477", DialState.DEL))
        assertEquals("", type("", DialState.DEL))
    }

    @Test
    fun clearRemovesEverything() {
        assertEquals("", type("94771234567", DialState.CLEAR))
    }

    @Test
    fun unknownKeysChangeNothing() {
        assertEquals("94", DialState.press("94", "x"))
        assertEquals("94", DialState.press("94", "12"))
        assertEquals("94", DialState.press("94", ""))
    }

    @Test
    fun openNeedsSevenToFifteenDigits() {
        assertFalse(DialState.canOpen(""))
        assertFalse(DialState.canOpen("123456"))
        assertTrue(DialState.canOpen("1234567"))
        assertTrue(DialState.canOpen("123456789012345"))
        assertFalse(DialState.canOpen("1234567890123456"))
    }

    @Test
    fun linkIsWaMe() {
        assertEquals("https://wa.me/94771234567", DialState.link("94771234567"))
    }
}
