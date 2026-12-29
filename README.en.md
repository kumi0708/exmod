# Exmod | 222 real-time portrait effects

[日本語](README.md) · **English**

Use a webcam or an MP4 to turn a moving person into an animated print. Hold one effect or shuffle through the collection at 120 BPM. This fork combines three branches of [keijiro/exmod](https://github.com/keijiro/exmod) with local inference on Windows and 64 new effects.

> **Flashing images.** Shuffle can switch rapidly between high-contrast images.

## How rendering works

**GPU shaders draw the effect.** [OutputDisplay.Render()](Assets/Demo/OutputDisplay.cs) selects the renderer. [DemoView.SetImage()](Assets/Demo/DemoView.cs) hands its finished texture to Unity UI Toolkit for display.

```text
Camera / MP4 → DemoInput.TryGetFrame → DemoController.Update
  → PresentationPipeline.Tick → RVM matte + MoveNet landmarks
  → OutputDisplay.Present (retain the latest portrait)
  → OutputDisplay.Render (manual selection or BeatSequence)
  → GPU → CompositeTexture → DemoController → DemoView.SetImage
  → UI Toolkit Image → Game view
```

### Two update rates

- **When a portrait arrives**, [WindowsInference.Tick()](Assets/Demo/WindowsInference.cs) passes camera colour (RGB) and RVM coverage (A) to `Present()`. Alpha approaches zero in the background and one on the subject. MoveNet landmarks go separately to `ObserveWindows()`. [PortraitFraming](Assets/Demo/PortraitFraming.cs) smooths head and wrist motion.
- **Every display frame**, [PresentationPipeline.Tick()](Assets/Demo/PresentationPipeline.cs) calls `Render()`. Drawing waits for the first portrait. After that, the last portrait stays available while inference runs, and `_Clock` advances the animation. [BeatSequence](Assets/Demo/BeatSequence.cs) controls shuffle timing.

### Find the renderer for an effect

| Range | Draw call | Artwork |
|---|---|---|
| 1–80 | [OutputDisplay.Render](Assets/Demo/OutputDisplay.cs) | [Exmod.shader](Assets/Demo/Exmod.shader) passes and [Prints](Assets/Demo/Prints) functions |
| 81–123 | [Opus EffectDirector.Tick](Assets/Opus/EffectDirector.cs) | [Opus shaders](Assets/Opus/Resources/Opus/Shaders) draw to a canvas before copying to the output |
| 124–158 | [Sonnet EffectDirector.Render](Assets/Demo/Sonnet/EffectDirector.cs) | [Sonnet shaders](Assets/Demo/Sonnet/Resources/Sonnet) draw into the output |
| 159–222 | [OutputDisplay.Render](Assets/Demo/OutputDisplay.cs) | Each edition's `.shader` in [Resources](Assets/Demo/Resources) calls the matching `.hlsl` in [Prints](Assets/Demo/Prints) |

### Follow effect 200, LatteArt

1. Diner starts at 199, so 200 selects zero-based pass 1.
2. The LatteArt pass in [Diner.shader](Assets/Demo/Resources/Diner.shader) pairs [VertPrint](Assets/Demo/Prints/Screen.hlsl) with [FragLatteArt](Assets/Demo/Prints/Diner.hlsl). Edit the latter to change the artwork.
3. `Graphics.Blit` supplies the portrait as `_MainTex`. The GPU shades each pixel using brightness and alpha for foam and time for moving leaves, writing to `_compositeTexture`.
4. [DemoController.Update()](Assets/Demo/DemoController.cs) passes the finished `CompositeTexture` to `DemoView.SetImage()`, which assigns `_compositeImage.image`. UI Toolkit displays it in the Game view.

## What the project owner asked for and what changed

The original project compares how different coding agents tackle the same creative brief. This fork began with a request to run those effects together on a Windows PC with a live camera.

1. **Bring the Mac-based Astra edition to Windows.** The original RVM path required Metal. When inference failed, no picture reached `Present()` and the Game view was blank. We isolated input and rendering, then integrated RVM and MoveNet through ONNX Runtime on Windows. The macOS path retains Core ML and Metal.
2. **Render all 80 Astra effects.** An input copy could confirm that frames were arriving but could not prove an effect worked. We checked effects that rely on the foreground matte, signed distance field, frame history and pose. Newsprint uses brightness, Topography follows contours and Afterimage draws on previous frames. The renderer keeps animating between inference results.
3. **Make every edition selectable without switching branches.** We combined Astra's 80 entries, Opus's 43 and Sonnet's 35 into one selector with shared input, inference, timing and shuffle controls.
4. **Keep the existing order and add original effects in sets of eight.** Nocturne brought the total from 158 to 166, Signal to 174, Atelier to 182, Matsuri to 190, Workshop to 198, Diner to 206, Arena to 214 and Voyage to 222. We tested each new set on a live camera and made contact sheets. Camera captures stay out of the public repository.

## Run on Windows

Use Unity **6000.7.1f1**, Python **3.11** with the `py` launcher, and PowerShell. Initial setup needs internet access to fetch packages and models.

```powershell
git clone -b windows-astra https://github.com/kumi0708/exmod.git
cd exmod
./Windows/setup.ps1
```

1. Open the project in Unity Hub and let Unity resolve the packages.
2. Open `Assets/Main.unity`, enter Play Mode and allow camera access. To use a clip, place an MP4 under `Assets/StreamingAssets/` before playback.
3. Click the picture to show the controls. Choose an input, an edition and an effect. Select **Codex / Voyage** to try the latest eight.

[Setup](Windows/setup.ps1) creates a virtual environment in `Library/InferenceEnv` and downloads [RVM MobileNetV3](https://github.com/PeterL1n/RobustVideoMatting/releases/tag/v1.0.0) and [MoveNet Lightning](https://huggingface.co/Xenova/movenet-singlepose-lightning). Run it again after clearing `Library`.

**Windows Player.** Build two directories below the project root, for example into `Builds/Nocturne/`, to use the inference environment in this checkout. For a separate installation, copy the `Windows/` folder next to the executable and run its setup script there. The executable alone does not include the inference environment.

**macOS.** Open the same scene with Metal. The Core ML versions of [RVM](https://github.com/keijiro/unity-rvm-coreml) and [MoveNet](https://github.com/keijiro/unity-movenet-coreml) run without the Windows setup script.

## Choose an effect

Select **All editions** to access all 222 entries, or choose a single edition. The last menu holds one print or resumes **Shuffle**. The app remembers the input. Changing editions starts a new deck.

| Range | Edition | Count | Examples |
|---|---|---:|---|
| 1–80 | [GPT-6.3 Astra](https://github.com/keijiro/exmod/tree/6-3-astra) | 80 | Newsprint, Topography, Afterimage |
| 81–123 | [Claude Opus 5.6](https://github.com/keijiro/exmod/tree/opus-5-6) | 43 | LatticeSphere, HexFlip, CandyKnot |
| 124–158 | [Claude Sonnet 5.6](https://github.com/keijiro/exmod/tree/sonnet-5-6) | 35 | Melt, Sticker, Badge |
| 159–166 | [Codex / Nocturne](Assets/Demo/Prints/Nocturne.hlsl) | 8 | Aurora, stained glass, wrist lightning |
| 167–174 | [Codex / Signal](Assets/Demo/Prints/Signal.hlsl) | 8 | Terminal glyphs, city double exposure, constellations |
| 175–182 | [Codex / Atelier](Assets/Demo/Prints/Atelier.hlsl) | 8 | Stage curtains, spacesuit, windblown sand, lucky cat |
| 183–190 | [Codex / Matsuri](Assets/Demo/Prints/Matsuri.hlsl) | 8 | Fireworks, carp streamers, paper cranes, floating blossoms |
| 191–198 | [Codex / Workshop](Assets/Demo/Prints/Workshop.hlsl) | 8 | Gears, circuit boards, iron filings, wind tunnel |
| 199–206 | [Codex / Diner](Assets/Demo/Prints/Diner.hlsl) | 8 | Fried egg, latte art, sushi bar, gelato |
| 207–214 | [Codex / Arena](Assets/Demo/Prints/Arena.hlsl) | 8 | Tennis, bowling, basketball, swimming |
| 215–222 | [Codex / Voyage](Assets/Demo/Prints/Voyage.hlsl) | 8 | Balloons, pyramids, lighthouse, steam train |

Different implementations of a shared name or theme from the original branches count separately. The silent 120 BPM clock triggers on every quarter note. In the **Output** Inspector, adjust **Offbeat Chance** for extra cuts halfway through a beat (35% by default) and **Palette Chance** for Astra ink changes (32%).

## Voyage

| No. | Effect | Motion | Function |
|---|---|---|---|
| 215 | BalloonFest | Colourful balloons drift in front of and behind the subject at sunrise. | [`FragBalloonFest`](Assets/Demo/Prints/Voyage.hlsl#L35) |
| 216 | Giza | Heat haze ripples across pyramids behind the subject and dunes roll in front. | [`FragGiza`](Assets/Demo/Prints/Voyage.hlsl#L50) |
| 217 | Cableway | Red and yellow gondolas pass each other over snowy peaks. | [`FragCableway`](Assets/Demo/Prints/Voyage.hlsl#L71) |
| 218 | Beacon | A lighthouse beam sweeps across the sea and the portrait. | [`FragBeacon`](Assets/Demo/Prints/Voyage.hlsl#L96) |
| 219 | Airliner | Cabin windows frame the portrait as clouds pass beyond the wing. | [`FragAirliner`](Assets/Demo/Prints/Voyage.hlsl#L113) |
| 220 | IceShelf | A row of penguins waddles on the ice. | [`FragIceShelf`](Assets/Demo/Prints/Voyage.hlsl#L133) |
| 221 | SteamRail | A steam train crosses the portrait at dusk, trailing smoke. | [`FragSteamRail`](Assets/Demo/Prints/Voyage.hlsl#L153) |
| 222 | PalmBeach | Palm fronds sway as sunset shimmers on the water. | [`FragPalmBeach`](Assets/Demo/Prints/Voyage.hlsl#L182) |

## Arena

| No. | Effect | Motion | Function |
|---|---|---|---|
| 207 | Rally | A spinning tennis ball arcs back and forth over the net. | [`FragRally`](Assets/Demo/Prints/Arena.hlsl#L22) |
| 208 | Tenpin | A rolling ball sends bowling pins tumbling. | [`FragTenpin`](Assets/Demo/Prints/Arena.hlsl#L39) |
| 209 | Fastball | A stitched baseball rocks with a portrait printed on its surface. | [`FragFastball`](Assets/Demo/Prints/Arena.hlsl#L63) |
| 210 | CueTable | A cue strikes the white ball and breaks the rack. | [`FragCueTable`](Assets/Demo/Prints/Arena.hlsl#L78) |
| 211 | Ringside | Red and blue boxing gloves trade punches under the lights. | [`FragRingside`](Assets/Demo/Prints/Arena.hlsl#L103) |
| 212 | Swish | A spinning basketball drops through a flexing net. | [`FragSwish`](Assets/Demo/Prints/Arena.hlsl#L128) |
| 213 | LapPool | Refracted light moves across the portrait between lane ropes. | [`FragLapPool`](Assets/Demo/Prints/Arena.hlsl#L146) |
| 214 | Podium | Highlights sweep across gold, silver and bronze portrait medals. | [`FragPodium`](Assets/Demo/Prints/Arena.hlsl#L161) |

## Diner

Edit the linked function in [Diner.hlsl](Assets/Demo/Prints/Diner.hlsl) to change the artwork. To add an effect, also append a named `Pass` in [Diner.shader](Assets/Demo/Resources/Diner.shader) and select the new function with `#pragma fragment`.

| No. | Effect | Motion | Function |
|---|---|---| --- |
| 199 | SunnySide | A portrait wobbles in the yolk of a fried egg. | [`FragSunnySide`](Assets/Demo/Prints/Diner.hlsl#L30) |
| 200 | LatteArt | Milk foam draws the portrait inside a moving ring of leaves. | [`FragLatteArt`](Assets/Demo/Prints/Diner.hlsl#L49) |
| 201 | Popcorn | Kernels leap in arcs from a red and white carton. | [`FragPopcorn`](Assets/Demo/Prints/Diner.hlsl#L71) |
| 202 | Honeycomb | Bees dart across the subject against an amber honeycomb. | [`FragHoneycomb`](Assets/Demo/Prints/Diner.hlsl#L95) |
| 203 | SodaPop | Bubbles rise past a rippling portrait and a striped straw. | [`FragSodaPop`](Assets/Demo/Prints/Diner.hlsl#L121) |
| 204 | SushiBar | Salmon and egg nigiri travel in opposite directions on two conveyor belts. | [`FragSushiBar`](Assets/Demo/Prints/Diner.hlsl#L146) |
| 205 | Gelato | The top scoop of a triple cone frames the face beneath a cherry. | [`FragGelato`](Assets/Demo/Prints/Diner.hlsl#L170) |
| 206 | PizzaSpin | Spinning pizza slices reveal sections of the portrait as they pull apart. | [`FragPizzaSpin`](Assets/Demo/Prints/Diner.hlsl#L193) |

## Workshop

| No. | Effect | Motion |
|---|---|---|
| 191 | Clockwork | Brass and steel gears turn in opposite directions beside the portrait. |
| 192 | Circuitry | Pulses travel along circuit board traces around a gold-edged portrait. |
| 193 | PinScreen | Local brightness controls the height of metal pins that form a portrait in relief. |
| 194 | IronDust | Iron filings turn with a rotating pair of red and blue poles. |
| 195 | Cradle | The subject appears in the polished spheres of a Newton's cradle. |
| 196 | Foundry | Sparks rise as a pool of molten metal ebbs and flows. |
| 197 | ChainDrive | Moving chains cross in front of and behind the subject against hazard stripes. |
| 198 | WindTunnel | Streamlines bend and change colour near the silhouette. |

## Matsuri

| No. | Effect | Motion |
|---|---|---|
| 183 | Hanabi | Fireworks burst behind a portrait edged in gold. |
| 184 | Koinobori | Four carp streamers flutter on either side of the subject. |
| 185 | Daruma | A rocking red daruma doll frames the live portrait. |
| 186 | Seigaiha | Overlapping indigo waves roll behind a vermilion and ink portrait. |
| 187 | Chochin | Rows of swaying paper lanterns cast a warm glow around the silhouette. |
| 188 | Orizuru | Red and ivory paper cranes flap their folded wings across the frame. |
| 189 | Shoji | A moving light reveals the subject's shadow through a paper screen. |
| 190 | Hanaikada | Cherry blossoms drift across a rippling reflection of the subject. |

## Atelier

| No. | Effect | Motion |
|---|---|---|
| 175 | GrandDrape | Red velvet curtains draw back as a spotlight sweeps across the subject. |
| 176 | Moonwalk | A gold visor follows the face above a view of Earth. |
| 177 | Sirocco | The wind carries part of the silhouette away as grains of sand. |
| 178 | Medusa | Glowing jellyfish drift in front of an underwater portrait. |
| 179 | Citrus | Slices of citrus rotate behind a cream-edged figure. |
| 180 | Blueprint | A scanning beam reveals the figure against drafting scales. |
| 181 | Marbling | Bands of pigment flow through the light and shade of the face. |
| 182 | Maneki | Animated ears, whiskers and a gold bell turn the subject into a lucky cat. |

## Runtime and verification

[WindowsInference.cs](Assets/Demo/WindowsInference.cs) exchanges 640×360 frames with a [local Python process](Windows/inference.py) through standard input and output. The CPU estimates a foreground matte and 17 body landmarks. [PresentationPipeline](Assets/Demo/PresentationPipeline.cs) and [OutputDisplay](Assets/Demo/OutputDisplay.cs) drive rendering. Camera frames stay local during inference.

The original integration check covered selection and output for 158 Astra, Opus and Sonnet entries. Nocturne, Signal, Atelier, Matsuri, Workshop, Diner and Arena each had a separate live camera test when added.

We used Unity CLI to select each Voyage effect in the Windows Unity Editor on Direct3D 12. All eight passed checks for live person detection, differences from the input, changes over time, agreement between the selected shader pass and the display texture, and valid floating-point output. We also observed automatic cuts in Shuffle. This run did not retest all 222 entries, a new standalone build or macOS.

## Add a print

For Astra, write a fragment function in `Assets/Demo/Prints` and add a named pass to [Exmod.shader](Assets/Demo/Exmod.shader). Set the `Contours` pass tag to `On` for signed distance sampling. [Screen.hlsl](Assets/Demo/Prints/Screen.hlsl) contains shared coordinate transforms and [BeatSequence.cs](Assets/Demo/BeatSequence.cs) controls timing and palettes. To keep every existing number stable, append a pass to the last edition, [Voyage.shader](Assets/Demo/Resources/Voyage.shader).
