package com.wasimaster.wmkeyboard.ime.ui

import org.junit.Assert.assertEquals
import org.junit.Test

/** Excluding the bottom gesture pill strip when the system keyboard bar is hidden (#2050). */
class DockedGestureBandTest {

    @Test
    fun `returns zero when system keyboard bar is visible`() {
        assertEquals(0, dockedGestureBandPx(keyboardBarHidden = false, navBottomPx = 60, gesturesBottomPx = 48))
    }

    @Test
    fun `returns minimum of nav bottom and gestures bottom when bar is hidden`() {
        assertEquals(48, dockedGestureBandPx(keyboardBarHidden = true, navBottomPx = 60, gesturesBottomPx = 48))
        assertEquals(36, dockedGestureBandPx(keyboardBarHidden = true, navBottomPx = 36, gesturesBottomPx = 48))
    }

    @Test
    fun `returns zero when nav bottom is zero so keys are never excluded`() {
        assertEquals(0, dockedGestureBandPx(keyboardBarHidden = true, navBottomPx = 0, gesturesBottomPx = 48))
    }

    @Test
    fun `returns zero when gestures bottom is zero`() {
        assertEquals(0, dockedGestureBandPx(keyboardBarHidden = true, navBottomPx = 60, gesturesBottomPx = 0))
    }
}
