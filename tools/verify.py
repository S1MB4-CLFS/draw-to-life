"""Check the compiled APK and/or Windows installer against this source tree."""
import argparse, gzip, hashlib, json, shutil, subprocess, tempfile, zipfile
from pathlib import Path
cli = argparse.ArgumentParser()
cli.add_argument('--apk', type=Path)
cli.add_argument('--exe', type=Path)
args = cli.parse_args()
if not args.apk and not args.exe:
    cli.error('supply --apk, --exe, or both')
root=Path(__file__).resolve().parents[1]
def verify(artifact, studio):
    for src in (root/'studio').iterdir():
        assert (studio/src.name).read_bytes()==src.read_bytes(), str(src)
    subprocess.run(['node',str(root/'tests/studio.cjs'),str(studio)],check=True)
    print(hashlib.sha256(artifact.read_bytes()).hexdigest(),artifact.name)
with tempfile.TemporaryDirectory() as directory:
    tmp=Path(directory)
    if args.apk:
        subprocess.run(['apksigner','verify','--print-certs',str(args.apk)],check=True)
        subprocess.run(['zipalign','-c','-P','16','4',str(args.apk)],check=True)
        badging=subprocess.check_output(['aapt','dump','badging',str(args.apk)],text=True)
        assert 'android.permission.INTERNET' not in badging
        assert "package: name='com.drawtolife.draw_to_life'" in badging
        with zipfile.ZipFile(args.apk) as archive:
            assert archive.testzip() is None
            for abi in ['arm64-v8a','armeabi-v7a','x86_64']:
                for lib in ['libapp.so','libflutter.so']:
                    assert archive.getinfo(f'lib/{abi}/{lib}').file_size>0
            pages = archive.read('assets/flutter_assets/assets/colouring.gz')
            assert pages == (root/'assets/colouring.gz').read_bytes()
            book = json.loads(gzip.decompress(pages))
            assert len(book)==64 and all(sheet['rows'] and sheet['type'] for sheet in book)
        print('PASS signed offline Android app with 64 bundled colouring pages')
        print(hashlib.sha256(args.apk.read_bytes()).hexdigest(),args.apk.name)
    if args.exe:
        seven=shutil.which('7z') or shutil.which('7zz')
        if not seven:
            raise SystemExit('Install 7-Zip or put 7zz on PATH')
        subprocess.run([seven,'x','-y','-o'+str(tmp),str(args.exe)],check=True,stdout=subprocess.DEVNULL)
        for item in ['DrawToLife.exe','Microsoft.Web.WebView2.Core.dll','Microsoft.Web.WebView2.WinForms.dll','WebView2Loader.dll']:
            assert (tmp/item).read_bytes()[:2]==b'MZ'
        verify(args.exe,tmp/'studio')
