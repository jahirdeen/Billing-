# -*- mode: python ; coding: utf-8 -*-
import os

block_cipher = None

datas = [
    ('deen_billing.ico', '.'),
    ('nodejs/node.exe', 'nodejs'),
    ('backend/src', 'backend/src'),
    ('backend/node_modules', 'backend/node_modules'),
    ('backend/package.json', 'backend'),
    ('backend/data/deen_billing.db', 'backend/data'),
    ('frontend/dist', 'frontend/dist'),
]

a = Analysis(
    ['desktop_app.py'],
    pathex=[],
    binaries=[],
    datas=datas,
    hiddenimports=[
        'clr',
        'clr_loader',
        'pythonnet',
        'webview',
        'webview.platforms.winforms',
        'webview.platforms.edgechromium',
    ],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[],
    win_no_prefer_redirects=False,
    win_private_assemblies=False,
    cipher=block_cipher,
    noarchive=False,
)
pyz = PYZ(a.pure, a.zipped_data, cipher=block_cipher)

exe = EXE(
    pyz,
    a.scripts,
    [],
    exclude_binaries=True,
    name='DEEN Billing',
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=False,
    console=False,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch=None,
    codesign_identity=None,
    entitlements_file=None,
    icon='deen_billing.ico',
)

coll = COLLECT(
    exe,
    a.binaries,
    a.zipfiles,
    a.datas,
    strip=False,
    upx=False,
    upx_exclude=[],
    name='DEEN Billing',
)

