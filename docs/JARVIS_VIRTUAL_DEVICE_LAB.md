# JARVIS Virtual Device Lab

## Purpose

Run repeatable Android builds and automated tests without repeatedly installing
JARVIS on a physical phone. The lab uses clean GitHub-hosted Android emulators
and never claims that emulator evidence is a physical-device certification.

## Matrix and execution

Workflow: `.github/workflows/android-instrumentation.yml`

- Android API 34, 35 and 36, Google APIs x86_64 emulator images.
- JDK 17, Gradle 8.13, Android SDK 36, NDK 27.2.12479018 and CMake 3.22.1.
- Runs `:app:testDebugUnitTest` and `:app:connectedDebugAndroidTest`.
- Uploads JUnit reports and crash-only logcat evidence, separated by API level.
- Uses synthetic test inputs. No personal voice recordings, production secrets,
  APKs containing model weights, or raw audio are uploaded.

## Optional speaker model integrity hold

The 3D-Speaker model is an optional owner-voice enrollment dependency. The
currently pinned upstream asset fails SHA-256 verification in CI. The lab
therefore invokes Gradle with `-PjarvisSkipOptionalSpeakerModel=true` rather
than weakening or replacing the hash.

This deliberately excludes real speaker enrollment from this CI profile. The
instrumented `OptionalSpeakerModelFailClosedInstrumentedTest` verifies that
when the model asset is absent, enrollment returns
`NATIVE_UNAVAILABLE`; it must not create an identity result or grant access.
The production model acquisition path remains strict and hash-pinned.

The hold can be removed only after independently verifying the exact upstream
artifact bytes, size, provenance and license, updating the pin with a test, and
running the full instrumentation suite with the verified asset.

## What this lab can verify

- Kotlin/JVM unit behavior and Android instrumentation across API levels.
- App startup/build compatibility, permission gates, service lifecycle paths
  covered by existing instrumented tests, and JNI/native smoke paths.
- Safe failure when the optional speaker model is unavailable.
- Regressions reproducibly tied to the tested commit SHA.

## What it cannot certify

- Wake-word accuracy in Chilean Spanish, FAR/FRR or anti-replay performance
  using real speakers.
- Real microphone quality, room noise, echo, Bluetooth latency or audio routing.
- Vivo/Funtouch behavior with the screen locked, real thermal throttling,
  battery drain, sustained memory pressure or physical-device performance.
- Correctness of every spoken answer or the complete user experience.

The existing dedicated GGUF workflow remains separate because it downloads a
verified model fixture and measures actual native inference. Its limited
four-repeat measurements are exploratory and are not a complete voice
ASR → GGUF → TTS certification.

## Evidence interpretation

A green workflow means only that the tests in that workflow passed on the
specified emulator image. It does not mean JARVIS is complete, physically
validated, or ready for unrestricted device control. A failed or skipped
test is not counted as passing.
