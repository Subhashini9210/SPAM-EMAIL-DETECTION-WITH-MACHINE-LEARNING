# Spam Email Detection Using Machine Learning

## Slide 1: Title

- Spam Email Detection Web Application
- Author: Subhashini (@Subhashini9210)
- Django and scikit-learn

## Slide 2: Problem and scope

- Spam messages can clutter inboxes and contain deceptive or harmful links.
- This project classifies pasted email text as spam or ham.
- It is an educational prototype, not an email gateway or mailbox integration.

## Slide 3: Dataset

- Apache SpamAssassin public corpus
- 2,796 messages from `easy_ham_2` and `spam_2`
- Text extracted from the subject and plain-text message body
- Stratified 80/20 train and hold-out split; random seed 42

## Slide 4: Machine-learning pipeline

1. Parse email subject and plain-text body.
2. Normalize labels to ham or spam.
3. Convert text to TF-IDF features using unigrams and bigrams.
4. Train class-balanced logistic regression.
5. Save the pipeline to `artifacts/spam_classifier.joblib`.

## Slide 5: Web application

- Django serves a simple email-text form.
- Empty input and messages over 20,000 characters are rejected.
- Results are shown as Spam, Ham, or Uncertain.
- Low-margin predictions are labeled uncertain for manual review.
- The SMS exercise uses a separate model path and cannot overwrite the email model.

## Slide 6: Hold-out results

| Measure | Result |
|---|---:|
| Hold-out messages | 560 |
| Accuracy | 97.86% |
| Ham precision / recall / F1 | 0.97 / 0.99 / 0.98 |
| Spam precision / recall / F1 | 0.99 / 0.97 / 0.98 |

Confusion matrix (actual rows, predicted columns):

|  | Ham | Spam |
|---|---:|---:|
| Ham | 276 | 4 |
| Spam | 8 | 272 |

## Slide 7: Limitations

- Historical corpus; new spam patterns may differ.
- Text-only classification; no sender, header, attachment, or link analysis.
- Results are from one hold-out split and do not guarantee future performance.
- The uncertainty threshold needs independent calibration before production use.

## Slide 8: Running and testing

```powershell
python -m pip install -r requirements.txt
python manage.py migrate
python manage.py runserver
```

- Open `http://127.0.0.1:8000/`.
- Run checks with `python manage.py check`, `python manage.py test`, and `python -m pytest -q`.
- The local development server is not a permanent public hosting service.

## Slide 9: Conclusion

- Demonstrates an end-to-end Django and scikit-learn spam-classification prototype.
- Reproduces 97.86% accuracy on the selected SpamAssassin hold-out set.
- Next steps: validate on current representative email, calibrate uncertainty, and monitor a production deployment.
