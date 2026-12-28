# Exmod | 190 real-time portrait effects

[日本語](README.md) · **English**

Use a webcam or an MP4 to turn a moving person into an animated print. Hold one effect or shuffle through the collection at 120 BPM. This fork combines three branches of [keijiro/exmod](https://github.com/keijiro/exmod) with local inference on Windows and 32 new effects.

> **Flashing images.** Shuffle can switch rapidly between high-contrast images.

## What the project owner asked for and what changed

The original project compares how different coding agents tackle the same creative brief. This fork began with a request to run those effects together on a Windows PC with a live camera.

1. **Bring the Mac-based Astra edition to Windows.** The original RVM path required Metal. When inference failed, no picture reached `Present()` and the Game view was blank. We isolated input and rendering, then integrated RVM and MoveNet through ONNX Runtime on Windows. The macOS path retains Core ML and Metal.
2. **Render all 80 Astra effects.** An input copy could confirm that frames were arriving but could not prove an effect worked. We checked effects that rely on the foreground matte, signed distance field, frame history and pose. Newsprint uses brightness, Topography follows contours and Afterimage draws on previous frames. The renderer keeps animating between inference results.
3. **Make every edition selectable without switching branches.** We combined Astra's 80 entries, Opus's 43 and Sonnet's 35 into one selector with shared input, inference, timing and shuffle controls.
4. **Keep the existing order and add original effects in sets of eight.** Nocturne brought the total from 158 to 166, Signal to 174, Atelier to 182 and Matsuri to 190. We tested each new set on a live camera and made contact sheets. Camera captures stay out of the public repository.

## Run on Windows

Use Unity **6000.7.1f1**, Python **3.11** with the `py` launcher, and PowerShell. Initial setup needs internet access to fetch packages and models.

```powershell
git clone -b windows-astra https://github.com/kumi0708/exmod.git
cd exmod
./Windows/setup.ps1
```

1. Open the project in Unity Hub and let Unity resolve the packages.
2. Open `Assets/Main.unity`, enter Play Mode and allow camera access. To use a clip, place an MP4 under `Assets/StreamingAssets/` before playback.
3. Click the picture to show the controls. Choose an input, an edition and an effect. Select **Codex / Matsuri** to try the latest eight.

[Setup](Windows/setup.ps1) creates a virtual environment in `Library/InferenceEnv` and downloads [RVM MobileNetV3](https://github.com/PeterL1n/RobustVideoMatting/releases/tag/v1.0.0) and [MoveNet Lightning](https://huggingface.co/Xenova/movenet-singlepose-lightning). Run it again after clearing `Library`.

**Windows Player.** Build two directories below the project root, for example into `Builds/Nocturne/`, to use the inference environment in this checkout. For a separate installation, copy the `Windows/` folder next to the executable and run its setup script there. The executable alone does not include the inference environment.

**macOS.** Open the same scene with Metal. The Core ML versions of [RVM](https://github.com/keijiro/unity-rvm-coreml) and [MoveNet](https://github.com/keijiro/unity-movenet-coreml) run without the Windows setup script.

## Choose an effect

Select **All editions** to access all 190 entries, or choose a single edition. The last menu holds one print or resumes **Shuffle**. The app remembers the input. Changing editions starts a new deck.

| Range | Edition | Count | Examples |
|---|---|---:|---|
| 1–80 | [GPT-6.3 Astra](https://github.com/keijiro/exmod/tree/6-3-astra) | 80 | Newsprint, Topography, Afterimage |
| 81–123 | [Claude Opus 5.6](https://github.com/keijiro/exmod/tree/opus-5-6) | 43 | LatticeSphere, HexFlip, CandyKnot |
| 124–158 | [Claude Sonnet 5.6](https://github.com/keijiro/exmod/tree/sonnet-5-6) | 35 | Melt, Sticker, Badge |
| 159–166 | [Codex / Nocturne](Assets/Demo/Prints/Nocturne.hlsl) | 8 | Aurora, stained glass, wrist lightning |
| 167–174 | [Codex / Signal](Assets/Demo/Prints/Signal.hlsl) | 8 | Terminal glyphs, city double exposure, constellations |
| 175–182 | [Codex / Atelier](Assets/Demo/Prints/Atelier.hlsl) | 8 | Stage curtains, spacesuit, windblown sand, lucky cat |
| 183–190 | [Codex / Matsuri](Assets/Demo/Prints/Matsuri.hlsl) | 8 | Fireworks, carp streamers, paper cranes, floating blossoms |

Different implementations of a shared name or theme from the original branches count separately. The silent 120 BPM clock triggers on every quarter note. In the **Output** Inspector, adjust **Offbeat Chance** for extra cuts halfway through a beat (35% by default) and **Palette Chance** for Astra ink changes (32%).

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

## Rendering and verification

[WindowsInference.cs](Assets/Demo/WindowsInference.cs) exchanges 640×360 frames with a [local Python process](Windows/inference.py) through standard input and output. The CPU estimates a foreground matte and 17 body landmarks. [PresentationPipeline](Assets/Demo/PresentationPipeline.cs) and [OutputDisplay](Assets/Demo/OutputDisplay.cs) drive rendering. Camera frames stay local during inference.

The original integration check covered selection and output for 158 Astra, Opus and Sonnet entries. Nocturne, Signal and Atelier each had a separate live camera test when added.

We used Unity CLI to select each Matsuri effect in the Windows Unity Editor on Direct3D 12. All eight passed checks for live person detection, differences from the input, changes over time, agreement between the selected shader pass and the display texture, and valid floating-point output. We also observed automatic cuts in Shuffle. This run did not retest all 190 entries, a new standalone build or macOS.

## Add a print

For Astra, write a fragment function in `Assets/Demo/Prints` and add a named pass to [Exmod.shader](Assets/Demo/Exmod.shader). Set the `Contours` pass tag to `On` for signed distance sampling. [Screen.hlsl](Assets/Demo/Prints/Screen.hlsl) contains shared coordinate transforms and [BeatSequence.cs](Assets/Demo/BeatSequence.cs) controls timing and palettes. To keep every existing number stable, append a pass to the last edition, [Matsuri.shader](Assets/Demo/Resources/Matsuri.shader).
