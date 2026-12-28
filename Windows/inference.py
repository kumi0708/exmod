"""Local RGBA frame pipe. Unity rows start at the bottom, model rows at the top."""
from pathlib import Path
import sys
import numpy as np
import onnxruntime as ort
from PIL import Image

root = Path(sys.prefix)
options = ort.SessionOptions()
options.intra_op_num_threads = 4
def model(name):
    return ort.InferenceSession(str(root / name), options, providers=["CPUExecutionProvider"])

rvm = model("rvm.onnx")
pose = model("pose.onnx")
width, height = 640, 360
pipe = sys.stdin.buffer
state = None
while flag := pipe.read(1):
    raw = pipe.read(width * height * 4)
    if len(raw) != width * height * 4:
        break
    if state is None or flag == b"\x01":
        state = [np.zeros((1, 1, 1, 1), np.float32)] * 4
    frame = np.frombuffer(raw, np.uint8).reshape(height, width, 4)
    rgb = frame[::-1, :, :3]
    src = rgb.transpose(2, 0, 1)[None].astype(np.float32) / 255
    inputs = dict(zip(("r1i", "r2i", "r3i", "r4i"), state))
    # Keep full-frame guided upsampling. On the Windows CPU, 0.375 took
    # 84 ms per matte at 640x360 versus 254 ms at 0.75.
    inputs.update(src=src, downsample_ratio=np.array([0.375], np.float32))
    alpha, *state = rvm.run(["pha", "r1o", "r2o", "r3o", "r4o"], inputs)
    result = frame.copy()
    result[:, :, 3] = (alpha[0, 0, ::-1].clip(0, 1) * 255).astype(np.uint8)

    square = np.zeros((1, 192, 192, 3), np.int32)
    square[0, 42:150] = np.asarray(Image.fromarray(rgb).resize((192, 108)))
    joints = pose.run(None, {"input": square})[0].reshape(17, 3)
    joints[:, 0] = 1 - (joints[:, 0] * 192 - 42) / 108
    sys.stdout.buffer.write(result.tobytes())
    sys.stdout.buffer.write(joints[:, [1, 0, 2]].tobytes())
    sys.stdout.buffer.flush()
