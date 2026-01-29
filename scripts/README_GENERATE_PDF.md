Generate FinTrack_Presentation.pdf

1) Install Python if you don't have it (Windows):
   - Download from https://www.python.org/downloads/windows/ and install. Make sure to check "Add Python to PATH".

2) Install dependency:

```powershell
python -m pip install reportlab
```

3) Run the PDF generator (from repo root):

```powershell
python scripts/create_fintrack_presentation_pdf.py
```

4) The script will create `FinTrack_Presentation.pdf` in the repository root.

If you prefer the PPTX route first, generate the PPTX using `scripts/create_fintrack_presentation.py` and then convert to PDF with PowerPoint or LibreOffice as described in the previous README.
