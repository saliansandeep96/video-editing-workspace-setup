#!/usr/bin/env bash
# Installs the editing tools into this folder, at the versions this workspace was tested with.
# Never uses admin rights: if something is missing from your system, it tells you and stops.
# Safe to run again; finished steps are skipped.
set -euo pipefail
cd "$(dirname "$0")"

WHISPER_COMMIT=c331e9ca30b539cb5104150cabd654b6d6cd011c
HYPERFRAMES_COMMIT=afa289a529646452fb9b69e71abe132c6bcf5f24
AUTO_EDITOR_VERSION=31.13.0

missing=()
for c in git curl cmake make c++ ffmpeg ffprobe node bun; do
  command -v "$c" >/dev/null || missing+=("$c")
done
if [ ${#missing[@]} -gt 0 ]; then
  echo "Install these first, then run this again: ${missing[*]}" >&2
  echo "(bun: https://bun.sh, node 22.19 or newer: https://nodejs.org)" >&2
  exit 1
fi
if ! node -e 'const [a,b]=process.versions.node.split(".").map(Number);process.exit(a>22||(a===22&&b>=19)?0:1)'; then
  echo "Node 22.19 or newer is needed; found $(node -v)" >&2
  exit 1
fi

case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) platform=linux-x86_64 ;;
  Linux-aarch64) platform=linux-aarch64 ;;
  Darwin-arm64) platform=macos-arm64 ;;
  *) echo "auto-editor has no ready-made download this script can use for $(uname -s) $(uname -m)" >&2; exit 1 ;;
esac

# fetch <folder> <repo> <commit>
fetch() {
  [ -e "$1/README.md" ] && return
  echo "==> Downloading $2"
  mkdir -p "$1"
  git -C "$1" init -q
  git -C "$1" fetch -q --depth 1 "https://github.com/$2" "$3"
  GIT_LFS_SKIP_SMUDGE=1 git -C "$1" checkout -q FETCH_HEAD
}

mkdir -p bin

if [ ! -x bin/auto-editor ]; then
  echo "==> Downloading auto-editor $AUTO_EDITOR_VERSION"
  curl -fsSL -o bin/auto-editor.part \
    "https://github.com/WyattBlue/auto-editor/releases/download/$AUTO_EDITOR_VERSION/auto-editor-$platform"
  chmod +x bin/auto-editor.part
  mv bin/auto-editor.part bin/auto-editor
fi

fetch whisper.cpp ggml-org/whisper.cpp "$WHISPER_COMMIT"
if [ ! -x whisper.cpp/build/bin/whisper-cli ]; then
  echo "==> Building whisper.cpp"
  cmake -S whisper.cpp -B whisper.cpp/build -DCMAKE_BUILD_TYPE=Release >/dev/null
  cmake --build whisper.cpp/build -j 4 --config Release >/dev/null
fi
for m in base.en small.en; do
  [ -f "whisper.cpp/models/ggml-$m.bin" ] || (cd whisper.cpp && sh ./models/download-ggml-model.sh "$m")
done

fetch hyperframes heygen-com/hyperframes "$HYPERFRAMES_COMMIT"
if [ ! -f hyperframes/.setup-done ]; then
  echo "==> Building hyperframes (a few minutes)"
  (cd hyperframes && bun install --frozen-lockfile && bun run build) >hyperframes-build.log 2>&1 \
    || { echo "hyperframes build failed; see hyperframes-build.log" >&2; exit 1; }
  touch hyperframes/.setup-done
  rm hyperframes-build.log
fi

[ -e bin/whisper-cli ] || ln -s ../whisper.cpp/build/bin/whisper-cli bin/whisper-cli
[ -e bin/hyperframes ] || ln -s ../hyperframes/packages/cli/dist/cli.js bin/hyperframes

echo "==> Checking"
echo "auto-editor $(./bin/auto-editor --version)"
echo "hyperframes $(./bin/hyperframes --version)"
./bin/whisper-cli -m whisper.cpp/models/ggml-base.en.bin -f whisper.cpp/samples/jfk.wav -np -nt
printf '\n'
echo "Ready. See EDITING.md."
