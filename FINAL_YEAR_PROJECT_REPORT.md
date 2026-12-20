# Spam Email Detection Using Machine Learning

## Executive summary

This project provides a Django web app that classifies submitted email text as
spam or ham. Its training pipeline parses labeled CSV data or an extracted
Apache SpamAssassin corpus, transforms text with TF-IDF unigram/bigram
features, and trains a class-weighted Logistic Regression classifier. The
classifier is saved as a scikit-learn pipeline and loaded by the web app.

The repository also contains a separate SMS classification exercise under
`spam-detection/`. That project uses the UCI SMS Spam Collection and
Multinomial Naive Bayes. Its data and metrics are distinct from the email app.

## Problem and scope

The email app demonstrates a supervised binary text-classification workflow:
data loading and label normalization, stratified hold-out evaluation, model
serialization, and prediction through a web interface. It uses message text;
it does not inspect email headers, attachments, links, or sender reputation.

This is a portfolio-scale demonstration, not a production spam-filtering
service. The bundled SpamAssassin corpus is historical, and performance on it
does not guarantee performance on current or real-world inbox data.

## Email model

The root `train_model.py` script supports a labeled CSV with `label` and
`message` columns or an extracted SpamAssassin corpus. It normalizes supported
ham/spam labels, removes empty messages, performs a stratified 80/20 split
(random seed 42), trains the pipeline, and prints a classification report and
confusion matrix.

The pipeline consists of:

1. TF-IDF text features with unigrams and bigrams.
2. Class-weighted Logistic Regression.

The Django view loads the saved pipeline, limits input length, validates model
outputs, and returns an "Uncertain" result for predictions whose decision
margin is below a configured threshold. This threshold is exploratory: it was
selected after observing held-out results and has not been validated on an
independent dataset.

## Reported evaluation

The README reports a hold-out result for the bundled email model trained on
2,796 messages from the SpamAssassin `easy_ham_2` and `spam_2` folders. The
stratified test split contained 560 messages.

| Metric | Reported result |
| --- | ---: |
| Accuracy | 97.86% |
| Spam precision | 98.55% |
| Spam recall | 97.14% |
| Spam F1 | 97.84% |

Confusion matrix (true labels in rows, predicted labels in columns; ham then
spam):

```text
             Predicted ham  Predicted spam
True ham             276               4
True spam              8             272
```

These are reported reference results, not an independent reproduction in this
report. They should be described with the dataset and split, not as a guarantee
of live-email performance. No cross-validation score is published.

## Web application and testing

The Django app provides a form for submitting email text and reports the
classifier's result. The repository includes tests for input validation,
predictions, missing models, and label normalization. GitHub Actions has also
run the Django and SMS test suites successfully on Python 3.10 and 3.11.

To run the application locally, install the root requirements, apply Django
migrations, and start the development server:

```bash
python -m pip install -r requirements.txt
python manage.py migrate
python manage.py runserver
```

## Limitations and next steps

- The dataset is old and may not represent today's spam.
- Text-only classification misses useful headers, sender history, and link
  signals.
- The confidence-margin threshold needs validation on a separate dataset.
- Future evaluation should use a newer, independently held-out corpus and
  report false-positive/false-negative costs and abstention coverage.
- Production use would require privacy controls, monitoring, and a retraining
  process.

## Separate SMS experiment

The `spam-detection/` directory is a separate SMS project. It uses the UCI SMS
Spam Collection, CountVectorizer, and Multinomial Naive Bayes. It has its own
training command and tests. No measured SMS score is claimed in this report;
the email results above do not apply to it.
