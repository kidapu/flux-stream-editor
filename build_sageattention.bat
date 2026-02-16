@echo off
echo === Setting up VS environment ===
call "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvarsall.bat" amd64
if errorlevel 1 (
    echo FAILED to set up VS environment
    exit /b 1
)
set CUDA_HOME=C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.6
set DISTUTILS_USE_SDK=1
set MAX_JOBS=1
echo CUDA_HOME=%CUDA_HOME%
echo DISTUTILS_USE_SDK=%DISTUTILS_USE_SDK%
echo MAX_JOBS=%MAX_JOBS%
echo === cl.exe location ===
where cl
echo === nvcc location ===
where nvcc

echo === Cloning SageAttention repo ===
if exist _sage_build rd /s /q _sage_build
git clone --depth 1 https://github.com/thu-ml/SageAttention.git _sage_build
if errorlevel 1 (
    echo FAILED to clone SageAttention
    exit /b 1
)

echo === Patching setup.py to reduce thread count ===
powershell -Command "(Get-Content _sage_build\setup.py) -replace '--threads=8','--threads=1' | Set-Content _sage_build\setup.py"

echo === Installing ninja ===
uv pip install ninja

echo === Building SageAttention2 from local source ===
uv pip install ./_sage_build --no-build-isolation
echo === DONE (exit code: %ERRORLEVEL%) ===
pause
