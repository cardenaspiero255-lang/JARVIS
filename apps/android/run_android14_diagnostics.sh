#!/usr/bin/env bash
# Called as ONE bash process inside the Android emulator action.
# Preserve diagnostics even if Gradle returns nonzero or Android process aborts.
set -uo pipefail
api_level="${ANDROID_API_LEVEL:-34}"
out="app/build/diagnostics/android${api_level}"
mkdir -p "$out"
adb logcat -c || true
echo "=== Android 14 JNI instrumented tests; SHA=${GITHUB_SHA:-unknown} ==="
unit_result=0
if gradle --no-daemon -PjarvisSkipOptionalSpeakerModel=true :app:testDebugUnitTest; then
  echo "UNIT_TESTS_PASS"
else
  unit_result=$?
  echo "UNIT_TESTS_FAIL: $unit_result"
fi
instrumented_result=0
if gradle --no-daemon -PjarvisSkipOptionalSpeakerModel=true :app:connectedDebugAndroidTest; then
  echo "INSTRUMENTED_TESTS_PASS"
else
  instrumented_result=$?
  echo "INSTRUMENTED_TESTS_FAIL: $instrumented_result"
fi
result=$unit_result
if [[ "$result" -eq 0 ]]; then
  result=$instrumented_result
fi
echo "=== Instrumented test exit: $result ==="
find app/build/outputs/androidTest-results app/build/test-results -type f -name '*.xml' -print -exec grep -n -A 35 -B 2 '<failure\|<error' {} \; 2>/dev/null || true
adb logcat -d -b crash -v threadtime > "$out/crash-logcat.txt" 2>&1 || true
adb logcat -d -v threadtime > "$out/full-logcat.txt" 2>&1 || true
grep -nE -A 12 -B 9 "FATAL EXCEPTION|Fatal signal|SIGSEGV|tombstone|sherpa|onnxruntime|Abort message|KWS_NATIVE_DIAG|AndroidRuntime" "$out/full-logcat.txt" | tail -n 240 || true
echo "Diagnostic logs: $out"
exit "$result"
