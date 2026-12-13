# vim: set sts=2 ts=8 sw=2 tw=99 et:
"""
SendProxy Manager - AMBuild configure script.

Supports SourceMod 1.12/1.13, Metamod:Source 1.12/2.0, and x86/x64 builds
for css, dods and hl2dm. Pass --arch=x86 (default) or --arch=x64.
"""

import sys
from ambuild2 import run

builder = run.PrepareBuild(sourcePath=sys.path[0])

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
