# MochiTone

A chiptune sound effect and music loop maker, made with Godot 4.7 by [WobblStudio](https://wobbl.studio).
Try it in the browser at [mochitone.wobbl.studio](https://mochitone.wobbl.studio).

Pixels are enlarged by whole numbers and the layout fills the window: landscape screens put the
buttons down the side, square and tall ones stack them. `F11` toggles fullscreen.

## Music

Four tracks (Piano, Bass, Synth, Drums) looping over four bars.

- Click a track to play it. The keys below turn into drum pads for Drums.
- Press **Rec** (or `R`): the loop plays, and what you play over it snaps to the beat.
- `A` to `;` and `W E T Y U O P` play notes. On Drums, `A` to `H` are the pads.
- Right-click a note to erase it. **Undo** (`Ctrl+Z`) removes the last recording.
- The arrow beside a track changes its sound, including to sounds you kept in SFX.
- **Export WAV** (`Ctrl+E`) saves the loop.

Kept sounds and the song are saved automatically.

## SFX

- **Simple:** pick a pad, then adjust pitch, length and volume.
- **Advanced:** every sfxr setting as sliders, split into Shape, Pitch, Tone and Filters tabs.

Switching modes keeps the current sound and its undo history. Hover a slider to see what it does,
and double-click it to reset. The File menu opens and saves `.sfxr` files. WAV files are 16 bit, 44.1 kHz.

## SFX keys

- `1`-`8`: new sound (8 is random)
- `Space`: play
- `Ctrl+Z` / `Ctrl+Y`: undo / redo
- `Ctrl+O` / `Ctrl+S` / `Ctrl+E`: open `.sfxr` / save `.sfxr` / export WAV

Press Keep to save a sound. Right-click a kept sound to remove it.

## Platforms

Windows, macOS, Linux (including ARM), Android and the web.

- On Android a long press does what a right-click does, and the app stays in landscape.
- In the browser, export and save download the file, and Open uses the browser's file picker.

## Credits

- Based on [gdfxr](https://github.com/timothyqiu/gdfxr) by Haoyu Qiu
- Original [sfxr](https://www.drpetter.se/project_sfxr.html) by DrPetter
- [Silkscreen](https://github.com/googlefonts/silkscreen) font ([OFL](assets/fonts/OFL.txt))

## Building

Export presets are included. In Godot, install the export templates, then use **Project > Export**.
Builds go to `build/`. Android also needs the Android SDK set up in the editor settings.

## License

- Code, scenes and theme: MIT, see [LICENSE](LICENSE).
- Art (`assets/art`): [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/),
  by [WobblStudio](https://wobbl.studio), see [assets/LICENSE-ART.txt](assets/LICENSE-ART.txt).
- Font (`assets/fonts`): [OFL](assets/fonts/OFL.txt).
- Software MochiTone is built with: [THIRD_PARTY_NOTICES.txt](THIRD_PARTY_NOTICES.txt). Ship this file with builds.

Sounds and loops you make with MochiTone are yours to use however you like, in free or commercial
projects, with no credit needed.
