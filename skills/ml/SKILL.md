---
name: ml
description: Runs machine-learning work with experiment discipline - baseline first, leak-free data splits, a success metric written before training, every run logged, the same evaluation before and after on fixed sets and slices, and cost checks before cloud GPU jobs. Use when training, fine-tuning or evaluating models (speech, audio, LLMs, classifiers), preparing datasets, comparing models, or when the user says "train", "fine-tune", "evaluate the model", "which model is better".
argument-hint: "[experiment or question]"
---

# ML

## 1. Before training

- Write the question and the success metric with its threshold before seeing any result ("WER under 12% on the noisy set without adding latency"). Do not move it afterwards.
- Baseline first: measure the simplest option (a pretrained model, the current production model, a heuristic) on your own data. Many experiments end here.
- Search before training: models and datasets on the Hugging Face Hub, papers with results on the same task.

## 2. Data

- Split by the unit that leaks (speaker, session, conversation, customer), never by single utterance or row, and check that near-duplicates do not cross splits.
- Freeze the test set, record its version and hash, and never tune on it.
- Look at the data: listen to or read a random sample, check label quality, and check balance across conditions (noise, accents, devices, lengths).
- Customer or personal data goes to an external service only with the user's explicit OK.

## 3. Runs

- Smoke-test on the Mac first: the whole pipeline on a tiny subset, and overfit one batch to prove the training loop learns.
- Before a cloud GPU job, estimate memory and hours, state the cost, and get the user's go-ahead; set a time or budget cap.
- Seed everything and pin library versions. For every run, failed ones included, log the config, git commit, data version, metrics and artifact path in one tracker (the project's MLflow, Trackio or W&B; otherwise a `runs.tsv`).
- Change one thing at a time between runs.

## 4. Evaluation

- Same eval set and script before and after. Report the delta with its run-to-run spread (several seeds when the gap is small) and per slice, not only the mean.
- Measure what users feel:
  - **Speech to text:** WER and CER on normalised transcripts, real-time factor, time to first partial result.
  - **Text to speech:** listening ratings or a pinned automatic quality predictor, time to first audio, pronunciation spot checks.
  - **Denoising and enhancement:** PESQ, STOI or DNSMOS, the recogniser's WER after denoising, and a check that clean speech is not damaged.
  - **LLMs and agents:** a versioned eval suite with a pinned judge model and versioned prompts, task success on real cases, and a human spot check of a sample.
- Vet any claimed improvement with `istack:benchmark`.
- Keep a failed-attempts table: what was tried, the result, and why it did not work.

## 5. Report

Verdict first (ship, iterate or drop), then the numbers against the baseline with spread and slices, the run IDs, the cost, and what was not evaluated.
