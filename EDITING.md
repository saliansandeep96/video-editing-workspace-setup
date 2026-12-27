# Editing workspace

Run every command from this folder. Replace `input.mp4` with your clip.

| Tool | What it's for |
| --- | --- |
| FFmpeg | Trim, convert, resize, extract audio, burn in captions, final export |
| auto-editor | Cut silences and dead space automatically |
| whisper.cpp | Turn speech into text and caption files, offline |
| hyperframes | Titles, motion graphics and overlays, written in HTML and rendered to MP4 |

## Usual order

1. **Trim** (FFmpeg): keep 20 seconds, starting at 0:05

   ```bash
   ffmpeg -ss 5 -t 20 -i input.mp4 -c:v libx264 -crf 20 -c:a aac trimmed.mp4
   ```

2. **Cut silences** (auto-editor): a larger margin leaves more breathing room

   ```bash
   ./bin/auto-editor trimmed.mp4 --margin 0.2s -o cut.mp4
   ```

3. **Transcribe** (whisper.cpp): it needs 16 kHz mono WAV, so convert first. This writes `cut.srt`.

   ```bash
   ffmpeg -i cut.mp4 -ar 16000 -ac 1 -c:a pcm_s16le cut.wav
   ```

   ```bash
   ./bin/whisper-cli -m whisper.cpp/models/ggml-small.en.bin -f cut.wav -osrt -of cut
   ```

   Read the `.srt` before using it. Removing pauses can make Whisper put sentence breaks in the wrong place.
   `ggml-base.en.bin` is also installed; it is faster but less accurate.

4. **Add titles and graphics** (hyperframes): edit `my-video/index.html` between the first and second commands

   ```bash
   ./bin/hyperframes init my-video --video cut.mp4 --skip-transcribe --skip-skills --non-interactive
   ```

   ```bash
   (cd my-video && ../bin/hyperframes check && ../bin/hyperframes render -o ../titled.mp4)
   ```

5. **Burn in captions and export** (FFmpeg)

   ```bash
   ffmpeg -i titled.mp4 -vf "subtitles=cut.srt" -c:v libx264 -crf 20 -c:a copy final.mp4
   ```

## Brand

There is no `DESIGN.md` in this folder yet. Once there is one, read it before every edit and use its colors,
fonts and caption style. `hyperframes/DESIGN.md` is that project's own brand file, not ours.

## Tools are not in this repository

A fresh clone has only this guide and the samples. The commands above expect these in this folder:

- `whisper.cpp/`: [ggml-org/whisper.cpp](https://github.com/ggml-org/whisper.cpp), built, with the `small.en` model downloaded
- `hyperframes/`: [heygen-com/hyperframes](https://github.com/heygen-com/hyperframes), after `bun install` and `bun run build`
- `bin/auto-editor`: the binary from [auto-editor's releases](https://github.com/WyattBlue/auto-editor/releases)
- `bin/whisper-cli`: a link to `whisper.cpp/build/bin/whisper-cli`
- `bin/hyperframes`: a link to `hyperframes/packages/cli/dist/cli.js`

FFmpeg must be installed on the system.

## Not installed

Remotion. Its license is free for individuals and companies of 3 or fewer people, so confirm that applies first.
