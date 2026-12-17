"""Build from Linux or Windows using Python 3, .NET SDK 8 and NSIS 3."""
from pathlib import Path
import hashlib, os, shutil, subprocess, zipfile, urllib.request

root = Path(__file__).resolve().parents[1]
os.chdir(root)
out = root / 'build/win64'
cache = root / 'build/tools'
cache.mkdir(parents=True, exist_ok=True)

def package(name, version, sha):
    key = name + '.' + version
    file = cache / (key+'.nupkg')
    if not file.exists():
        urllib.request.urlretrieve('https://api.nuget.org/v3-flatcontainer/'+name+'/'+version+'/'+file.name, file)
    if hashlib.sha256(file.read_bytes()).hexdigest() != sha:
        raise SystemExit('Unexpected checksum for '+file.name)
    folder = cache / key
    with zipfile.ZipFile(file) as archive:
        archive.extractall(folder)
    return folder

ref = package('microsoft.netframework.referenceassemblies.net48','1.0.3',
              '8a7e348538e7eb91351696911689f49e3d4f63f8bab517432bbe159b8b1104a2') / 'build/.NETFramework/v4.8'
sdk = package('microsoft.web.webview2','1.0.2903.40',
              'ef128016dd1e51c59178c827ed5b8aa3322c57afa8675d930f8109505542ad74')
versions = subprocess.check_output(['dotnet','--list-sdks'], text=True).splitlines()
version, path = next(x for x in reversed(versions) if x.startswith('8.')).split(' [', 1)
csc = Path(path.rstrip(']')) / version / 'Roslyn/bincore/csc.dll'
if out.exists():
    shutil.rmtree(out)
out.mkdir()
shutil.copytree('studio',out/'studio')
shutil.copy('LICENSE',out/'LICENSE.txt')
for name in ['LICENSE.txt','NOTICE.txt']:
    shutil.copy(sdk/name,out/('WebView2-'+name))
shutil.copy(sdk/'runtimes/win-x64/native/WebView2Loader.dll',out)
refs = [ref/(f+'.dll') for f in ('mscorlib','System','System.Core','System.Drawing','System.Windows.Forms')]
for lib in ['Core','WinForms']:
    dll = sdk/'lib/net462'/('Microsoft.Web.WebView2.'+lib+'.dll')
    shutil.copy(dll,out)
    refs.append(dll)
subprocess.run(['dotnet',str(csc),'-nologo','-nostdlib','-deterministic','-target:winexe',
                '-platform:x64','-optimize+','-win32icon:windows/star.ico',
                '-win32manifest:windows/Studio.manifest','-out:build/win64/DrawToLife.exe',
                *['-r:'+str(p) for p in refs], 'windows/Studio.cs'],check=True)
subprocess.run(['makensis','windows/installer.nsi'],check=True)
