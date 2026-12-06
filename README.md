<p align="center">
  <img src="assets/screenshots/mochi.png" width="144" alt="MochiTone logo">
</p>

<h1 align="center">MochiTone</h1>

<p align="center">
  A chiptune sound effect and music loop maker.<br>
  Free, open source 8 bit style sound effects based on sfxr.
</p>

<p align="center">
  <a href="https://github.com/WobblStudio/mochitone/releases/latest">Download</a> ·
  <a href="https://wobblstudio.itch.io/mochitone">Play it in the browser</a> ·
  <a href="https://mochitone.wobbl.studio">Website</a>
</p>

<p align="center">
  <img src="assets/screenshots/sounds.png" width="720" alt="Making a coin sound on the SFX screen">
</p>

Made with Godot 4.7 by [WobblStudio](https://wobbl.studio), based on [gdfxr](https://github.com/timothyqiu/gdfxr).
Free and open source, no ads, no accounts, and it works offline.

- Make sound effects: coins, lasers, explosions, jumps and more. Mutate a sound for variations and keep your favourites.
- Change pitch, length and volume, or open Advanced for every sfxr setting.
- Record four bar music loops on piano, bass, synth and drums.
- Export WAV files, and open or save `.sfxr` files.

<p align="center">
  <img src="assets/screenshots/advanced.png" width="48%" alt="The Advanced tab with every sfxr slider">
  <img src="assets/screenshots/music.png" width="48%" alt="Recording a loop on the Music screen">
</p>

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
