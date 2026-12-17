# Setup and Execution

The primary project is a Django web app that classifies pasted email text. The SMS classifier in `spam-detection/` is a separate exercise with its own model artifact.

## Requirements

- Python 3.10 or newer
- Windows PowerShell, Command Prompt, or a Unix-like shell

## Run the email web app

From the repository root:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python manage.py check
python manage.py test
python manage.py migrate
python manage.py runserver
```

Open [http://127.0.0.1:8000/](http://127.0.0.1:8000/). The checked-in demo classifier is loaded from `artifacts/spam_classifier.joblib`. The local development server stops when its process exits and is not intended for public production hosting.

On macOS or Linux, activate the environment with `source .venv/bin/activate`; the remaining commands are the same.

## Retrain the email classifier

Provide a labeled CSV with `label` and `message` columns, a tab-separated labeled file, or an extracted Apache SpamAssassin corpus:

```powershell
python train_model.py path\to\messages.csv
python train_model.py path\to\spamassassin-corpus
```

The training script reports hold-out metrics and saves only the email model to `artifacts/spam_classifier.joblib`. The standalone SMS training script uses `spam-detection/outputs/models/` and does not replace the Django app's model.

## Run the SMS exercise (optional)

```powershell
Set-Location spam-detection
python -m pip install -r requirements.txt
python src\spam_detection\download_data.py
python src\spam_detection\train.py
Set-Location ..
python -m pytest -q
```

Downloading the SMS dataset requires an internet connection. Its trained model and outputs belong to the SMS exercise, not the Django email app.

## Deployment

`render.yaml` describes a Render web service. Render should provide `DJANGO_SECRET_KEY`; production must use `DJANGO_DEBUG=false` and an allowed hostname. SQLite storage on a free ephemeral service is not durable, and the free tier may sleep when idle. For a persistent public deployment, configure durable storage or a managed database and verify the deployment's health check.
