using System;
using MoveNet.CoreML;
using UnityEngine;
using UnityEngine.Rendering;

namespace Rvm.Demo {

public sealed class OutputDisplay : MonoBehaviour
{
    [field:SerializeField, Range(0, 1)]
    public float OffbeatChance { get; set; } = 0.35f;

    [field:SerializeField, Range(0, 1)]
    public float PaletteChance { get; set; } = 0.32f;

    [SerializeField, HideInInspector] Shader _compositeShader = null;
    [SerializeField, HideInInspector] Shader _contourShader = null;

    Material _material, _nocturne, _signal, _atelier, _matsuri, _workshop, _diner, _arena, _voyage;
    ContourField _contours;
    bool[] _needsContours;
    readonly PictureHistory _history = new();
    RenderTexture _picture;
    RenderTexture _compositeTexture;
    PortraitFraming _framing;
    BeatSequence _sequence;
    double _epoch;

    GameObject _directors;
    Exmod.EffectDirector _opus;
    Exmod.SubjectTracker _tracker;
    EffectDirector _sonnet;
    PoseTracker _pose;
    FrameProcessor _frame;
    int _lastPass = -1;
    double _lastBeat = -1;
    Texture _visible;

    internal int Bank { get; private set; }
    internal int First(int bank) => bank switch
    {
        0 or 1 => 0,
        2 => _material.passCount,
        3 => _material.passCount + _opus.EffectCount,
        4 => First(3) + _sonnet.EffectCount,
        5 => First(4) + _nocturne.passCount,
        6 => First(5) + _signal.passCount,
        7 => First(6) + _atelier.passCount,
        8 => First(7) + _matsuri.passCount,
        9 => First(8) + _workshop.passCount,
        10 => First(9) + _diner.passCount,
        _ => First(10) + _arena.passCount
    };
    internal int Count(int bank) => bank switch
    {
        1 => _material.passCount,
        2 => _opus.EffectCount,
        3 => _sonnet.EffectCount,
        4 => _nocturne.passCount,
        5 => _signal.passCount,
        6 => _atelier.passCount,
        7 => _matsuri.passCount,
        8 => _workshop.passCount,
        9 => _diner.passCount,
        10 => _arena.passCount,
        11 => _voyage.passCount,
        _ => First(11) + _voyage.passCount
    };

    internal void SelectBank(int bank)
    {
        Bank = bank;
        SelectedEffect = -1;
        _sequence = new BeatSequence(Count(bank));
        _lastPass = -1;
    }

    internal int SelectedEffect { get; set; } = -1;
    internal string EffectName(int index) =>
        index < First(2) ? "Astra  /  " + _material.GetPassName(index) :
        index < First(3) ? "Opus  /  " + _opus.EffectName(index - First(2)) :
        index < First(4) ? "Sonnet  /  " + _sonnet.EffectName(index - First(3)) :
        index < First(5) ? "Codex  /  " + _nocturne.GetPassName(index - First(4)) :
        index < First(6) ? "Signal  /  " + _signal.GetPassName(index - First(5)) :
        index < First(7) ? "Atelier  /  " + _atelier.GetPassName(index - First(6)) :
        index < First(8) ? "Matsuri  /  " + _matsuri.GetPassName(index - First(7)) :
        index < First(9) ? "Workshop  /  " + _workshop.GetPassName(index - First(8)) :
        index < First(10) ? "Diner  /  " + _diner.GetPassName(index - First(9)) :
        index < First(11) ? "Arena  /  " + _arena.GetPassName(index - First(10)) :
                           "Voyage  /  " + _voyage.GetPassName(index - First(11));

    internal Texture CompositeTexture => _visible;

    internal void Initialize()
    {
        _material = new Material(_compositeShader);
        _nocturne = new Material(Resources.Load<Shader>("Nocturne"));
        _signal = new Material(Resources.Load<Shader>("Signal"));
        _atelier = new Material(Resources.Load<Shader>("Atelier"));
        _matsuri = new Material(Resources.Load<Shader>("Matsuri"));
        _workshop = new Material(Resources.Load<Shader>("Workshop"));
        _diner = new Material(Resources.Load<Shader>("Diner"));
        _arena = new Material(Resources.Load<Shader>("Arena"));
        _voyage = new Material(Resources.Load<Shader>("Voyage"));
        _directors = new GameObject("Print directors");
        _directors.transform.SetParent(transform, false);
        _opus = _directors.AddComponent<Exmod.EffectDirector>();
        _tracker = _directors.GetComponent<Exmod.SubjectTracker>();
        _opus.Initialize();
        _frame = _directors.AddComponent<FrameProcessor>();
        _frame.Initialize();
        _pose = _directors.AddComponent<PoseTracker>();
        _sonnet = _directors.AddComponent<EffectDirector>();
        _sonnet.Initialize(_frame, _pose);
        SelectBank(0);
        _epoch = double.NaN;
        _contours = new ContourField(_contourShader);
        _needsContours = new bool[_material.passCount];
        var tag = new ShaderTagId("Contours");
        for (var i = 0; i < _needsContours.Length; i++)
            _needsContours[i] = _compositeShader.FindPassTagValue(i, tag).name == "On";
    }

    internal void Observe(ReadOnlySpan<Keypoint> pose, Vector2 scale)
    {
        _framing.Observe(pose, scale, Time.unscaledTimeAsDouble);
        SharePose();
    }

    internal void ObserveWindows(byte[] joints)
    {
        _framing.ObserveWindows(joints, Time.unscaledTimeAsDouble);
        SharePose();
    }

    void SharePose()
    {
        _pose.Observe(_framing.Pose);
        _tracker.Observe(_framing.Pose);
    }

    internal void Present(RenderTexture picture)
    {
        _picture = picture;
        // All three banks consume the same upright, cropped RGB + matte.
        // Keep tone and contour histories warm across cuts between banks.
        _opus.Present(picture, picture);
        _frame.Process(picture, picture);
        _contours.Invalidate();
        _history.Record(picture, _material, Time.unscaledTimeAsDouble);
        if (double.IsNaN(_epoch)) _epoch = Time.unscaledTimeAsDouble;
        if (_compositeTexture != null && _compositeTexture.width == picture.width &&
            _compositeTexture.height == picture.height) return;

        ReleaseTexture();
        _compositeTexture = new RenderTexture(
            picture.width, picture.height, 0,
            RenderTextureFormat.ARGB32, RenderTextureReadWrite.sRGB
        )
        {
            name = "Exmod",
            filterMode = FilterMode.Bilinear,
            wrapMode = TextureWrapMode.Clamp
        };
        _compositeTexture.Create();
    }

    // Repaint between inferences so the motion clock runs at display rate.
    internal void Render()
    {
        if (_picture == null) return;
        var now = Time.unscaledTimeAsDouble;
        var time = now - _epoch;
        _sequence.Advance(time, OffbeatChance, PaletteChance);
        var pass = SelectedEffect < 0 ? First(Bank) + _sequence.Pass : SelectedEffect;
        var cut = pass != _lastPass || _sequence.Start != _lastBeat;
        _lastPass = pass;
        _lastBeat = _sequence.Start;
        if (pass >= First(4))
        {
            // Keep the horizon level and leave space for foreground elements
            // instead of cutting to a new close-up on every beat.
            var bank = 11;
            while (pass < First(bank)) bank--;
            var print = bank switch
            {
                11 => _voyage, 10 => _arena, 9 => _diner, 8 => _workshop, 7 => _matsuri,
                6 => _atelier, 5 => _signal, _ => _nocturne
            };
            if (bank == 9)
            {
                var eyes = _framing.Pose;
                var span = Mathf.Min(eyes[1].z, eyes[2].z) > .18f ?
                    Mathf.Abs(eyes[1].x - eyes[2].x) : 0;
                print.SetFloat("_EyeSpan", span);
            }
            print.SetVector("_Crop", _framing.StableCrop(now));
            print.SetVector("_Focus", _framing.Focus(now));
            print.SetVector("_Hands", _framing.Hands(now));
            print.SetFloat("_Clock", (float)time);
            print.SetFloat("_Decay", _sequence.Decay);
            print.SetTexture("_Distance", _contours.Get(_picture));
            Graphics.Blit(_picture, _compositeTexture, print, pass - First(bank));
            _visible = _compositeTexture;
            return;
        }
        if (pass >= First(3))
        {
            if (cut) _sonnet.BeginShot(pass - First(3), time, _sequence.Duration);
            _sonnet.Render(time);
            _visible = _sonnet.Output;
            return;
        }
        if (pass >= First(2))
        {
            _opus.Tick(pass - First(2), cut, time);
            _visible = _opus.Output;
            return;
        }
        _visible = _compositeTexture;
        var (ink, accent, paper) = _sequence.Colors;
        _material.SetColor("_Ink", ink);
        _material.SetColor("_Accent", accent);
        _material.SetColor("_Paper", paper);
        _material.SetVector("_Crop", _framing.Crop(_sequence, now));
        _material.SetVector("_Focus", _framing.Focus(now));
        _material.SetVector("_Hands", _framing.Hands(now));
        _material.SetVector("_Variation", _sequence.Variation);
        _material.SetFloat("_Decay", _sequence.Decay);
        _material.SetFloat("_Clock", (float)time);
        if (_needsContours[pass])
            _material.SetTexture("_Distance", _contours.Get(_picture));
        Graphics.Blit(_picture, _compositeTexture, _material, pass);
    }

    internal void Clear(bool loop)
    {
        // Preserve the last picture across the decoder seek. A black
        // frame at the loop point reads as an extra, off-tempo cut.
        _history.Clear();
        _opus.ResetSubject();
        _frame.ResetHistory();
        _pose.ResetTracking();
        if (loop) return;
        _picture = null;
        _visible = null;
        _framing = new PortraitFraming();
        if (_compositeTexture == null) return;
        var previous = RenderTexture.active;
        RenderTexture.active = _compositeTexture;
        GL.Clear(false, true, Color.black);
        RenderTexture.active = previous;
    }

    internal void Release()
    {
        _picture = null;
        ReleaseTexture();
        _visible = null;
        _opus.Release();
        _sonnet.Release();
        _frame.Release();
        Destroy(_directors);
        _history.Release();
        _contours.Release();
        Destroy(_nocturne);
        Destroy(_signal);
        Destroy(_atelier);
        Destroy(_matsuri);
        Destroy(_workshop);
        Destroy(_diner);
        Destroy(_arena);
        Destroy(_voyage);
        Destroy(_material);
        _material = null;
    }

    void ReleaseTexture()
    {
        if (_compositeTexture == null) return;
        if (RenderTexture.active == _compositeTexture) RenderTexture.active = null;
        _compositeTexture.Release();
        Destroy(_compositeTexture);
        _compositeTexture = null;
    }
}

} // namespace Rvm.Demo
