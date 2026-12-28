# Exmod for Windows and macOS

This fork of [keijiro/exmod](https://github.com/keijiro/exmod) combines
[Astra](https://github.com/keijiro/exmod/tree/6-3-astra),
[Opus](https://github.com/keijiro/exmod/tree/opus-5-6) and
[Sonnet](https://github.com/keijiro/exmod/tree/sonnet-5-6) with 16 new
prints in Nocturne and Signal. The 174 entries include variations on
the same theme from different editions.

Exmod cuts live camera or MP4 footage into animated, three-color prints.
Open `Assets/Main.unity` in Unity 6000.7 on macOS with Metal and enter
Play Mode. The scene uses [RVM](https://github.com/keijiro/unity-rvm-coreml)
for matting and [MoveNet](https://github.com/keijiro/unity-movenet-coreml)
for single-person framing and wrist tracking.

## Running on Windows

With Python 3.11 installed, run `./Windows/setup.ps1` from PowerShell
before the first playback and after clearing Library. It creates a
project-local virtual environment and downloads
[RVM MobileNetV3](https://github.com/PeterL1n/RobustVideoMatting/releases/tag/v1.0.0)
and [MoveNet Lightning](https://huggingface.co/Xenova/movenet-singlepose-lightning).
Open Assets/Main.unity and enter Play Mode. Both models run locally on
the CPU through ONNX Runtime. Frames travel through stdin and stdout.

Build the Windows player into Builds/Nocturne under the project root.
The executable uses Windows/inference.py and Library/InferenceEnv from
this checkout. For a separate player directory, copy Windows beside
the executable and run its setup script there before launching.

## Playing the set

Click the picture to reveal the controls. Choose All editions to shuffle
all 174 prints, or select Astra (80), Opus (43), Sonnet (35), Codex /
Nocturne (8) or Codex / Signal (8) to limit the deck. The last selector
holds a print or resumes Shuffle. Changing editions starts a new deck.
All five editions share
the camera, RVM, MoveNet and the 120 BPM clock.

- The first selector lists cameras and MP4 files under `Assets/StreamingAssets`.
  Add clips before starting playback. The selected source is remembered.
- In the **Output** object's Inspector, **Offbeat Chance** controls the
  probability of a cut halfway through each beat. Astra's **Palette Chance** controls
  the probability of changing the three inks on a cut.

The silent clock runs at 120 BPM. Every quarter note fires. The default
offbeat and palette probabilities are 35% and 32%. Rapid cuts and high
contrast can produce flashing images.

## Adding a print

Write a fragment function in `Assets/Demo/Prints` and give it a named pass
in `Assets/Demo/Exmod.shader`. The passes populate both the shuffle deck and
the selector. Use the `Contours` pass tag with value `On` for prints that
sample the signed distance field. Shared sampling and shape functions live
in `Prints/Screen.hlsl`. The palette table lives in `BeatSequence.cs`.
