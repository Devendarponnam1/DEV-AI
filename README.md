# DEV AI — Intelligent PACS & Diagnostic Assistant

A complete **locally runnable full-stack research demonstration** based on the MED-AI 360 prototype, now with password-based user authentication, account-specific persistent data, a simulated clinical worklist, DICOM research previews, an actual trainable non-medical CNN lab, research classifier evaluation scripts, assistant, drafts and audit history.

**Not for patient care.** Demo medical findings and scores are fictional; imported research DICOM previews receive no diagnoses or simulated findings. Do not upload identifiable patient records.

## 1. Open in Visual Studio Code with GitHub Copilot (Windows)

Extract this ZIP to a folder such as `E:\DEV_AI`. Open the extracted repository root using **File → Open Folder** in VS Code. Install the Python, Python Debugger, GitHub Copilot and GitHub Copilot Chat extensions; sign in to GitHub using your own account. The repository includes source, automatic tests and Copilot project instructions. No .env file or external service configuration is needed for default local operation.

### Option A: Python 3.11 virtual environment (recommended)

Open VS Code Terminal → PowerShell in the repository root:

```powershell
py -3.11 -m venv .venv
.\.venv\Scripts\python.exe -m pip install --upgrade pip
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m uvicorn backend.main:app --host 127.0.0.1 --port 8000
```

Open **http://127.0.0.1:8000/** in your browser. No separate frontend server or Node build is required. The basic app works without PyTorch; install the optional AI dependency below to enable the real model lab. Swagger API explorer: **http://127.0.0.1:8000/docs**. Use the same host for authentication and app access. The optional .env.example documents local settings.

Alternatively run `.\run_windows.ps1` if your normal PowerShell policy permits scripts, or execute the manual commands above. The VS Code launch configuration also supports F5 after selecting the .venv Python interpreter.

### Option B: Conda

```powershell
conda create -n devai python=3.11 -y
conda activate devai
python -m pip install -r requirements.txt
python -m uvicorn backend.main:app --host 127.0.0.1 --port 8000
```

### Option C: Linux/macOS

```bash
bash run_linux.sh
```

### Option D: Docker (optional)

With Docker Desktop / Docker Compose v2 installed:

```
docker compose up --build
```

The app is bound to the host's loopback address only, at port 8000. Restarting preserves database files in the named volume. The supplied Compose configuration uses recent Compose support for optional env files. Do not expose this prototype to the Internet.

## 2. Authentication — password only

1. Open the application. Unauthenticated access redirects to **Sign in**.
2. Click **Sign up** and enter first name, last name, email, country, national mobile number, password and confirmation.
3. The country selector includes international dialing regions supported by the phone-number library, including India (+91). Phone is normalized and checked for valid regional mobile-number format.
4. Password must be at least **8 characters, with one uppercase letter, one digit and one special character**. Confirmation must match.
5. Click **Create account**. The account is saved to SQLite, an HttpOnly session cookie is issued and the research dashboard opens immediately.
6. After sign-out, enter the registered email and password to sign in directly.
7. **Account & access** displays registered details and account activity.

No OTP, email or SMS service, API key, or third-party account is required. Email and mobile format are validated, but their ownership is not confirmed. Use fictional contact details when testing. The application is for local research only.

For an existing installation, back up the entire data directory and stop the earlier server before using this version. To retain old accounts and workspace data, keep the same data directory (or set DEVAI_DATA_DIR to its location). Existing accounts can sign in using their passwords even if the old contact-confirmation step was not completed. Legacy database tables are left untouched; fresh databases contain only the current authentication tables. A clean extraction starts with a new data directory unless explicitly configured otherwise.

## 3. Research dashboard workflow

After signing in:

- **Overview:** received studies, pending priority findings, reviews and modality chart.
- **Study worklist:** search and modality/status filtering.
- **Receive demo study:** inserts a fictional study into the database.
- **Diagnostic viewer:** synthetic procedural phantoms; frame, contrast, zoom and ROI controls.
- **Run AI simulation:** asynchronous backend job generates fictional research output for synthetic studies only.
- **Mark as reviewed:** changes the completed demo case state.
- **AI assistant:** backend study-aware response templates, no actual LLM.
- **AI model lab:** actual saved PyTorch CNN running on generated artificial grayscale images only. Reports device, inference timing, predicted class and scores.
- **Reports:** generate/edit/save drafts in SQLite; download text.
- **Activity log:** local study-action history.
- **Account & access:** registered details and login activity.
- **Architecture:** conceptual production design.
- **Import DICOM:** accepts a synthetic or explicitly de-identified, uncompressed monochrome DICOM with the required metadata flags; generates PNG previews only. No classification is run on imports.

Try DICOM import with a guaranteed fictional phantom:

```
python scripts/generate_demo_dicom.py
```

Then click **Import DICOM**, choose `samples/synthetic_phantom.dcm`. The pixel image is artificial. Do not infer disease from it. DICOM preview support is limited to 32 MB files, 64 frames maximum, 24 million total pixels and uncompressed monochrome pixel data. This is not a diagnostic DICOM viewer. Source DICOM is not retained by the app; generated PNGs are stored locally. Metadata flags are not proof that an image is anonymized.

## 4. Optional local Orthanc PACS round trip

```
docker compose --profile pacs up --build
```

Orthanc HTTP interface: http://127.0.0.1:8042/ (development login demo / local-demo-only). DICOM port 4242, AE title DEVAI_DEMO. These are **local demonstration credentials only**.

With the base Python requirements installed, generate and send a fictional phantom to Orthanc, retrieve it through its REST API, then upload it in the signed-in DEV AI viewer:

```
python scripts/orthanc_demo.py
```

This saves `samples/orthanc_roundtrip.dcm`. The frontend does not automatically route studies from Orthanc yet. The Compose/Orthanc path is optional and was not executed in the verification environment. Do not use the supplied Orthanc configuration for real clinical systems.

## 5. Real AI model, training and Windows GPU verification

The project includes a trained TorchScript CNN and its paired evaluation manifest in research_assets/. The artificial task is presence or absence of a bright shape. Model lab executes actual inference, not a prewritten score. The earlier synthetic medical findings in the study worklist remain simulations; there is **no clinical inference on imported images**.

### On your MSI Vector RTX 5070 Ti (Windows)

Use the same activated Conda environment as DEV AI. Your previously working PyTorch 2.10.0+cu128 configuration is suitable for trying this model. If you need a fresh CUDA 12.8 build for Python 3.11/Windows, first install the base requirements, then use the official PyTorch CUDA wheel index:

```powershell
python -m pip install torch==2.10.0 --index-url https://download.pytorch.org/whl/cu128
python scripts/check_gpu.py --require-cuda
```

This explicit check fails if CUDA is inaccessible rather than silently reporting GPU success. For CPU-only testing instead:

```powershell
python -m pip install torch==2.10.0 --index-url https://download.pytorch.org/whl/cpu
python scripts/check_gpu.py
```

Launch the server normally; open **AI model lab**. It automatically chooses CUDA if available, otherwise CPU. To insist on CUDA rather than CPU fallback:

```powershell
$env:DEVAI_DEVICE="cuda"
python -m uvicorn backend.main:app --host 127.0.0.1 --port 8000
```

### Train and evaluate the actual artificial CNN

```powershell
python scripts/train_synthetic_cnn.py --device cuda --epochs 8
python scripts/infer_synthetic_cnn.py --device cuda
```

Replace cuda with cpu or auto when appropriate. The script trains on 1,200 artificial images, selects a checkpoint using 240 artificial validation images, saves weights, then evaluates 400 independent artificial test images. It records the model hash, split sizes, training device, history and confusion matrix in research_assets/phantom_cnn.json. These are not patient-data results. The supplied model was trained and tested on CPU.

### Offline labelled-data research experiment

A separate supervised training pipeline accepts an authorized, de-identified, preprocessed 2D PNG/JPEG dataset with one image per independent patient and an explicit train/val/test split. This is a generic research classifier, not a full multimodality diagnosis model. See docs/CLINICAL_VALIDATION_PLAN.md before using clinical data.

For a fully artificial demonstration of the separate pipeline:

```powershell
python scripts/make_research_example.py
python scripts/train_research_classifier.py --manifest samples/labelled_artificial/manifest.csv --research-only --device auto --epochs 8
```

The output JSON includes AUROC, accuracy, sensitivity, specificity, Wilson confidence intervals, split counts and a confusion matrix on the held-out research test set. Patient IDs may not repeat; identical files are rejected. No offline model is automatically registered for clinical inference. Only load locally trusted model files. Use your institutional approvals and methodology for actual medical investigations.

### Interface and complete Windows check

The non-rendering UI integration test can be repeated with Node.js:

```powershell
npm install
python tests/ui_dom_smoke.py
```

For actual Chromium browser testing:

```powershell
python -m pip install -r requirements-browser.txt
python -m playwright install chromium
python tests/browser_smoke.py
```

Run the end-to-end verification script from the same activated environment:

```powershell
.\verify_windows.ps1 -RequireCuda
```

The script runs API tests, requires actual CUDA, trains and runs an artificial CNN, then launches a temporary local test server and browser. It does not modify the main application database. Remove -RequireCuda for a CPU/automatic check. System/browser installation and GPU checks must pass on your machine before claiming Windows testing. The browser test could not run in the generation environment because Chromium was missing and its download was blocked. The 17 backend tests, API-connected JavaScript DOM test and CPU training/inference were executed successfully here. The DOM test does not render browser pixels.

## 6. Database

`data/auth.sqlite3` contains:
- users (names, normalized email, phone, country, password salt/hash and registration timestamp)
- auth_events (account creation, sign-in and sign-out records)
- sessions (session-token digest, user, expiry)
- rate_limits (hashed keys and timestamps)

Each registered account has its own `data/users/<account-id>/medai.sqlite3` with studies, drafts, logs and settings, plus preview PNGs in frames/. Browser cookies contain only opaque session tokens. Passwords are salted scrypt hashes, not plaintext. Session tokens are not stored in plaintext in the database. Real account contacts still constitute personal data: keep data/ private and back up securely. SQLite is not a clinical identity database.

View redacted DB account activity counts:

```
python scripts/inspect_db.py
```

## 7. GitHub Copilot and GitHub

GitHub Copilot is a coding assistant inside your IDE, not a hosting/runtime service. Run this project in your VS Code terminal. For your own GitHub repository (create an empty private repository first):

```
git init
git add .
git commit -m "Initial DEV AI research project"
git branch -M main
git remote add origin <YOUR_PRIVATE_GITHUB_REPOSITORY_URL>
git push -u origin main
```

Ask Copilot Chat (from the opened project folder):

> Read README.md and .github/copilot-instructions.md, inspect the existing files and tests, then explain how DEV AI runs end-to-end. Preserve authentication, per-user data isolation, synthetic DICOM safety checks, password hashing and login rate limits, and never hard-code credentials. Run the tests before making changes.

GitHub Actions runs backend tests and frontend syntax checks on push/PR. This repository includes no private remote setup or account credentials.

## 8. Verification and limitations

```
python -m unittest discover -v
node --check frontend/app.js
node --check frontend/auth.js
```

Node is optional and is used only for JS checks. Backend tests include real phantom inference (when PyTorch is installed), immediate account creation, password-only login, login rate limiting and account activity records, protected endpoints, account isolation, persistence, simulation, review, draft handling, DICOM import and separation, invalid-file rejection. The actual CPU phantom CNN training and inference passed here. Browser execution, GPU training on your Windows laptop and optional Docker/Orthanc require local verification.

Not included: clinical-grade PACS implementation, full DICOM series management or diagnostic window/level, approved medical models, real LLM, hospital/HIS HL7/FHIR connection, production MFA/reset/recovery, role-based enterprise permissions, encrypted storage at rest, hardened audit/compliance, independent security validation, cloud hosting or real patient data. Develop and clinically validate these in separate stages. **Never deploy this prototype for patient care.**
