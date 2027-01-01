package com.wasimaster.wmkeyboard.core.settings

import com.wasimaster.wmkeyboard.ime.TranslateUi
import com.wasimaster.wmkeyboard.ime.cleared
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment

/** Persisting the chosen translation source language across sessions (#2046). */
@RunWith(RobolectricTestRunner::class)
class TranslateSourceLangSettingsTest {

    private fun repository() = SettingsRepository(RuntimeEnvironment.getApplication())

    @Test
    fun `source language defaults to auto-detect and persists across reads`() = runBlocking {
        val repo = repository()
        assertEquals("", repo.settings.first().translateSourceLang)

        repo.setTranslateSourceLang("fa")
        assertEquals("fa", repository().settings.first().translateSourceLang)

        val initialized = TranslateUi(sourceOverride = repository().settings.first().translateSourceLang)
        assertEquals("fa", initialized.sourceOverride)
        assertEquals("fa", initialized.cleared().sourceOverride)

        repo.setTranslateSourceLang("")
        assertEquals("", repository().settings.first().translateSourceLang)
    }
}
