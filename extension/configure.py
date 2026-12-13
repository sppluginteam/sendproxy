# vim: set sts=2 ts=8 sw=2 tw=99 et:
"""
SendProxy Manager - AMBuild configure script.

Supports SourceMod 1.12/1.13 and x86/x64 builds for css, dods and hl2dm.
Pass --arch=x86 (default) or --arch=x64.

A Metamod:Source checkout may be supplied with --mms-path, but it is
optional: this extension is a plain SourceMod extension.

Requires AMBuild 2.2.4 or later.
"""

import os
import sys
try:
    from ambuild2 import run
except:
    try:
        import ambuild
        sys.stderr.write('It looks like you have AMBuild 1 installed, but this project uses AMBuild 2.\n')
        sys.stderr.write('Upgrade to the latest version of AMBuild to continue.\n')
    except:
        sys.stderr.write('AMBuild must be installed to build this project.\n')
        sys.stderr.write('http://www.alliedmods.net/ambuild\n')
    sys.exit(1)

# Hack to show a decent upgrade message, which wasn't done until 2.2.
ambuild_version = getattr(run, 'CURRENT_API', '2.1')
if ambuild_version.startswith('2.1'):
    sys.stderr.write("AMBuild 2.2 or higher is required; please update\n")
    sys.exit(1)

# The source path is the directory containing this script (the "extension"
# folder), which holds AMBuildScript / AMBuilder / PackageScript.
source_path = os.path.dirname(os.path.abspath(__file__))

builder = run.BuildParser(sourcePath=source_path, api='2.2')
builder.options.add_argument('--mms-path', type=str, dest='mms_path', default=None,
                           help='Path to Metamod:Source')
builder.options.add_argument('--sm-path', type=str, dest='sm_path', default=None,
                           help='Path to SourceMod')
builder.options.add_argument('--hl2sdk-root', type=str, dest='hl2sdk_root', default=None,
                           help='Root search folder for HL2SDKs')
builder.options.add_argument('--enable-debug', action='store_const', const='1', dest='debug',
                           help='Enable debugging symbols')
builder.options.add_argument('--enable-optimize', action='store_const', const='1', dest='opt',
                           help='Enable optimization')
builder.options.add_argument('-s', '--sdks', default='css,dods,hl2dm', dest='sdks',
                           help='Build against specified SDKs; "all", "present", or '
                                'comma-delimited engine names (default: %default)')
builder.options.add_argument('--arch', default='x86', dest='arch',
                           choices=['x86', 'x64'],
                           help='Target architecture (default: %default)')
builder.Configure()