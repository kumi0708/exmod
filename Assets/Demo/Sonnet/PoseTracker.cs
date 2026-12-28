using System;
using MoveNet.CoreML;
using UnityEngine;

namespace Rvm.Demo {

// Follows the pose of the person in the presented frames.
public sealed class PoseTracker : MonoBehaviour
{
    // Rate at which the focus points approach a new pose, per second. It hides
    // the jitter between detections.
    const float FocusRate = 12;

    readonly Vector3[] _joints = new Vector3[17];


    // xy: position in frame UV, z: confidence
    internal ReadOnlySpan<Vector3> Joints => _joints;
    // Smoothed positions of the head and the torso in frame UV
    internal Vector2 Head { get; private set; } = new(0.5f, 0.65f);
    internal Vector2 Torso { get; private set; } = new(0.5f, 0.45f);

    internal void Observe(ReadOnlySpan<Vector3> joints) => joints.CopyTo(_joints);

    internal void ResetTracking() => Array.Clear(_joints, 0, _joints.Length);

    void Update()
    {
        if (!PersonMeasure.TryMeasure(_joints, out var person)) return;
        var follow = 1 - Mathf.Exp(-FocusRate * Time.deltaTime);
        Head = Vector2.Lerp(Head, person.Head, follow);
        Torso = Vector2.Lerp(Torso, person.Torso, follow);
    }
}

} // namespace Rvm.Demo
