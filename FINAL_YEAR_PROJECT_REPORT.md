# Spam Email Detection Web Application Using Machine Learning

**Author:** Subhashini (@Subhashini9210)<br />
**Project:** Spam Email Detection<br />
**Submission date:** September 2026

## Abstract

This project implements a web application that classifies pasted email text as spam or ham. A scikit-learn text-classification pipeline is trained on the Apache SpamAssassin public corpus and served through Django. The application validates submitted text, limits message size, and reports uncertain results for predictions with a small decision margin. A stratified hold-out evaluation on 560 messages achieved 97.86% accuracy. The system is a local text-classification tool; it does not connect to a user's mailbox or automatically filter incoming mail.

## 1. Introduction

Unsolicited email can clutter inboxes and expose recipients to deceptive offers and phishing attempts. This project demonstrates a reproducible machine-learning approach to identifying spam from message text and presents the result through a small Django web interface.

The main goal is to provide an educational prototype with a trained model, input validation, clear prediction feedback, and repeatable evaluation. A separate SMS classification exercise is included elsewhere in the repository but is not the subject of this report.

### 1.1 Problem statement

Recipients receive a large volume of unsolicited and potentially harmful email. Spam filtering must reduce unwanted messages while avoiding incorrect rejection of legitimate mail. Manual filtering is difficult to scale, whereas a statistical text classifier can learn patterns from a labeled collection of messages and assign a new message to a spam or ham category.

### 1.2 Objectives

The objectives of the project are:

- to collect, clean, and use a labeled email corpus for supervised learning;
- to implement and evaluate a reproducible TF-IDF and logistic regression pipeline;
- to provide a Django web interface for entering email text;
- to distinguish clearly between empty input, oversized input, missing models, and prediction results;
- to identify low-confidence predictions as uncertain rather than forcing a false certainty;
- to separate the email model from the optional SMS model in the repository; and
- to document setup, evaluation, limitations, and deployment considerations.

### 1.3 Scope

The prototype accepts pasted email text and returns `Spam`, `Ham`, or `Uncertain`. It does not access a mailbox, authenticate with an email provider, open links or attachments, or modify an existing inbox. It is therefore an analysis and demonstration tool rather than a complete email security system.

The scope is limited to English and multilingual content that is represented adequately by the training corpus. The project does not implement sender-domain reputation, SPF/DKIM/DMARC verification, attachment scanning, URL reputation checking, or real-time threat intelligence.

## 2. Dataset

The email classifier uses 2,796 messages from the Apache SpamAssassin public corpus, using the `easy_ham_2` and `spam_2` folders. The training code parses message subjects and plain-text bodies, skips unreadable files, and labels examples according to their corpus folder.

The corpus is historical and does not represent every current email style, language, or threat. The dataset reference is the [Apache SpamAssassin public mail corpus](https://spamassassin.apache.org/old/publiccorpus/readme.html).

## 3. Method

The training script in `train_model.py` performs the following steps:

1. Extract the subject and available `text/plain` body from each email.
2. Normalize supported labels to `ham` and `spam`.
3. Split the data into an 80/20 stratified training and hold-out set with random seed 42.
4. Convert text to TF-IDF features using lowercasing, Unicode accent stripping, and unigrams and bigrams.
5. Train a class-balanced logistic regression classifier with a maximum of 1,000 iterations.
6. Save the email pipeline to `artifacts/spam_classifier.joblib`.

The Django app loads this email-specific artifact. The standalone SMS exercise saves to `spam-detection/outputs/models/`, so training it does not overwrite the email model.

### 3.1 Text preprocessing

The training pipeline combines subject and plain-text body content. Subject text is prefixed as `Subject:` so that subject-only wording can contribute to the learned representation. HTML, attachments, and binary parts are not used for the primary classifier.

Before classification, the `TfidfVectorizer` converts text to lowercase Unicode tokens and generates both unigrams and bigrams. The `strip_accents="unicode"` option normalizes accented characters, while sublinear term-frequency scaling reduces the influence of repeatedly occurring words. TF-IDF assigns higher weight to terms that distinguish a document within the corpus and lower weight to terms that occur frequently across many documents.

### 3.2 Logistic regression

Logistic regression learns weights for the sparse TF-IDF feature vector. The probability is based on the logistic function:

\[
P(y=1|x)=\frac{1}{1+e^{-(w^Tx+b)}}
\]

The implementation uses balanced class weights so that neither ham nor spam receives an unintended advantage if the class distribution is uneven. A maximum of 1,000 optimization iterations allows the model to converge. The pipeline is saved as a complete scikit-learn object, which preserves the vectorizer and classifier together.

### 3.3 System design

The application follows a request-processing structure:

1. The user opens the Django page and submits pasted email text.
2. Django strips surrounding whitespace and validates the message.
3. The view loads `artifacts/spam_classifier.joblib` through an in-process cache.
4. The pipeline predicts a class and provides a confidence or decision margin.
5. The view renders `Spam`, `Ham`, or `Uncertain`, together with validation or model errors where applicable.

The email artifact is intentionally resolved as `BASE_DIR/artifacts/spam_classifier.joblib`. This prevents the optional SMS artifact under `spam-detection/outputs/models/` from being used accidentally.

### 3.4 Module responsibilities

| Module | Responsibility |
|---|---|
| `train_model.py` | Reads CSV, TSV, UCI-style, or SpamAssassin corpus input; trains the pipeline; and saves the model |
| `detector/classification.py` | Normalizes supported dataset and prediction labels |
| `detector/views.py` | Validates input, loads the model, calculates confidence, and creates the result |
| `detector/urls.py` | Maps application routes, including the service worker |
| `spam_email_project/settings.py` | Configures Django, templates, static files, security, and deployment settings |
| `detector/tests.py` | Tests validation, model selection, prediction rendering, and secure settings |
| `templates/` | Provides the browser interface, PWA assets, and client-side submission behavior |

## 4. Web application

The Django interface accepts pasted email text up to 20,000 characters and displays a `Spam`, `Ham`, or `Uncertain` result. Empty and oversized inputs are rejected. The app returns an uncertainty message for low-margin predictions rather than presenting every decision as certain.

The model analyzes text only. It does not inspect sender reputation, links, attachments, email headers, or mailbox context, and it should not be treated as a security guarantee.

### 4.1 User interface

The browser page contains a text area with a 20,000-character limit, a submit button, an input hint, validation feedback, and a result section. Django server-side validation is retained even though the browser also has a JavaScript empty-message check. Django also renders the CSRF token for the POST form.

The interface includes a manifest, icons, offline page, and service worker. These assets make the application installable as a progressive web application, but offline classification still requires the trained Django service and should not be interpreted as a background mail filter.

### 4.2 Error and fallback behavior

The application is designed to separate expected states:

- a blank message produces an input-validation error;
- text above 20,000 characters is rejected before model loading;
- a missing email artifact produces instructions to train or restore the model;
- an invalid or unsupported prediction label produces a safe error message; and
- a low-confidence margin produces `Uncertain` instead of either class.

The confidence decision function is used when available. For pipelines without `decision_function`, the app uses probability margin logic. The model cache is process-level and loads the file only once until the process restarts.

## 5. Evaluation

The following results were reproduced by running `python train_model.py training_corpus`. The hold-out set contains 560 messages: 280 ham and 280 spam.

| Class | Precision | Recall | F1-score | Support |
|---|---:|---:|---:|---:|
| Ham | 0.97 | 0.99 | 0.98 | 280 |
| Spam | 0.99 | 0.97 | 0.98 | 280 |
| Accuracy |  |  | 0.98 | 560 |

**Accuracy:** 0.9786 (97.86%)

Confusion matrix (true labels are rows; predicted labels are columns):

|  | Predicted ham | Predicted spam |
|---|---:|---:|
| Actual ham | 276 | 4 |
| Actual spam | 8 | 272 |

These are results from one stratified hold-out split. They are not a guarantee of performance on new or adversarial emails. The confidence-margin behavior is an application rule and has not been independently calibrated on a separate validation dataset.

## 6. Verification

The repository includes Django tests for the page, input validation, prediction rendering, missing models, and model artifact selection. The SMS exercise has a separate pytest suite.

```powershell
python manage.py check
python manage.py test
python -m pytest -q
```

The CI workflows install project dependencies and run these tests. A passing local run does not confirm the status of the latest remote GitHub Actions run.

### 6.1 Test coverage

The verification suite checks important application behaviors rather than only the home page status code:

| Test area | Expected behavior |
|---|---|
| Page loading | The root page and detector title are available |
| Empty input | A clear validation error is displayed |
| Oversized input | Text above 20,000 characters is rejected before model loading |
| Missing artifact | The user receives a training or configuration instruction |
| Spam and ham predictions | Mocked model output is rendered with the correct label |
| Uncertain prediction | A low-margin score is marked for manual review |
| Probability-only pipeline | A model exposing `predict_proba` is supported |
| Label normalization | Ham/spam alternatives such as `no`, `yes`, `0`, and `1` are normalized |
| Invalid confidence | Non-finite values are rejected |
| Artifact isolation | The email model path cannot be replaced by the SMS model path |
| Production settings | A production secret key cannot remain empty or use the development default |

The tests use Django's test client and mocked classifier objects. Mocking is appropriate for web-view behavior because it allows input and rendering logic to be tested independently of a particular model file.

### 6.2 Performance interpretation

Accuracy is an overall fraction of correctly classified messages, while precision and recall describe class-specific behavior. Precision indicates how often a prediction of a class is correct. Recall indicates how many actual messages of that class are found. F1-score combines precision and recall.

For this project:

- ham precision of 0.97 means that 97% of messages classified as ham were actual ham;
- ham recall of 0.99 means that 99% of actual ham messages were found;
- spam precision of 0.99 means that 99% of messages classified as spam were actual spam; and
- spam recall of 0.97 means that 97% of actual spam messages were found.

The confusion matrix shows four ham messages incorrectly predicted as spam and eight spam messages incorrectly predicted as ham. In a real deployment, the relative cost of a false positive and false negative should be considered: flagging legitimate mail may be more disruptive than allowing an unwanted message into the inbox.

### 6.3 Deployment and security

The project includes a Render deployment configuration that uses Gunicorn, runs migrations, collects static files, and sets the application to production mode. Production settings require a unique secret key, enable HTTPS redirects, secure cookies, HSTS, and proxy-header handling for HTTPS.

The deployed service should not assume that an external database or model artifact is persistent unless the platform storage is configured accordingly. In addition, requests should be limited through platform or application rate controls before making the system public. Raw email text should be retained only if necessary and with a clearly defined retention policy.

Potential security and privacy controls for a production version include:

- upload and request-size limits;
- dependency and container scanning;
- HTTPS-only communication;
- logging that excludes message bodies and sensitive fields;
- monitoring for drift and abuse;
- role-based access for administration;
- periodic retraining and external validation; and
- human review for uncertain predictions.

## 7. Limitations and future work

- The classifier uses message text only and does not inspect email metadata or attachments.
- The training corpus is historical and limited in coverage.
- Only a fixed train/hold-out evaluation is reported; additional external validation would strengthen the results.
- The uncertainty threshold should be calibrated on a separate validation set before production use.
- Production deployment would require monitoring, a durable database where needed, and evaluation on representative current data.

Future enhancements should prioritize reliability and operational safety:

1. Add cross-validation and multiple random seeds to measure variance rather than relying on one split.
2. Use a separate calibration dataset to tune the uncertain-result threshold.
3. Compare logistic regression with linear support vector machines, Naive Bayes, and a transformer-based text model.
4. Incorporate safe handling of headers and URLs without allowing external content to execute or leak into logs.
5. Integrate sender-authentication results and attachment/URL scanning for defense in depth.
6. Build a mailbox API integration that keeps tokens in secure server-side configuration.
7. Add dashboard monitoring for accuracy, false positives, false negatives, latency, and dataset drift.
8. Support retraining from a versioned and reviewed dataset while preserving the previously tested model.
9. Improve accessibility and multilingual support in the interface.

Adversarial email variants can evade text-based rules and learned classifiers through misspellings, image-only content, encoded text, deceptive links, or rapidly changing language. These risks should be addressed with layered email-security controls rather than by relying on this prototype alone.

## 8. Conclusion

The project provides a working Django prototype for text-based email spam classification, a reproducible training script, a bundled model, and automated tests. The measured hold-out accuracy is 97.86% on the selected historical corpus. This result is useful as an educational baseline, not a guarantee that every email will be classified correctly.

## References

1. Apache SpamAssassin, [Public Mail Corpus](https://spamassassin.apache.org/old/publiccorpus/readme.html).
2. scikit-learn, [Working With Text Data](https://scikit-learn.org/stable/tutorial/text_analytics/working_with_text_data.html).
3. scikit-learn, [Logistic Regression](https://scikit-learn.org/stable/modules/linear_model.html#logistic-regression).
