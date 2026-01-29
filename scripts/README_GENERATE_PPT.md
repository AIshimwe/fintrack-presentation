Run instructions for generating the FinTrack PowerPoint

1) Install python and pip if not already installed (Windows: install from python.org and add to PATH).

2) Install dependency:

```powershell
python -m pip install python-pptx
```

3) Run the generator script (from the repo root):

```powershell
python scripts/create_fintrack_presentation.py
```

4) The script will create `FinTrack_Presentation.pptx` in the repository root. Open it in PowerPoint, Keynote, or any compatible viewer.

Notes:
- If you want me to generate the `.pptx` here, tell me and I will run the script (I can run it for you). Otherwise, run locally with the steps above.
- If you want different slide wording, color, or to include screenshots, tell me what to change and I will update the script or produce the `.pptx` directly.
