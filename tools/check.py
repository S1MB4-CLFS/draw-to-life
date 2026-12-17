"""Run both gallery suites and transfer synthetic art in each direction."""
from pathlib import Path
import os, shutil, subprocess, tempfile

root = Path(__file__).resolve().parents[1]
os.chdir(root)
with tempfile.TemporaryDirectory() as temp:
    # Each test produces a two-picture backup via its normal export handler.
    # No actual project or user gallery is read.
    env = dict(os.environ, DTL_TEST_EXCHANGE=temp)
    def run(program, *args):
        subprocess.run([shutil.which(program) or program, *args], check=True, env=env)
    run('node', 'tests/studio.cjs')
    run('flutter', '--no-version-check', 'test', '--no-pub', '-r', 'expanded')
    assert (Path(temp) / 'android.json').is_file()
    run('node', 'tests/studio.cjs')
    print('PASS Android and Windows accepted one another’s exported pictures.')
