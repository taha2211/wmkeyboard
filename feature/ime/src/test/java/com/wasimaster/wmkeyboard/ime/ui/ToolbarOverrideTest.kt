package com.wasimaster.wmkeyboard.ime.ui

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** When a hand-opened toolbar override clears back to suggestions (#2036). */
class ToolbarOverrideTest {

    @Test
    fun `default mode preserves existing clear rules`() {
        assertTrue(shouldClearToolbarOverride(keepUntilTyping = false, typing = false, hasSuggestions = true, suggestionsFirst = true))
        assertFalse(shouldClearToolbarOverride(keepUntilTyping = false, typing = false, hasSuggestions = true, suggestionsFirst = false))
        assertTrue(shouldClearToolbarOverride(keepUntilTyping = false, typing = false, hasSuggestions = false, suggestionsFirst = false))
        assertFalse(shouldClearToolbarOverride(keepUntilTyping = false, typing = false, hasSuggestions = false, suggestionsFirst = true))
    }

    @Test
    fun `keepUntilTyping holds toolbar open while not typing`() {
        assertFalse(shouldClearToolbarOverride(keepUntilTyping = true, typing = false, hasSuggestions = true, suggestionsFirst = true))
        assertFalse(shouldClearToolbarOverride(keepUntilTyping = true, typing = false, hasSuggestions = true, suggestionsFirst = false))
        assertFalse(shouldClearToolbarOverride(keepUntilTyping = true, typing = false, hasSuggestions = false, suggestionsFirst = false))
        assertFalse(shouldClearToolbarOverride(keepUntilTyping = true, typing = false, hasSuggestions = false, suggestionsFirst = true))
    }

    @Test
    fun `keepUntilTyping clears toolbar as soon as typing resumes`() {
        assertTrue(shouldClearToolbarOverride(keepUntilTyping = true, typing = true, hasSuggestions = true, suggestionsFirst = true))
        assertTrue(shouldClearToolbarOverride(keepUntilTyping = true, typing = true, hasSuggestions = true, suggestionsFirst = false))
        assertTrue(shouldClearToolbarOverride(keepUntilTyping = true, typing = true, hasSuggestions = false, suggestionsFirst = false))
    }
}
