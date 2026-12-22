$ErrorActionPreference = "Stop"

$backendDirectory = Split-Path -Parent $MyInvocation.MyCommand.Path
$backendPython = Join-Path $backendDirectory "venv\Scripts\python.exe"

if (-not (Test-Path -LiteralPath $backendPython)) {
    throw "Backend virtual environment not found at '$backendPython'. Create it and install requirements.txt before starting the API."
}

Set-Location -LiteralPath $backendDirectory
# Fail at startup with the interpreter and repair command instead of accepting
# uploads that cannot be processed.
& $backendPython -c "import pymupdf; assert callable(pymupdf.open)"
if ($LASTEXITCODE -ne 0) {
    throw "PyMuPDF is unavailable in $backendPython. Run: & '$backendPython' -m pip install -r '$backendDirectory\requirements.txt'"
}
# Uvicorn's Windows reload worker can fall back to the base Python executable,
# bypassing this venv's installed PDF and OCR dependencies.
& $backendPython -m uvicorn main:app --port 8000 @args
exit $LASTEXITCODE
