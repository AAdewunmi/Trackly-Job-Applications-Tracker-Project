# Trackly Graduate AI Engineer Improvement Review

Review date: 2026-06-26

Note: the requested output filename uses `returnhub`, but the repository,
README, code, and product surfaces are named Trackly. This review assesses the
current Trackly codebase as found in this repository.

## 1. Executive Summary

Trackly is already stronger than a typical graduate portfolio CRUD project. It
has a coherent Django SaaS product, real user ownership rules, PostgreSQL,
Docker, CI, production settings, a Render deployment blueprint, extensive tests,
and a deterministic NLP feature that is integrated into browser and API
workflows.

For a Graduate AI Engineer reviewer, the project currently reads as a
production-minded web application with an explainable retrieval-style NLP
component. That is credible, but it does not yet fully demonstrate the AI
engineering lifecycle. The main missing evidence is not more features; it is a
small, reproducible evaluation workflow, a baseline comparison, data/model
cards, AI-specific observability, and clearer recruiter-facing framing of why
TF-IDF matching is the right first AI solution for this product.

The highest-impact path is to preserve the current app and add a thin but
rigorous AI engineering layer around the existing `apps/insights` pipeline:
golden evaluation cases, baseline metrics, responsible AI notes, sanitized
inference logs, and README/doc updates that make the AI value obvious in under
60 seconds.

Review caveat: Docker was not available in this local environment, so I could
not rerun `make check`. I did run the focused NLP unit checks with the project
virtualenv:

```text
.venv/bin/python -m pytest apps/insights/tests/test_tfidf_similarity.py apps/insights/tests/test_text_processing.py -q
35 passed in 3.20s
```

The existing `coverage.xml` artifact reports approximately 99.42% line coverage
and 94.27% branch coverage, but I did not regenerate it because the local Docker
daemon was unavailable and the artifact paths are container-based.

## 2. Current Strengths

- Clear product concept: job application tracking with target-role matching is
  a coherent applied AI product idea.
- Strong Django structure: `apps/users`, `apps/roles`, `apps/jobs`,
  `apps/dashboard`, and `apps/insights` are separated cleanly.
- Good AI integration boundary: `apps/insights/services.py` centralizes
  insight generation, hashing, persistence, ownership checks, and pipeline use.
- Deterministic NLP pipeline: `apps/insights/nlp/text_processing.py` and
  `apps/insights/nlp/similarity.py` use preprocessing, TF-IDF, cosine
  similarity, stable sorting, score labels, and explainability terms.
- Durable AI outputs: `JobInsight` stores clean inputs, extracted terms,
  overlap evidence, missing terms, score, label, explanation, source hash, and
  pipeline version.
- Idempotency: unchanged cleaned inputs reuse the same insight through
  `source_hash` and `pipeline_version`.
- Security posture is better than average: user-owned selectors, 404 behavior
  for cross-user records, JWT API auth, CSRF middleware, secure production
  settings, and permission tests are present.
- Testing discipline is strong: there are model, service, selector, view, API,
  permission, deployment-config, and NLP unit tests.
- CI/CD readiness is credible: `.github/workflows/ci.yml` runs linting,
  formatting, migration checks, production deploy checks, static collection,
  PostgreSQL-backed tests, coverage, and Codecov upload.
- Deployment maturity is visible: `Dockerfile`, `docker-compose.yml`,
  `render.yaml`, `config/settings/production.py`, and `/health/` are present.
- Documentation is unusually complete: README, architecture, API contract, AI
  contract, deployment guide, demo script, final verification, and local setup
  docs already exist.
- Demo data is useful: `apps/jobs/management/commands/seed_demo_data.py`
  creates deterministic users, applications, target profiles, and persisted
  insights.

## 3. Biggest Gaps

- No empirical AI evaluation artifact. There is no small labelled evaluation
  dataset, evaluation script, baseline comparison, or report showing whether the
  score thresholds and rankings are sensible.
- No model card or data card. `docs/ai-nlp-contract.md` documents behavior, but
  it does not fully cover intended use, limitations, data assumptions,
  fairness, calibration, privacy, and failure modes in a reviewer-ready format.
- No baseline comparison. TF-IDF is reasonable, but there is no comparison
  against a simple keyword-overlap baseline or alternative retrieval approach.
- No AI output monitoring. Production logging exists, but insight generation
  does not currently emit sanitized structured logs for pipeline version,
  source hash, token counts, score label, latency, or created/reused state.
- No `.dockerignore`. Because the `Dockerfile` uses `COPY . /app`, local files
  such as `.env`, `.venv`, `.coverage`, `.git`, and caches can enter the build
  context unless excluded by Docker-specific ignore rules.
- Pipeline version/config can drift. `apps/insights/nlp/similarity.py` defines
  `PIPELINE_VERSION` as a string while `apps/insights/services.py` uses the
  model enum. The values match now, but the contract is duplicated.
- Tokenization has a technical relevance edge case. `_clean_text("Python/Django
  APIs.", None, "C++ and C# roles")` currently produces `pythondjango` instead
  of separating `python` and `django`, and a test asserts that behavior. This
  weakens matching for common slash-separated skill strings.
- Input quality feedback is limited. Blank or very short job descriptions
  become low matches, but users do not receive structured reason codes such as
  `INSUFFICIENT_JOB_TEXT` or `LOW_TARGET_SIGNAL`.
- Dependency management is pinned but not locked with hashes, and there is no
  vulnerability scan or Dependabot configuration visible.
- Recruiter-facing first impression could be sharper. The README is strong but
  long; a reviewer should see the AI pipeline, demo command, screenshots, test
  status, and evaluation evidence immediately.

## 4. AI Engineering Readiness Assessment

### Product Purpose And Problem Framing

Current state: strong. The README and `docs/ai-nlp-contract.md` clearly explain
that Trackly compares job descriptions against target-role profiles and does
not claim to predict hiring outcomes.

Improvement: add a short "AI problem framing" block to the README that states:
input, output, user decision supported, non-goal, and success metric.

### Meaningful AI Value

Current state: credible. The AI/NLP feature adds value by summarizing overlap,
missing terms, and fit score within a real job-search workflow.

Improvement: show evidence that users get better prioritization or review value
from this feature by adding evaluation cases and before/after example flows.

### Separation Of Concerns

Current state: good. NLP utilities live under `apps/insights/nlp`, service
logic lives in `apps/insights/services.py`, persistence lives in
`apps/insights/models.py`, and API/view concerns are separate.

Improvement: add a small pipeline manifest module, for example
`apps/insights/nlp/pipeline.py`, to own version, vectorizer settings,
thresholds, limits, and approved phrases.

### Reproducible Preprocessing, Training, Evaluation, And Inference

Current state: preprocessing and inference are reproducible. Training is not
applicable because the current model is a per-request TF-IDF retrieval
pipeline. Evaluation is missing.

Improvement: add `apps/insights/evaluation.py`,
`apps/insights/management/commands/evaluate_insights.py`, and a small JSON
fixture of labelled examples.

### Model Selection And Baseline Comparison

Current state: TF-IDF cosine is a sensible transparent baseline for the MVP.
However, the repository does not prove why it is preferable to keyword overlap
or a naive count-based score.

Improvement: compare the current TF-IDF pipeline against:

- exact keyword overlap percentage
- normalized Jaccard overlap over processed terms
- optional future embedding similarity, documented as not yet implemented

### Evaluation Metrics

Current state: no evaluation metrics beyond tests that assert deterministic
behavior and relative score ordering.

Improvement: add pairwise ranking accuracy, top-label accuracy on curated
cases, average score by expected match level, threshold confusion matrix, and
reason-code coverage.

### Explainability

Current state: strong for an MVP. The project stores extracted terms, overlap
terms, missing target terms, weighted evidence, and plain-English explanation.

Improvement: add structured reason codes so tests and downstream consumers do
not need to parse explanation text.

### Bias, Error, And Failure-Mode Analysis

Current state: weak. The docs say what the feature does not do, but there is no
documented analysis of bias, failure modes, calibration, or safe use.

Improvement: add `docs/responsible-ai.md` or include a "Responsible AI" section
in a model card.

### Data Validation And Input Quality

Current state: partial. Target keywords are validated as a non-empty list, and
blank text safely produces a low match. However, input length, language, minimum
token count, and noisy text are not surfaced as quality signals.

Improvement: return and persist input quality flags such as
`job_token_count`, `target_token_count`, `input_quality_warnings`, and
`reason_codes`.

### Production-Aware Inference

Current state: acceptable for a deterministic, fast, per-request pipeline.
There is idempotency and persistence, but no latency logging or explicit
timeout/size policy.

Improvement: add max input length, sanitized logs, and docs explaining when this
should move to a background worker.

### Model Artefact Versioning And Loading

Current state: acceptable but should be documented better. There is no trained
artifact to load. The pipeline version and source hash are the current artifact
strategy.

Improvement: create a pipeline manifest and model card stating that no `.pkl` or
`.joblib` artifact is expected for v1 because TF-IDF is fit over the job and
target documents at inference time.

### Testing

Current state: strong. AI-specific tests already cover preprocessing, TF-IDF
contract, deterministic output, score thresholds, explanations, source hashing,
idempotency, ownership, API generation, and browser integration.

Improvement: add evaluation tests, reason-code tests, input-quality tests,
sanitized logging tests, and a Docker ignore contract test.

### CI/CD And Deployment

Current state: strong. CI and Render readiness are well represented.

Improvement: add a Docker image build check, `.dockerignore`, dependency scan,
and optional smoke route check.

## 5. Highest-Impact Improvements

### P0: Must Fix Before Presenting Professionally

1. Add `.dockerignore` to prevent `.env`, `.venv`, `.git`, caches, coverage
   files, and local artifacts from entering Docker build context.
2. Add a small AI evaluation workflow with curated examples, baseline
   comparison, and a committed report.
3. Add model card and data card documentation for the current deterministic
   NLP pipeline.
4. Fix slash-separated technical token handling so `Python/Django` becomes
   `python` and `django`, not `pythondjango`.
5. Centralize pipeline version, vectorizer settings, thresholds, and limits in
   one module to reduce drift.

### P1: Strong Improvements That Would Make The Project Stand Out

1. Add structured reason codes and input quality warnings to `JobInsight`.
2. Add sanitized AI inference logging with pipeline version, source hash, score
   label, token counts, latency, and created/reused status.
3. Add README "60-second technical review" section with architecture diagram,
   AI pipeline diagram, screenshots, demo commands, and evaluation summary.
4. Add dependency safety workflow: Dependabot plus a CI vulnerability scan such
   as `pip-audit`.
5. Add Docker image build to CI after `.dockerignore` exists.
6. Add API schema documentation using DRF schema or `drf-spectacular`.
7. Add a short decision record explaining why deterministic TF-IDF was chosen
   before embeddings or LLMs.

### P2: Optional Polish

1. Add browser smoke tests with Playwright against seeded demo data.
2. Add a lightweight admin insight monitoring page for score distributions and
   recent generation activity.
3. Add performance microbenchmarks for preprocessing and inference on long job
   descriptions.
4. Add a live demo link if the Render deployment is stable.
5. Add a short demo video or GIF stored as a stable repository asset or GitHub
   release asset.

## 6. File-Level Recommendations

| File or folder | Recommendation |
| --- | --- |
| `.dockerignore` | Add this file. Exclude `.env`, `.env.*`, `.venv`, `.git`, `.pytest_cache`, `.ruff_cache`, `.coverage`, `coverage.xml`, `__pycache__`, `*.pyc`, `.DS_Store`, local screenshots, and generated static files except `staticfiles/.gitkeep`. |
| `Dockerfile` | Keep the current runtime, but after `.dockerignore` exists, add a short comment or docs note that build context intentionally excludes local secrets and caches. |
| `.github/workflows/ci.yml` | Add Docker build validation and dependency vulnerability scanning after the current lint/test gates. Keep it small and non-deploying. |
| `README.md` | Add a top-level "60-second review" section: what it does, AI method, why it matters, how to run, key screenshots, test/CI evidence, and current limitations. |
| `README.md` | Replace unstable attachment-only media with tracked or stable assets where possible, or add fallback text links that remain useful if GitHub attachment URLs break. |
| `docs/ai-nlp-contract.md` | Add evaluation summary, baseline comparison, input quality policy, reason-code contract, and explicit "no trained artifact in v1" wording. |
| `docs/model-card.md` | Add a new model card for `nltk-tfidf-cosine-v1`: purpose, inputs, outputs, metrics, limitations, ethical considerations, monitoring, and versioning. |
| `docs/data-card.md` | Add a new data card for demo/evaluation data: source, synthetic nature, fields, sensitive data assumptions, limitations, and intended use. |
| `docs/ai-evaluation.md` | Add a new committed evaluation report with current metrics and baseline comparison. |
| `apps/insights/nlp/text_processing.py` | Fix separator handling for slash, comma, pipe, newline, and common skill delimiters before token normalization. Add tests before changing behavior. |
| `apps/insights/nlp/similarity.py` | Move pipeline constants to a shared manifest. Keep TF-IDF logic here, but import vectorizer settings and thresholds from one place. |
| `apps/insights/nlp/pipeline.py` | Add a new module for `PIPELINE_VERSION`, score thresholds, vectorizer config, term limits, approved phrases, and input length policy. |
| `apps/insights/services.py` | Add sanitized logging around generation. Do not log raw job descriptions, notes, user-entered keywords, or explanations. |
| `apps/insights/models.py` | Consider adding `reason_codes`, `input_quality_warnings`, `job_token_count`, `target_token_count`, and `generation_duration_ms` fields. Keep migration small. |
| `apps/insights/api/serializers.py` | Expose new reason-code and quality fields as read-only if added to `JobInsight`. |
| `templates/insights/partials/job_insight_panel.html` | Display input quality warnings and reason codes in a user-friendly way if added. |
| `apps/insights/evaluation.py` | Add evaluation helpers that run current and baseline scorers over curated cases and return metrics. |
| `apps/insights/management/commands/evaluate_insights.py` | Add a repeatable command to generate evaluation metrics and optionally write `docs/ai-evaluation.md`. |
| `apps/insights/tests/fixtures/insight_eval_cases.json` | Add a small curated dataset of synthetic job/profile pairs with expected relative ordering and labels. |
| `requirements.txt` | Keep direct pins, but add a lock strategy or document why this project uses pinned requirements only. Consider `pip-tools` or `uv`. |
| `.github/dependabot.yml` | Add Dependabot for GitHub Actions and Python dependencies. |

## 7. AI/ML Pipeline Recommendations

### Preprocessing

- Preserve the current deterministic NLTK-backed preprocessing and fallback
  lemmatization.
- Fix separator handling for terms such as `Python/Django`, `CI/CD`,
  `React|TypeScript`, and comma-separated skill lists.
- Add max length and minimum token count checks. For example, warn when a job
  description produces fewer than 8 processed tokens.
- Store token counts as metadata so reviewers can see that low scores are not
  caused only by weak matching, but sometimes by weak source text.

### Feature Engineering

- Keep TF-IDF unigrams and controlled bigrams. The approved phrase policy is a
  good way to keep explanations readable.
- Move approved phrase lists and vectorizer config into a shared pipeline
  manifest.
- Add tests that verify key technical terms survive preprocessing: `python`,
  `django`, `postgresql`, `rest api`, `ci cd`, `c++`, `c#`, `node.js`, and
  `scikit-learn` if those terms matter to target profiles.

### Model Selection

- Keep TF-IDF cosine for v1. It is transparent, deterministic, explainable, and
  cheap enough for synchronous MVP inference.
- Add a baseline scorer: exact keyword overlap or Jaccard similarity over
  processed terms.
- Report where TF-IDF does better or worse than the baseline.
- Do not jump to LLM features until the current matching workflow has
  evaluation evidence.

### Evaluation

- Create 20 to 40 synthetic evaluation cases covering strong match, partial
  match, low match, unrelated job, sparse job description, sparse target
  profile, noisy punctuation, synonyms, and non-engineering roles.
- Use pairwise ranking checks: a related job should score above an unrelated job
  for the same target.
- Use threshold checks: cases labelled "strong" should usually land above 0.50,
  and unrelated cases should land below 0.25.
- Add a failure analysis table in `docs/ai-evaluation.md`.

### Inference

- Keep synchronous inference for now because the pipeline is lightweight.
- Add generation duration measurement in `apps/insights/services.py`.
- Add max input length to avoid accidental large requests causing slow
  per-request vectorization.
- Return structured reason codes such as:
  - `HIGH_OVERLAP`
  - `MISSING_CORE_TARGET_TERMS`
  - `LOW_TEXT_SIGNAL`
  - `NO_SHARED_TERMS`
  - `REUSED_EXISTING_INSIGHT`

### Artefact Storage And Loading

- Document that v1 has no external model artifact because the vectorizer is fit
  over the two current documents at inference time.
- Treat the pipeline manifest as the versioned artifact contract.
- Continue storing `source_hash` and `pipeline_version`.
- If an embedding or trained classifier is added later, use `models/` or
  `artifacts/` with a manifest containing version, training data hash, metrics,
  and load path. Do not add this unless the project actually needs it.

### Explainability

- Preserve weighted overlap and missing-term evidence.
- Add reason codes alongside the text explanation.
- Add an explanation contract test that verifies no raw private notes leak into
  logs or public API fields beyond the intended insight fields.

### Error Analysis

- Add `docs/ai-evaluation.md` with examples of false positives, false
  negatives, and known weak cases.
- Track where TF-IDF underperforms: synonyms, seniority mismatch, soft skills,
  domain transfer, short job descriptions, and over-weighted repeated keywords.

## 8. Testing Recommendations

The current test suite is strong, so these are additive AI-specific tests rather
than replacements.

| Test file | What to add |
| --- | --- |
| `apps/insights/tests/test_text_processing.py` | Add preprocessing correctness tests for slash-separated skills, punctuation-separated skills, `CI/CD`, `C#`, `C++`, `node.js`, duplicate keywords, empty input, and very short input. |
| `apps/insights/tests/test_tfidf_similarity.py` | Add feature generation tests for vectorizer settings imported from the shared manifest, output list lengths, weighted evidence shape, and score type range. |
| `apps/insights/tests/test_pipeline_manifest.py` | Verify one source of truth for pipeline version, thresholds, vectorizer config, term limits, and approved phrase list. |
| `apps/insights/tests/test_evaluation.py` | Load curated evaluation fixtures and verify ranking accuracy, baseline comparison output, threshold behavior, and report schema. |
| `apps/insights/tests/test_services.py` | Add model inference contract tests for reason codes, input quality warnings, token counts, and no raw-text logging. |
| `apps/insights/tests/test_models.py` | If new fields are added, verify JSON list validation for reason codes and warnings, duration non-negative, and token counts non-negative. |
| `apps/insights/tests/api/test_insight_api.py` | Verify API output shape and types for `similarity_score`, `score_label`, weighted evidence objects, reason codes, warnings, `created`, and invalid payloads. |
| `apps/insights/tests/test_insight_permissions.py` | Preserve cross-user failure cases when reason-code fields are added. |
| `apps/jobs/tests/test_job_views.py` | Verify database-backed application detail still renders the prediction panel and warnings after insight generation. |
| `config/tests/test_dockerignore.py` | Verify `.dockerignore` contains `.env`, `.venv`, `.git`, `coverage.xml`, `.coverage`, `__pycache__`, and `.DS_Store`. |
| `.github/workflows/ci.yml` | Add CI coverage for the evaluation command, or at least run `python manage.py evaluate_insights --check` once the command exists. |

Specific behaviors to cover:

- Preprocessing correctness: separator splitting, lemmatization, stop-word
  filtering, and technical term preservation.
- Feature generation: TF-IDF config, n-gram behavior, top-k term selection, and
  deterministic tie-breaking.
- Model inference contracts: function returns stable dataclass fields and
  database-backed service persists expected fields.
- Input validation: empty target keywords, blank job text, too-short text, very
  long text, inactive profile, and foreign records.
- Prediction output shape and type: score is `float`, label is `str`, evidence
  is `list[dict]`, reason codes are `list[str]`.
- Threshold behavior: 0.75, 0.50, 0.25, and below-threshold cases remain stable.
- Reason codes or explanations: generated for overlap, missing terms, low
  signal, and no overlap.
- Failure cases: invalid IDs, unauthenticated API calls, cross-user application,
  cross-user target profile, inactive target profile, blank keyword list.
- Database-backed workflows: idempotency, source-hash changes after text
  updates, and reuse for unchanged source.
- API or view integration: insight generation endpoint and application detail
  panel show the same persisted result.

## 9. Responsible AI Recommendations

- Add a model card that states Trackly provides retrieval-style job-fit signals,
  not hiring predictions, employability predictions, candidate ranking, or
  career advice.
- Add safe-use messaging near the insight UI: users should treat scores as a
  prompt for review, not as a decision rule.
- Add limitations:
  - TF-IDF rewards lexical overlap, not semantic equivalence.
  - Short job descriptions can create unreliable low scores.
  - Repeated keywords can inflate evidence.
  - Seniority, compensation, company culture, and visa requirements are not
    modeled.
  - The system may miss synonyms such as `backend` vs `server-side`.
- Add fairness discussion:
  - The feature compares job descriptions to user target profiles, not people.
  - It should not ingest protected attributes or candidate demographic data.
  - It should avoid suggesting that a user is a poor candidate based only on
    sparse text overlap.
- Add privacy guidance:
  - Job descriptions and notes may contain personal data.
  - Do not log raw job descriptions, notes, keywords, or explanations in
    production logs.
  - Keep demo data synthetic.
- Add calibration notes:
  - Explain how thresholds were chosen.
  - Report how often curated cases fall into expected score bands.
  - Review thresholds after evaluation cases grow.
- Add uncertainty handling:
  - Use reason code `LOW_TEXT_SIGNAL` for sparse inputs.
  - Show "needs more source text" rather than only "Low match" when appropriate.

## 10. Documentation Recommendations

### README

- Add a top "60-second technical review" block:
  - Product: job tracker with explainable role-fit NLP.
  - AI method: NLTK preprocessing, TF-IDF, cosine similarity, reason evidence.
  - Why AI adds value: prioritizes review and highlights missing target terms.
  - Run locally: `cp .env.example .env`, `make build`, `make up`,
    `make migrate`, `make seed`.
  - Verify: `make check`.
  - Demo account.
  - Links to model card, data card, evaluation report, and AI contract.
- Add Mermaid architecture and AI pipeline diagrams.
- Put screenshots closer to the top, with stable assets or fallback links.
- Add a concise limitations box so the project does not overclaim.

### Architecture Notes

- Update `docs/architecture.md` with the pipeline manifest and evaluation
  command once added.
- Mention that no trained artifact is loaded in v1.

### AI Pipeline Documentation

- Extend `docs/ai-nlp-contract.md` or add `docs/ai-pipeline.md` covering:
  - preprocessing rules
  - feature extraction
  - vectorizer settings
  - thresholds
  - persistence
  - source hashing
  - reason codes
  - input quality warnings

### Model Card

- Add `docs/model-card.md` with:
  - model/pipeline name
  - version
  - intended use
  - out-of-scope uses
  - inputs and outputs
  - metrics
  - limitations
  - responsible AI considerations
  - monitoring
  - version history

### Data Card

- Add `docs/data-card.md` with:
  - demo data source
  - evaluation fixture source
  - synthetic data assumptions
  - fields
  - sensitive data considerations
  - limitations
  - update process

### Deployment Notes

- Update `docs/deployment.md` after adding `.dockerignore`, Docker build CI,
  and sanitized AI logs.

### Known Limitations And Future Work

- Move AI-specific future work from the README into a focused section:
  - evaluation expansion
  - reason codes
  - optional embeddings
  - background processing if inference becomes slow
  - monitoring and alerting

## 11. Recruiter-Facing Improvements

A reviewer should understand the project within 60 seconds. Add these visible
signals:

- README opening summary with one sentence:
  "Trackly is a Django/PostgreSQL job tracker with an explainable NLP matching
  engine that compares job descriptions against target role profiles and stores
  auditable fit evidence."
- A "What to look at first" list:
  - `apps/insights/nlp/similarity.py`
  - `apps/insights/services.py`
  - `apps/insights/tests/test_tfidf_similarity.py`
  - `apps/insights/tests/api/test_insight_api.py`
  - `docs/ai-nlp-contract.md`
  - `docs/ai-evaluation.md`
- Architecture diagram showing Browser UI, DRF API, service layer, NLP
  pipeline, PostgreSQL, CI, and Render.
- AI pipeline diagram showing raw job/profile text to preprocessing to TF-IDF
  to cosine score to reason evidence to stored `JobInsight`.
- Example prediction flow:
  1. User creates application with job description.
  2. User creates target profile with keywords.
  3. User generates insight.
  4. App stores source hash, pipeline version, score, overlap, missing terms,
     weighted evidence, explanation, and reason codes.
- Badges for CI, coverage, Python, Django, Docker, PostgreSQL, and NLP
  evaluation.
- A short "Why this demonstrates AI engineering" section:
  - deterministic pipeline
  - reproducible evaluation
  - baseline comparison
  - explainability
  - persistence and versioning
  - tests and CI
  - responsible AI limitations
- Stable screenshots or demo GIFs. Avoid relying only on temporary attachment
  URLs.

## 12. Suggested GitHub Issues

Title:
Add Docker ignore rules for secure build context

Body:
Create `.dockerignore` so Docker builds do not send `.env`, `.venv`, `.git`,
coverage files, caches, `.DS_Store`, local static output, or generated artifacts
into the image build context. Add a small config test that verifies the
important exclusions.

Labels:
devops, security, docker

Priority:
P0

Title:
Add curated AI evaluation fixture and evaluation command

Body:
Create synthetic job/profile evaluation cases and an
`evaluate_insights` management command. Report ranking accuracy, threshold
behavior, baseline keyword-overlap comparison, and failure examples.

Labels:
ai, evaluation, testing

Priority:
P0

Title:
Add model card for `nltk-tfidf-cosine-v1`

Body:
Document intended use, non-goals, inputs, outputs, metrics, limitations,
responsible AI considerations, versioning, monitoring, and why no external
model artifact is loaded in v1.

Labels:
ai, documentation, responsible-ai

Priority:
P0

Title:
Add data card for demo and evaluation data

Body:
Document the synthetic demo and evaluation data, fields, assumptions, privacy
notes, limitations, and update process.

Labels:
ai, documentation, data

Priority:
P0

Title:
Fix slash-separated skill preprocessing

Body:
Update preprocessing so terms like `Python/Django`, `REST/API`, and
`React|TypeScript` are split into useful tokens instead of concatenated. Update
existing tests that currently expect `pythondjango`.

Labels:
ai, nlp, bug

Priority:
P0

Title:
Centralize insight pipeline configuration

Body:
Move pipeline version, vectorizer settings, score thresholds, term limits, and
approved presentation phrases into one shared module. Update services, models,
similarity code, docs, and tests to use that source of truth.

Labels:
ai, maintainability

Priority:
P0

Title:
Add structured reason codes and input quality warnings

Body:
Extend `JobInsight` output with reason codes and input quality warnings such as
`LOW_TEXT_SIGNAL`, `NO_SHARED_TERMS`, and `MISSING_CORE_TARGET_TERMS`. Expose
them in the API and browser UI with tests.

Labels:
ai, explainability, backend

Priority:
P1

Title:
Add sanitized AI inference logging

Body:
Log insight generation metadata without raw user text: pipeline version, source
hash, score label, token counts, created/reused state, duration, and user-safe
record IDs. Add tests that raw job descriptions and notes are not logged.

Labels:
ai, observability, security

Priority:
P1

Title:
Add README 60-second reviewer section

Body:
Add a concise section near the top of the README covering product purpose, AI
method, run command, demo account, architecture diagram, AI pipeline diagram,
evaluation summary, and limitations.

Labels:
documentation, recruiter-facing

Priority:
P1

Title:
Add dependency safety checks

Body:
Add Dependabot configuration and a CI vulnerability scan for Python
dependencies and GitHub Actions. Document dependency management strategy.

Labels:
security, dependencies, ci

Priority:
P1

Title:
Add Docker image build check to CI

Body:
After `.dockerignore` is added, build the Docker image in CI to catch missing
runtime dependencies and deployment drift before merge.

Labels:
ci, docker, deployment

Priority:
P1

Title:
Add API schema documentation

Body:
Generate or document the authenticated API schema for job applications, notes,
and insights. Include example insight generation request and response with
weighted evidence and reason codes.

Labels:
api, documentation

Priority:
P2

Title:
Add Playwright smoke tests for seeded demo flow

Body:
Add a small browser smoke test covering login, dashboard, application detail,
insight generation, and insight list rendering against deterministic demo data.

Labels:
testing, frontend, e2e

Priority:
P2

## 13. Final Roadmap

### Day 1: Make The AI Story Empirical And Safe

1. Add `.dockerignore`.
2. Fix slash-separated skill preprocessing and update tests.
3. Add pipeline manifest module and remove duplicated pipeline constants.
4. Create curated evaluation fixture with 20 to 40 synthetic cases.
5. Add evaluation helper and management command.
6. Generate first `docs/ai-evaluation.md` report.

Expected outcome: reviewer can see that the AI pipeline is reproducible,
tested, evaluated, and safely packaged.

### Day 2: Add Explainability, Responsible AI, And Observability

1. Add model card.
2. Add data card.
3. Add reason codes and input quality warnings.
4. Add sanitized insight-generation logging.
5. Extend API serializer and insight UI if new fields are added.
6. Add tests for reason codes, warnings, output shape, invalid inputs, and no
   raw-text logging.

Expected outcome: reviewer can see applied AI engineering maturity, not just
NLP experimentation.

### Day 3: Polish Recruiter Review And CI Evidence

1. Add README 60-second reviewer section.
2. Add architecture and AI pipeline diagrams.
3. Add evaluation summary and limitations near the README top.
4. Add Docker image build check to CI.
5. Add Dependabot and dependency vulnerability scan.
6. Run the full quality gate locally or in CI.
7. Update `docs/final-verification.md` with the new evaluation and Docker
   checks.

Expected outcome: the repository is easy to understand, easy to run, easy to
review, and clearly positioned for Graduate AI Engineer applications.

