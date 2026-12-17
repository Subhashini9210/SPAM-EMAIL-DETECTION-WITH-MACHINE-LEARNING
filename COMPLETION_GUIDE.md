# Project Completion Guide

## Primary deliverable

The primary deliverable is the Django email spam detector. It accepts pasted email text, classifies it as spam or ham, and returns an uncertain result when the model's decision margin is low. It is not connected to an email inbox or mail server.

The separate SMS classifier under `spam-detection/` is optional and saves its model under its own output directory.

## Verified locally

- Django checks and tests pass.
- The SMS pytest suite passes.
- The bundled email model produces a spam/ham prediction in the web app.
- The email classifier's reported hold-out evaluation can be reproduced with `python train_model.py training_corpus`.

Run the current checks from the repository root:

```powershell
python manage.py check
python manage.py test
python -m pytest -q
```

## Before external submission or deployment

1. Review the report and slides for institution-specific requirements.
2. Verify that the author and supervisor details in `AUTHORS.md` are correct.
3. Check the latest GitHub Actions run; local success does not prove remote CI passed.
4. If deploying, configure a unique production secret and allowed host, then verify the hosted health check and persistent data needs.

The report and slide PDFs are generated deliverables alongside `report.md` and `slides.md`. The local Django development server is not an always-on production host.
