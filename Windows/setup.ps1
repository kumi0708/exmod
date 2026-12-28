$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot
$envDir = Join-Path $project 'Library/InferenceEnv'
py -3.11 -m venv $envDir
if ($LASTEXITCODE) { throw 'Python 3.11 venv creation failed' }
& "$envDir/Scripts/python.exe" -m pip install onnxruntime==1.32.0 numpy==2.4.6 pillow==13.0.0
if ($LASTEXITCODE) { throw 'Dependency installation failed' }
Invoke-WebRequest 'https://github.com/PeterL1n/RobustVideoMatting/releases/download/v1.0.0/rvm_mobilenetv3_fp32.onnx' -OutFile "$envDir/rvm.onnx"
Invoke-WebRequest 'https://huggingface.co/Xenova/movenet-singlepose-lightning/resolve/main/onnx/model.onnx' -OutFile "$envDir/pose.onnx"
