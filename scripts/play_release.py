"""CI-only release preparation. Never reads existing environment/signing files."""
import argparse
import base64
import json
import os
from pathlib import Path
import re
import sys


def write_new(path, content):
    """Exclusive, private files: never overwrite local credentials."""
    fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    try:
        with os.fdopen(fd, 'wb') as stream:
            stream.write(content)
    except OSError:
        path.unlink(missing_ok=True)
        raise


def java_value(value):
    # Escaping every UTF-16 code unit also handles spaces, separators and newlines.
    raw = value.encode('utf-16-be')
    return ''.join('\\u' + raw[i:i + 2].hex() for i in range(0, len(raw), 2))


def prepare_config():
    files = {
        Path('.env.development'): ('ADMOB_APP_ID_ANDROID=ca-app-pub-3940256099942544~3347511713\n'
                                  'ADMOB_BANNER_ANDROID=ca-app-pub-3940256099942544/6300978111\n'),
        Path('.env.production'): ('ADMOB_APP_ID_ANDROID=ca-app-pub-9060321586438242~1420669787\n'
                                 'ADMOB_BANNER_ANDROID=ca-app-pub-9060321586438242/1635859645\n'
                                 'ADMOB_INTERSTITIAL_ANDROID=ca-app-pub-9060321586438242/4180702289\n'),
    }
    if any(p.exists() or p.is_symlink() for p in files):
        raise ValueError('target already exists')
    created = []
    try:
        for path, text in files.items():
            write_new(path, text.encode())
            created.append(path)
    except OSError:
        for path in created:
            path.unlink(missing_ok=True)
        raise


def signing_paths():
    temp = Path(os.environ['PLAY_RELEASE_TEMP'])
    if not temp.is_absolute():
        raise ValueError('PLAY_RELEASE_TEMP must be absolute')
    return temp, Path('android/key.properties')


def prepare_signing():
    temp, properties = signing_paths()
    if temp.exists() or temp.is_symlink() or properties.exists() or properties.is_symlink():
        raise ValueError('target already exists')
    try:
        values = [os.environ[k] for k in ('ANDROID_STORE_PASSWORD', 'ANDROID_KEY_PASSWORD',
                                         'ANDROID_KEY_ALIAS', 'PLAY_SERVICE_ACCOUNT_JSON')]
        if not all(v.strip() for v in values):
            raise ValueError()
        keystore = base64.b64decode(os.environ['ANDROID_KEYSTORE_BASE64'], validate=True)
        account = json.loads(values[3])
        if (not keystore or not isinstance(account, dict) or account.get('type') != 'service_account'
                or not all(isinstance(account.get(k), str) and account[k].strip()
                           for k in ('client_email', 'private_key'))):
            raise ValueError()
    except (KeyError, ValueError, TypeError):
        raise ValueError('invalid or missing signing credentials') from None
    pairs = dict(storeFile=(temp / 'upload.jks').as_posix(), storePassword=values[0],
                 keyPassword=values[1], keyAlias=values[2])
    text = ''.join(f'{key}={java_value(value)}\n' for key, value in pairs.items())
    temp.mkdir(mode=0o700)
    try:
        # Only the invocation that created this directory may authorize cleanup.
        write_new(temp / 'owns-directory', b'')
    except OSError:
        temp.rmdir()  # Marker failure happened before any credential files were created.
        raise
    owns_properties = False
    try:
        write_new(temp / 'upload.jks', keystore)
        write_new(temp / 'service-account.json', values[3].encode())
        write_new(properties, text.encode('ascii'))
        owns_properties = True
        write_new(temp / 'owns-properties', b'')
    except OSError:
        # No successful handoff: remove only files this invocation created.
        if owns_properties:
            properties.unlink(missing_ok=True)
        cleanup()
        raise


def cleanup():
    temp, properties = signing_paths()
    marker = temp / 'owns-directory'
    if temp.is_symlink() or not marker.is_file() or marker.is_symlink():
        return
    if (temp / 'owns-properties').exists():
        properties.unlink(missing_ok=True)
    for name in ('upload.jks', 'service-account.json', 'owns-properties', 'owns-directory'):
        (temp / name).unlink(missing_ok=True)
    temp.rmdir()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('mode', choices=['validate-tag', 'prepare-config', 'prepare-signing', 'cleanup'])
    parser.add_argument('tag', nargs='?', help='validate-tag only: vX.Y.Z+N; positive N <= 2100000000')
    args = parser.parse_args()
    try:
        if args.mode == 'validate-tag':
            number = r'(?:0|[1-9][0-9]*)'
            match = re.fullmatch(rf'v({number}\.{number}\.{number})\+([1-9][0-9]{{0,9}})', args.tag or '')
            if not match or int(match[2]) > 2100000000:
                raise ValueError('invalid tag; expected vX.Y.Z+N with 1 <= N <= 2100000000')
            print(f'version_name={match[1]}\nversion_code={match[2]}')
        else:
            if args.tag is not None:
                raise ValueError('unexpected tag argument')
            {'prepare-config': prepare_config, 'prepare-signing': prepare_signing,
             'cleanup': cleanup}[args.mode]()
    except (ValueError, KeyError, OSError):
        # Only controlled validation messages; filesystem errors must not expose paths/values.
        error = sys.exc_info()[1]
        message = str(error) if isinstance(error, ValueError) else 'preparation or cleanup failed'
        print(f'play-release: {message}', file=sys.stderr)
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
