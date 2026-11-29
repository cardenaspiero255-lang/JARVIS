"""Diagnostics for the pinned optional speaker-model artifact."""
import hashlib
import importlib.util
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "tools/prepare_speaker_model.py"
SPEC = importlib.util.spec_from_file_location("speakerprep", SCRIPT)
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)


class SpeakerModelDiagnosticsTest(unittest.TestCase):
    def test_hash_mismatch_reports_actual_digest_and_byte_count(self):
        payload = b"not-the-pinned-speaker-model"
        actual = hashlib.sha256(payload).hexdigest()

        class Response:
            url = "https://models.example.invalid/speaker.onnx"
            def __enter__(self):
                import io
                return io.BytesIO(payload)
            def __exit__(self, *_args):
                return False

        with tempfile.TemporaryDirectory() as tmp, \\
             patch.object(MODULE, "MIN_SIZE", 1), \\
             patch.object(MODULE, "MAX_SIZE", 1024), \\
             patch.object(MODULE, "urlopen", return_value=Response()):
            with self.assertRaises(ValueError) as raised:
                MODULE.prepare(Path(tmp))
            message = str(raised.exception)
            self.assertIn(actual, message)
            self.assertIn(str(len(payload)), message)
            self.assertFalse((Path(tmp) / "verified_sherpa_speaker/model.onnx").exists())


if __name__ == "__main__":
    unittest.main()
