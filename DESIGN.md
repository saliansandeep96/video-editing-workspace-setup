# Video style

Use this for every edit. Working example: `samples/vertical-demo/index.html`.

## Format

- Vertical, 1080 × 1920, 30 fps
- Loudness: -14 LUFS, peaks no higher than -1.5 dBTP
- Silences cut with a 0.2 s margin

## Font and colors

- Font: Inter, weight 800
- Text: white `#FFFFFF`
- Caption outline: `#111111`

There are no brand colors yet. Add them here when they are chosen.

## Captions

- 72 px, line height 1.15, left-aligned, 12 px outline drawn behind the letters
- A few words at a time, two lines at most, timed to the voice
- Each one fades in and rises 18 px over 0.12 s
- Correct the wording and sentence breaks before rendering

## Title

- 104 px, line height 1.08, two short lines, left-aligned with the captions, no outline
- On screen for about the first 4.5 s; lines rise in one after the other, then fade out

## Placement

- Left edge of all text: 128 px
- Title starts 300 px from the top
- Captions start 860 px from the top, in a box 640 px wide
- `hyperframes check` must show no safe-area warnings for TikTok, Reels or Shorts

## Framing

- Person talking: crop to fill the screen and keep them in frame
- Something at the sides must stay visible: fit the whole picture over a darkened, blurred copy of itself
