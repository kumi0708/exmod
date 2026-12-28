#if UNITY_EDITOR_WIN || (UNITY_STANDALONE_WIN && !UNITY_EDITOR)
using System;
using System.IO;
using System.Threading.Tasks;
using UnityEngine;
using UnityEngine.Rendering;
using Process = System.Diagnostics.Process;

namespace Rvm.Demo {

sealed class WindowsInference : IDisposable
{
    const int Width = 640, Height = 360;
    readonly RenderTexture _input = new(Width, Height, 0, RenderTextureFormat.ARGB32, RenderTextureReadWrite.sRGB);
    readonly RenderTexture _output = new(Width, Height, 0, RenderTextureFormat.ARGB32, RenderTextureReadWrite.Linear)
        { wrapMode = TextureWrapMode.Clamp };
    readonly Texture2D _rgba = new(Width, Height, TextureFormat.RGBA32, false, false);
    readonly byte[] _result = new byte[Width * Height * 4];
    readonly byte[] _joints = new byte[17 * 12];
    readonly Process _worker;
    Task _pending;
    bool _reset = true, _failed;

    public WindowsInference()
    {
        var root = Path.GetFullPath(Path.Combine(Application.dataPath, ".."));
        if (!Application.isEditor && !File.Exists(Path.Combine(root, "Windows/inference.py")))
            root = Path.GetFullPath(Path.Combine(root, "../.."));
        var python = Path.Combine(root, "Library/InferenceEnv/Scripts/python.exe");
        if (!File.Exists(python))
            throw new FileNotFoundException("Run Windows/setup.ps1 to prepare local inference.", python);
        _worker = Process.Start(new System.Diagnostics.ProcessStartInfo(python, "-I Windows/inference.py")
        {
            WorkingDirectory = root, UseShellExecute = false, CreateNoWindow = true,
            RedirectStandardInput = true, RedirectStandardOutput = true, RedirectStandardError = true
        });
        _worker.ErrorDataReceived += (_, e) => { if (e.Data != null) Debug.LogWarning(e.Data); };
        _worker.BeginErrorReadLine();
    }

    public void Reset() => _reset = true;

    static void Read(Stream stream, byte[] buffer)
    {
        for (int offset = 0; offset < buffer.Length;)
        {
            var count = stream.Read(buffer, offset, buffer.Length - offset);
            if (count == 0) throw new EndOfStreamException("Windows inference stopped");
            offset += count;
        }
    }

    void Predict(byte[] pixels, bool reset)
    {
        var input = _worker.StandardInput.BaseStream;
        input.WriteByte(reset ? (byte)1 : (byte)0);
        input.Write(pixels, 0, pixels.Length);
        input.Flush();
        Read(_worker.StandardOutput.BaseStream, _result);
        Read(_worker.StandardOutput.BaseStream, _joints);
    }

    // Only one frame owns the pipe. Keep rendering the last matched pair
    // during inference and discard a stale reply after a seek or switch.
    public void Tick(ref Texture frame, OutputDisplay display)
    {
        if (_failed || _reading) return;
        if (_pending != null)
        {
            if (!_pending.IsCompleted) return;
            if (_pending.IsFaulted)
            {
                _failed = true;
                Debug.LogException(_pending.Exception);
                return;
            }
            _pending = null;
            if (!_reset)
            {
                _rgba.LoadRawTextureData(_result);
                _rgba.Apply(false);
                Graphics.Blit(_rgba, _output);
                display.Present(_output);
                display.ObserveWindows(_joints);
            }
        }
        if (frame == null) return;
        var ratio = (float)frame.width / frame.height * 9 / 16;
        var scale = new Vector2(Mathf.Min(1, 1 / ratio), Mathf.Min(1, ratio));
        Graphics.Blit(frame, _input, scale, (Vector2.one - scale) / 2);
        frame = null;
        var reset = _reset;
        _reset = false;
        _reading = true;
        AsyncGPUReadback.Request(_input, 0, TextureFormat.RGBA32, request =>
        {
            _reading = false;
            if (_disposed) return;
            if (request.hasError)
            {
                _reset = true;
                Debug.LogError("Frame readback failed");
                return;
            }
            var pixels = request.GetData<byte>().ToArray();
            _pending = Task.Run(() => Predict(pixels, reset));
        });
    }

    bool _reading, _disposed;
    public void Dispose()
    {
        _disposed = true;
        if (!_worker.HasExited) _worker.Kill();
        _worker.Dispose();
        UnityEngine.Object.Destroy(_input);
        UnityEngine.Object.Destroy(_output);
        UnityEngine.Object.Destroy(_rgba);
    }
}

} // namespace Rvm.Demo
#endif
