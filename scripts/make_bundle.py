"""Make a macOS .app self-contained: copy every non-system dylib its engine binary needs (recursively) into
Contents/Frameworks, point all references at them via @rpath and ad-hoc sign the bundle.

Usage: python3 make_bundle.py <App.app> [binary name in Contents/MacOS, default: CFBundleExecutable]
"""
import os
import plistlib
import shutil
import subprocess
import sys

SYSTEM = ('/usr/lib/', '/System/')


def run(*args):
    return subprocess.run(args, check=True, capture_output=True, text=True).stdout


def references(path):
    return [line.strip().split(' (')[0] for line in run('otool', '-L', path).splitlines()[1:]]


def own_id(path):
    lines = run('otool', '-D', path).splitlines()
    return lines[1].strip() if len(lines) > 1 else None


def rpaths(path):
    lines = run('otool', '-l', path).splitlines()
    return [lines[i + 2].split()[1] for i, line in enumerate(lines) if 'cmd LC_RPATH' in line]


def resolve(ref, loader, exe_dir):
    if ref.startswith('@rpath/'):
        for rp in rpaths(loader):
            rp = rp.replace('@loader_path', os.path.dirname(loader)).replace('@executable_path', exe_dir)
            candidate = os.path.join(rp, ref[len('@rpath/'):])
            if os.path.exists(candidate):
                return os.path.realpath(candidate)
        raise SystemExit(f'cannot resolve {ref} needed by {loader}')
    if ref.startswith('@loader_path/'):
        return os.path.realpath(os.path.join(os.path.dirname(loader), ref[len('@loader_path/'):]))
    return os.path.realpath(ref)


def main():
    app = os.path.abspath(sys.argv[1])
    info = plistlib.load(open(os.path.join(app, 'Contents', 'Info.plist'), 'rb'))
    exe = os.path.join(app, 'Contents', 'MacOS', sys.argv[2] if len(sys.argv) > 2 else info['CFBundleExecutable'])
    exe_dir = os.path.dirname(exe)
    frameworks = os.path.join(app, 'Contents', 'Frameworks')
    shutil.rmtree(frameworks, ignore_errors=True)
    os.makedirs(frameworks)

    bundled, queue = {}, [exe]
    while queue:
        loader = queue.pop()
        for ref in references(loader):
            if ref.startswith(SYSTEM) or ref == own_id(loader):
                continue
            real = resolve(ref, loader, exe_dir)
            if real not in bundled:
                bundled[real] = os.path.basename(real)
                queue.append(real)
    source_of = {name: real for real, name in bundled.items()}
    if len(source_of) != len(bundled):
        raise SystemExit('two different dylibs share a file name')

    for real, name in bundled.items():
        shutil.copy2(real, os.path.join(frameworks, name))
        os.chmod(os.path.join(frameworks, name), 0o755)

    def rewrite(path, source, is_exe):
        args = ['install_name_tool'] + ([] if is_exe else ['-id', '@rpath/' + os.path.basename(path)])
        for ref in references(path):
            if ref.startswith(SYSTEM) or (not is_exe and ref == own_id(path)):
                continue
            args += ['-change', ref, '@rpath/' + bundled[resolve(ref, source, exe_dir)]]
        for rp in rpaths(path):
            args += ['-delete_rpath', rp]
        args += ['-add_rpath', '@executable_path/../Frameworks' if is_exe else '@loader_path']
        run(*args, path)

    for name, real in source_of.items():
        rewrite(os.path.join(frameworks, name), real, False)
    rewrite(exe, exe, True)

    for name in source_of:
        run('codesign', '--force', '--sign', '-', os.path.join(frameworks, name))
    run('codesign', '--force', '--deep', '--sign', '-', app)

    leftovers = [f'{os.path.basename(p)} -> {r}' for p in [exe] + [os.path.join(frameworks, n) for n in source_of]
                 for r in references(p) if not r.startswith(SYSTEM + ('@rpath/',))]
    if leftovers:
        raise SystemExit('unbundled references remain:\n' + '\n'.join(leftovers))
    print(f'bundled {len(source_of)} dylibs')


if __name__ == '__main__':
    main()
