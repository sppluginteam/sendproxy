# vim: set sts=2 ts=8 sw=2 tw=99 et:
"""
SendProxy Manager - AMBuild configure script.

Supports SourceMod 1.12/1.13, Metamod:Source 1.12/2.0, and x86/x64 builds
for css, dods and hl2dm. Pass --arch=x86 (default) or --arch=x64.

Requires AMBuild 2.2.4 or later.
"""

import sys
from ambuild2 import run

API_VERSION = '2.2.4'

if not run.HasAPI(API_VERSION):
    sys.stderr.write('AMBuild {0} must be installed to build this project.\n'.format(API_VERSION))
    sys.stderr.write('http://www.alliedmods.net/ambuild\n')
    sys.exit(1)

builder = run.BuildParser(sourcePath=sys.path[0], api=API_VERSION)

builder.options.add_option('--hl2sdk-root', type=str, dest='hl2sdk_root', default=None,
                           help='Root search folder for HL2SDKs')
builder.options.add_option('--mms-path', type=str, dest='mms_path', default=None,
                           help='Path to Metamod:Source')
builder.options.add_option('--sm-path', type=str, dest='sm_path', default=None,
                           help='Path to SourceMod')
builder.options.add_option('--enable-debug', action='store_const', const='1', dest='debug',
                           help='Enable debugging symbols')
builder.options.add_option('--enable-optimize', action='store_const', const='1', dest='opt',
                           help='Enable optimization')
builder.options.add_option('-s', '--sdks', default='css,dods,hl2dm', dest='sdks',
                           help='Build against specified SDKs; "all", "present", or '
                                'comma-delimited engine names (default: %default)')
builder.options.add_option('--arch', default='x86', dest='arch',
                           choices=['x86', 'x64'],
                           help='Target architecture (default: %default)')

builder.Configure()
