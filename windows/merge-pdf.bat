@echo off
REM Wrapper para merge_pdfs.py usando o venv D:\venv_torch

set PYTHON_EXE=D:\venv_torch\Scripts\python.exe
set SCRIPT_DIR=%~dp0
set SCRIPT=%SCRIPT_DIR%merge_pdf.py

"%PYTHON_EXE%" "%SCRIPT%" %*

