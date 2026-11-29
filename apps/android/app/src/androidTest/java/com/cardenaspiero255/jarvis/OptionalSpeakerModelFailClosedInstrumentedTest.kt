package com.cardenaspiero255.jarvis

import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import java.util.concurrent.FutureTask
import java.util.concurrent.TimeUnit
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test
import org.junit.runner.RunWith

/**
 * CI profile intentionally omits the optional speaker model while its upstream
 * artifact digest is under investigation. Missing model must disable enrollment,
 * never downgrade verification or create an identity result.
 */
@RunWith(AndroidJUnit4::class)
class OptionalSpeakerModelFailClosedInstrumentedTest {
    @Test
    fun missingOptionalModelDisablesEnrollmentWithoutIdentityEvidence() {
        val context = InstrumentationRegistry.getInstrumentation().targetContext
        assertNull(VerifiedSpeakerModelStore(context).ensureInstalled())

        val samples = (1..3).map { index ->
            LocalVoiceEnrollmentRecording(
                recordingId = "ci-fixture-$index",
                samples16kPcm = ShortArray(40_000) { if (it % 2 == 0) 1200 else -1200 }
            )
        }
        val task = FutureTask {
            SherpaSpeakerEnrollmentEngine(context).enroll(
                consentGranted = true,
                recordings = samples
            )
        }
        Thread(task, "jarvis-optional-speaker-model-test").start()
        assertEquals(
            LocalVoiceEnrollmentOutcome.NATIVE_UNAVAILABLE,
            task.get(15, TimeUnit.SECONDS)
        )
    }
}
