# Art

- `aseprite/`: the source files. Paint here.
- `export/`: what the game loads, laid out the same way.

## Exporting

Every file except the two logos is a single layer, exported as it is. After painting, export the
PNG over the one with the same name:

    aseprite -b aseprite/buttons/normal.aseprite --save-as export/buttons/normal.png

The logos are drawn at 42x42, scaled up 10x and centred on a 432x432 canvas, which is the size
Android's adaptive icons ask for. This needs ImageMagick as well. `icon` is padded with its
background colour (`#6fb7d9`) and `icon_mono` with transparency:

    aseprite -b aseprite/icon.aseprite --scale 10 --save-as /tmp/icon.png
    magick /tmp/icon.png -background "#6fb7d9" -gravity center -extent 432x432 export/icon.png

    aseprite -b aseprite/icon_mono.aseprite --scale 10 --save-as /tmp/icon_mono.png
    magick /tmp/icon_mono.png -background none -gravity center -extent 432x432 export/icon_mono.png

`aseprite -b` saves all layers of `icon` flattened, which is what is wanted.

| Folder or file | What it is |
| --- | --- |
| `buttons/` | the button in each state, and the selected one |
| `keys/` | piano keys, up and down |
| `frames/` | panel, waveform display, pop-up menu, timeline lanes |
| `slider/` | knob, track and fill |
| `playback/` | timeline notes, playhead line and arrow, waveform bar |
| `icons/` | wave shapes and the track menu arrow |
| `mochi` | the face in the top bar, the empty waveform screen and the credits |
| `icon` | the logo, in `background` and `mochi` layers |
| `icon_mono` | the logo's white shape, for Android's themed icons |

Buttons, keys, frames, the slider track and the wave bar are nine-sliced in
`assets/theme/theme.tres`: corners stay as drawn and the rest stretches. Change the margins there
if a corner grows.

Android trims the edges of the logo, so keep the mochi inside the middle 22x22.
