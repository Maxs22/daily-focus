"""Release contract tests; all credentials and generated files are fake/temp-only."""
import base64
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
HELPER = ROOT / 'scripts/play_release.py'
WORKFLOW = ROOT / '.github/workflows/play-store-release.yml'
ERROR = 'play-release: invalid tag; expected vX.Y.Z+N with 1 <= N <= 2100000000\n'


class ReleaseTests(unittest.TestCase):
    def setUp(self):
        self.scratch = tempfile.TemporaryDirectory()
        self.addCleanup(self.scratch.cleanup)
        self.root = Path(self.scratch.name)
        (self.root / 'android').mkdir()
        self.env = {k: v for k, v in os.environ.items() if not k.startswith(('PLAY_', 'ANDROID_'))}
        self.env['PLAY_RELEASE_TEMP'] = str(self.root / 'private')

    def cli(self, *args, cwd=None):
        return subprocess.run([sys.executable, '-B', str(HELPER), *args],
                              cwd=cwd or self.root, env=self.env, capture_output=True, text=True)

    def assertResult(self, result, code=0, out='', err=''):
        self.assertEqual((result.returncode, result.stdout, result.stderr), (code, out, err))

    def files(self):
        return sorted(p.relative_to(self.root).as_posix() for p in self.root.rglob('*') if p.is_file())

    def credentials(self):
        self.env.update(ANDROID_KEYSTORE_BASE64=base64.b64encode(b'fake-keystore').decode(),
                        ANDROID_STORE_PASSWORD=' pass:=\\\nñ', ANDROID_KEY_PASSWORD='key-pass',
                        ANDROID_KEY_ALIAS='upload', PLAY_SERVICE_ACCOUNT_JSON=json.dumps({
                            'type': 'service_account', 'client_email': 'fake@example.invalid',
                            'private_key': 'fake-key'}))

    def test_release_keeps_room_database_constructors(self):
        # Without this rule R8 strips them and the app crashes on launch.
        root = Path(__file__).resolve().parents[1]
        rules = (root / 'android/app/proguard-rules.pro').read_text(encoding='utf-8')
        self.assertIn('extends androidx.room.RoomDatabase { <init>(); }', rules)

    def test_release_16_metadata_matches_tag(self):
        version_lines = [line for line in (ROOT / 'pubspec.yaml').read_text().splitlines()
                         if line.startswith('version:')]
        self.assertEqual(version_lines, ['version: 2.0.0+16'])
        self.assertResult(self.cli('validate-tag', 'v2.0.0+16'),
                          out='version_name=2.0.0\nversion_code=16\n')
        self.assertEqual(self.files(), [])

    def test_tag_mapping_boundaries(self):
        for tag, out in [('v0.0.0+1', 'version_name=0.0.0\nversion_code=1\n'),
                         ('v2.10.3+2100000000', 'version_name=2.10.3\nversion_code=2100000000\n')]:
            with self.subTest(tag=tag):
                self.assertResult(self.cli('validate-tag', tag), out=out)
                self.assertEqual(self.files(), [])

    def test_invalid_tags_leave_no_artifacts(self):
        for tag in ['v1.2.3', '1.2.3+4', 'v01.2.3+4', 'v1.2.3+01', 'v1.2.3+0',
                    'v1.2.3+2100000001', 'v1.2.3+4-beta', 'v1.2.3+4\n', 'v١.2.3+4']:
            with self.subTest(tag=tag):
                self.assertResult(self.cli('validate-tag', tag), 1, err=ERROR)
                self.assertEqual(self.files(), [])

    def test_public_config_only_and_no_overwrite(self):
        self.credentials()
        self.assertResult(self.cli('prepare-config'))
        production = (self.root / '.env.production').read_text()
        self.assertEqual(production, 'ADMOB_APP_ID_ANDROID=ca-app-pub-9060321586438242~1420669787\n'
                         'ADMOB_BANNER_ANDROID=ca-app-pub-9060321586438242/1635859645\n'
                         'ADMOB_INTERSTITIAL_ANDROID=ca-app-pub-9060321586438242/4180702289\n')
        development = (self.root / '.env.development').read_text()
        self.assertIn('ca-app-pub-3940256099942544/6300978111', development)
        self.assertNotIn('fake', production + development)
        before = {p: (self.root / p).read_bytes() for p in self.files()}
        self.assertResult(self.cli('prepare-config'), 1, err='play-release: target already exists\n')
        self.assertEqual(before, {p: (self.root / p).read_bytes() for p in self.files()})

    def test_signing_and_idempotent_cleanup(self):
        self.credentials()
        self.assertResult(self.cli('prepare-signing'))
        self.assertEqual((self.root / 'private/upload.jks').read_bytes(), b'fake-keystore')
        self.assertEqual(json.loads((self.root / 'private/service-account.json').read_text())['type'],
                         'service_account')
        properties = (self.root / 'android/key.properties').read_text()
        self.assertIn('storeFile=', properties)
        self.assertIn('storePassword=\\u0020', properties)
        self.assertNotIn('key-pass', properties)  # Unicode escapes round-trip in Java Properties.
        self.assertResult(self.cli('cleanup'))
        self.assertResult(self.cli('cleanup'))
        self.assertEqual(self.files(), [])

    def test_invalid_credentials_are_atomic(self):
        for key, value in [('ANDROID_KEYSTORE_BASE64', '!'), ('ANDROID_STORE_PASSWORD', ''),
                           ('ANDROID_KEY_PASSWORD', '  '), ('ANDROID_KEY_ALIAS', ''),
                           ('PLAY_SERVICE_ACCOUNT_JSON', '{}'), ('PLAY_SERVICE_ACCOUNT_JSON', 'bad')]:
            with self.subTest(key=key, value=value):
                self.credentials()
                self.env[key] = value
                self.assertResult(self.cli('prepare-signing'), 1,
                                  err='play-release: invalid or missing signing credentials\n')
                self.assertEqual(self.files(), [])
                self.assertFalse((self.root / 'private').exists())

    def test_existing_signing_is_preserved(self):
        self.credentials()
        target = self.root / 'android/key.properties'
        target.write_text('existing')
        self.assertResult(self.cli('prepare-signing'), 1, err='play-release: target already exists\n')
        self.assertEqual(target.read_text(), 'existing')
        self.assertResult(self.cli('cleanup'))
        self.assertEqual(target.read_text(), 'existing')
        self.assertEqual(self.files(), ['android/key.properties'])

    def test_rejected_temp_directory_survives_cleanup(self):
        self.credentials()
        private = self.root / 'private'
        private.mkdir()
        originals = {
            'private/upload.jks': b'original-keystore\x00\xff',
            'private/service-account.json': b'original-account\r\n',
            'private/owns-properties': b'',
            'android/key.properties': b'original-properties\r\n',
        }
        for name, content in originals.items():
            (self.root / name).write_bytes(content)
        self.assertResult(self.cli('prepare-signing'), 1, err='play-release: target already exists\n')
        self.assertEqual(originals, {p: (self.root / p).read_bytes() for p in self.files()})
        self.assertResult(self.cli('cleanup'))
        self.assertTrue(private.is_dir())
        self.assertEqual(originals, {p: (self.root / p).read_bytes() for p in self.files()})

    def test_partial_filesystem_failure_rolls_back(self):
        self.credentials()
        workspace = self.root / 'without-android'
        workspace.mkdir()
        self.assertResult(self.cli('prepare-signing', cwd=workspace), 1,
                          err='play-release: preparation or cleanup failed\n')
        self.assertFalse((self.root / 'private').exists())
        self.assertEqual(self.files(), [])
        self.assertResult(self.cli('cleanup', cwd=workspace))
        self.assertFalse((workspace / 'android').exists())

    def test_cleanup_without_credentials_is_noop(self):
        self.assertResult(self.cli('cleanup'))
        self.assertEqual(self.files(), [])
        self.assertFalse((self.root / 'private').exists())

    def test_release_source_is_develop_with_tag_only_publication(self):
        text = WORKFLOW.read_text()
        trigger = text.split('\non:\n', 1)[1].split('\npermissions:', 1)[0]
        self.assertEqual(trigger, "  push:\n    tags: ['v*']\n")
        self.assertIn('Validate tag and develop ancestry before release credentials', text)
        self.assertIn('git fetch origin develop\n'
                      '          git merge-base --is-ancestor HEAD origin/develop', text)
        self.assertNotIn('origin/main', text)

    def test_workflow_temp_path_uses_supported_step_context(self):
        text = WORKFLOW.read_text()
        job_settings, steps = text.split('    steps:\n', 1)
        self.assertNotIn('${{ runner.', job_settings,
                         'runner context is unavailable in job-level env')
        initializer = steps.split('      - name: Initialize release temporary path\n', 1)[1]
        initializer = initializer.split('      - uses:', 1)[0]
        self.assertIn('        shell: bash\n', initializer)
        self.assertIn("          printf 'PLAY_RELEASE_TEMP=%s/play-release-%s-%s\\n' "
                      '"$RUNNER_TEMP" "$GITHUB_RUN_ID" "$GITHUB_RUN_ATTEMPT" '
                      '>> "$GITHUB_ENV"', initializer)
        self.assertLess(text.index('Initialize release temporary path'), text.index('secrets.'))
        self.assertIn('serviceAccountJson: ${{ env.PLAY_RELEASE_TEMP }}/service-account.json', text)
        self.assertIn('if: always()', text)
        self.assertIn('play_release.py cleanup', text)

    def test_workflow_production_gates(self):
        self.assertTrue(WORKFLOW.is_file(), 'production workflow missing')
        text = WORKFLOW.read_text()
        for required in ["tags: ['v*']", 'contents: read', 'persist-credentials: false',
                         'fetch-depth: 0', 'environment: production', 'cancel-in-progress: false',
                         'git fetch origin develop', 'git merge-base --is-ancestor HEAD origin/develop',
                         'validate-tag', 'flutter test', 'flutter-version: 3.50.4',
                         'java-version: 21', 'distribution: temurin', 'track: production',
                         'status: completed', 'changesNotSentForReview: false',
                         'packageName: com.dailyfocus.app.daily_focus',
                         'releaseFiles: build/app/outputs/bundle/release/app-release.aab',
                         'if: always()', 'play_release.py cleanup']:
            self.assertIn(required, text)
        for forbidden in ['branches:', 'workflow_dispatch:', 'continue-on-error', 'dailyFocusDiagnostic',
                          'serviceAccountJsonPlainText', 'set -x']:
            self.assertNotIn(forbidden, text)
        self.assertLess(text.index('validate-tag'), text.index('secrets.'))
        self.assertLess(text.index('merge-base'), text.index('secrets.'))
        self.assertLess(text.index('flutter test'), text.index('prepare-signing'))
        self.assertLess(text.index('flutter test'), text.index('upload-google-play'))
        for sha in ['3d3c42e5aac5ba805825da76410c181273ba90b1',
                    'd1374f8ac74474200d16ef8ecee22c7ae7a51880',
                    '1a449444c387b1966244ae4d4f8c696479add0b2',
                    'e738b9dd8f2476ea806d921b64aacd24f34515a5']:
            self.assertIn('@' + sha, text)


if __name__ == '__main__':
    unittest.main()
