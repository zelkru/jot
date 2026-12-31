#!/bin/sh
# Builds the installer, dist/jot-setup.exe, from dist/jot.exe. Needs NSIS (makensis).
set -eu
cd "$(dirname "$0")/.."
version=$(sed -n 's/^version = "\(.*\)"/\1/p' Cargo.toml | head -1)
makensis -V2 -WX -INPUTCHARSET UTF8 "-DVERSION=$version" -DEXE=../dist/jot.exe -DOUTPUT=../dist/jot-setup.exe "$@" assets/installer.nsi
ls -l dist/jot-setup.exe
