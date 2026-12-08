# Trackly AI Engineering Portfolio Review

Review date: 2026-12-08  
Target: Graduate / junior AI Engineer  
Role specifications considered: FDM Agentic Engineering and Build Capability Graduate; Compare the Market AI Engineering Graduate.

## 1. Executive Summary

Trackly is a Django job-application tracker with a user-owned job matching feature built from NLTK preprocessing, scikit-learn TF-IDF, and cosine similarity. It demonstrates solid applied software engineering and a small, inspectable NLP inference path: a service boundary, persisted/versioned results, deterministic evidence terms, browser and API integration, and substantial tests. The documentation clearly says it does not call an LLM, train on user data, or claim hiring probability.

This is credible evidence of a practical, explainable NLP feature and production-minded web development. It is not yet evidence of LLM/agent construction, prompt/tool security, RAG with a knowledge store, or evaluation against labelled examples. Those are central to both supplied graduate role descriptions, so the portfolio fit is partial. The strongest next step is to evaluate the existing feature empirically, then clearly explain its limits and decisions. Do not add an agent or LLM merely to match keywords.

Before presenting the repository, fix the Docker build-context exposure risk: `Dockerfile` copies the entire context, `.env` exists locally, and there is no `.dockerignore`.

## 2. Project Context and Review Scope

README and `docs/architecture.md` describe a Django SaaS MVP for tracking applications, notes, pipeline status, and user-scoped dashboard metrics. `apps/insights/` compares job-side text to a user target-role profile and stores the resulting score and evidence. The deployment path uses Docker, PostgreSQL, GitHub Actions, Gunicorn/WhiteNoise, and a Render blueprint.

The AI/NLP contract (`docs/ai-nlp-contract.md`) describes a deterministic retrieval-style matcher. Inspection of `apps/insights/nlp/text_processing.py`, `similarity.py`, `services.py`, and `models.py` confirms preprocessing, TF-IDF/cosine scoring, explanation terms, persistence, source hashing, and pipeline versioning. No LLM provider, agent framework, model training, labelled evaluation dataset, or evaluation command was found in the reviewed app/docs/config. This is an observation about this repository, not a judgement that the product needs those components.

Scope included application source, tests, settings, dependency pins, README and architecture/AI docs, Docker/deployment configuration, and CI workflow. Generated/cache files and dependency directories were excluded. A local `.env` file is present; its contents were not opened or reproduced. No network or package installation was used.

Checks run:

- `PYTHONDONTWRITEBYTECODE=1 .venv/bin/python -m ruff check .` — passed.
- `PYTHONDONTWRITEBYTECODE=1 .venv/bin/python -m black . --check` — passed; 121 files unchanged.
- `PYTHONDONTWRITEBYTECODE=1 .venv/bin/python -m pytest -q -p no:cacheprovider apps/insights/tests/test_tfidf_similarity.py apps/insights/tests/test_text_processing.py` — passed; 35 tests.
- `PYTHONDONTWRITEBYTECODE=1 .venv/bin/python -c 'from apps.insights.nlp.text_processing import preprocess_tokens; print(preprocess_tokens("Python/Django APIs; React|TypeScript CI/CD C++ C# node.js scikit-learn"))'` — confirmed the current delimiter issue: slash/pipe terms concatenate, `CI/CD` loses the slash distinction, and some technical names (`C#`, `node.js`) are not preserved as expected.
- Full pytest/CI, PostgreSQL-backed integration suite, migration/deploy checks, and Docker image inspection were not run.

## 3. Current Strengths

- **Clear problem boundary:** README and AI contract describe job/profile matching and disclaimers against hiring prediction or replacing user judgement.
- **Simple, explainable inference:** `apps/insights/nlp/similarity.py` contains readable preprocessing-to-score logic and deterministic ranking; no external model/service dependency is required at runtime.
- **Useful operational contract:** `apps/insights/services.py` owns inference and persistence, checks ownership, hashes cleaned sources, and returns whether a result was created or reused.
- **Auditable output:** `apps/insights/models.py` stores pipeline version, source hash, cleaned text, score, labels, and weighted overlap/missing-term evidence.
- **Security-minded web boundaries:** user-owned data access and cross-user permission coverage exist in the jobs/insights selectors and tests; API defaults require authentication in `config/settings/base.py`.
- **Good general engineering evidence:** app separation, PostgreSQL-backed target architecture, production settings, CI, Docker, deployment docs, and a demo workflow are documented. There are focused NLP, service, API, permissions, and model tests.
- **Preserve the restraint:** the deterministic matcher is proportionate to an MVP and easier to inspect than an unneeded agent. Retain this baseline even if later experiments are added.

## 4. Readiness Assessment

| Area | Status | Evidence |
|---|---|---|
| Product framing and scope | Demonstrated | README and `docs/ai-nlp-contract.md` state purpose and non-goals. |
| Python/web engineering | Demonstrated | Modular Django apps, services/selectors, REST API, forms, migrations, and tests. |
| Version control and delivery | Demonstrated | GitHub Actions workflow, Docker Compose, deployment blueprint, and runbooks. Actual squad collaboration cannot be inferred from files. |
| Security and ownership | Partially demonstrated | Authenticated API defaults and ownership checks/tests exist; Docker build-context hygiene needs correction and privacy/retention policy is not explicit. |
| AI feature integration | Demonstrated | The deterministic NLP pipeline is called through application services and browser/API workflows. |
| LLM/agent building | Missing | No LLM calls, prompt contracts, tools, agent orchestration, or MCP integration found. |
| Retrieval/RAG | Partially demonstrated | TF-IDF compares two supplied texts; this is not corpus retrieval or RAG. |
| Evaluation before/after build | Missing | Tests cover expected behavior and determinism; no labelled benchmark, baseline comparison, or evaluation report found. |
| AI observability and cost | Partially demonstrated | Version and source hash persist; no AI-specific latency/outcome telemetry or model cost accounting is applicable to current local inference. |
| Responsible AI and safe use | Partially demonstrated | Non-goals and explainable terms are documented; no empirical error/bias analysis, uncertainty guidance, or explicit data retention policy found. |
| ML training lifecycle | Not applicable | The current approach is per-request TF-IDF inference and does not train a model. |
| Agent prompt-injection testing / human approval | Not applicable | No LLM or agent with tools exists. These become relevant only if one is introduced. |
| AI coding assistant use | Missing evidence | The repository cannot establish whether coding agents are used; do not claim this without a demonstrable, truthful account outside the code artifact. |

## 5. Highest-Impact Improvements

### P0 — Exclude local secrets and development artefacts from Docker context

- **Evidence:** `Dockerfile` ends with `COPY . /app`; no `.dockerignore` was found; a local `.env` exists and `.gitignore` excludes it from Git, not from Docker build context.
- **Impact:** A local build can copy `.env`, `.git`, virtual environments, caches, and other local material into an image. If `.env` contains credentials, those can be exposed to anyone who can access the image.
- **Change:** Add proposed `.dockerignore` entries for `.env`, `.env.*` while allowing `.env.example`, `.git`, `.venv`, Python/test caches, coverage output, and local databases. Review build-context contents without printing secret values.
- **Verify:** Build the image and inspect its filesystem/layers to confirm no `.env` or `.git` is present; confirm the app still builds and starts using environment-provided configuration.
- **Effort:** Small.

### P1 — Correct technical skill token boundaries

- **Evidence:** `apps/insights/nlp/text_processing.py` strips unsupported punctuation after tokenization. A direct check of the current implementation produced `pythondjango` for `Python/Django` and `reacttypescript` for `React|TypeScript`; `CI/CD` also collapses to `cicd`. Existing preprocessing tests cover some technical terms but not these separators.
- **Impact:** Common skill-list formatting changes feature terms and can reduce matching quality or make displayed evidence misleading. This is a concrete behavior issue, not just a missing portfolio feature.
- **Change:** Normalize separators such as slash, pipe, and punctuation between adjacent terms before token normalization, while preserving meaningful tokens such as `C++`, `C#`, `Node.js`, and `scikit-learn`. Add tests before changing current behavior.
- **Verify:** Expand `apps/insights/tests/test_text_processing.py` with separator and technical-token cases; confirm both normalized terms and insight evidence are useful.
- **Effort:** Small.

### P1 — Add a small, reproducible evaluation for the current matcher

- **Evidence:** `apps/insights/nlp/similarity.py` sets score labels using fixed cosine thresholds; tests under `apps/insights/tests/` assert algorithm behavior, but no labelled cases, baseline metric, or evaluation report was found.
- **Impact:** The repository cannot yet substantiate that scores/rankings correspond to useful job-fit judgements. This is a major gap against both job specifications’ emphasis on defining measures and evaluating AI before/after changes.
- **Change:** Add a small, documented, reviewed synthetic benchmark with expected pairwise ordering or match bands, an intentionally simple keyword-overlap baseline, and a script that reports results and representative errors. Keep labels explicitly heuristic; do not describe them as calibrated probabilities.
- **Verify:** Run the evaluator from a clean setup; assert deterministic output and test the known edge cases; document how cases were created and what the metric does not establish.
- **Effort:** Medium.

### P1 — Document model purpose, data provenance, uncertainty, privacy, and failures

- **Evidence:** `apps/insights/models.py` persists cleaned job and target text and explanation output. `docs/ai-nlp-contract.md` documents non-goals, but does not state retention/deletion behavior, language assumptions, minimum useful input, likely failure cases, or the user's safe interpretation of the score. The demo seed is described as deterministic showcase data; the repository does not clearly identify its provenance as synthetic or otherwise.
- **Impact:** Job descriptions and notes may contain personal or confidential information. A numeric similarity label can look more authoritative than its heuristic basis supports.
- **Change:** Add a concise proposed model card for `nltk-tfidf-cosine-v1` and a data card for demo/evaluation data provenance, fields, assumptions, privacy, and limitations. State only verified retention/deletion behavior; include examples where lexical similarity misleads and advise treating missing terms as review prompts. Avoid collecting extra personal data for evaluation.
- **Verify:** Review each statement against persistence/deletion behavior and seed/evaluation sources; ensure evaluation examples are synthetic or otherwise appropriately sourced and documented.
- **Effort:** Small.

### P1 — Make the AI engineering story and role gap legible at a glance

- **Evidence:** README is detailed and already points to the demo and AI contract, but its top-level story emphasizes a SaaS MVP; the key distinction between deterministic NLP and LLM/agent work is mainly in the contract and roadmap material.
- **Impact:** A recruiter for the supplied AI graduate roles may mistake the feature for an LLM product or fail to see what engineering judgement it demonstrates. Conversely, overstating it would undermine credibility.
- **Change:** Add a short README panel with input → processing → output, one real example, evaluation status/link when available, explicit “no LLM/agent” wording, and limitations. Explain why a deterministic baseline was selected and what evidence would justify a more complex approach.
- **Verify:** Ask a technical reader to identify the feature, its limitations, and whether it uses an LLM after a brief README scan; ensure screenshots and claims match the current UI.
- **Effort:** Small.

### P2 — Make preprocessing and pipeline configuration easier to evolve safely

- **Evidence:** `apps/insights/nlp/similarity.py` defines the string `PIPELINE_VERSION`, while `apps/insights/services.py` uses the `JobInsight.PipelineVersion` model enum; thresholds, vectorizer settings, limits, and approved phrases are also defined in the similarity module. There is no evaluation/test manifest enforcing all of these as one versioned contract.
- **Impact:** A behavior change could ship without a clear version bump or leave the documented/model/service versions out of sync, weakening reproducibility of persisted insights. This is a maintainability risk rather than a current correctness failure.
- **Change:** After adding evaluation, create a focused pipeline configuration/manifest for versioned constants and make model/service/scorer/tests consume or validate that single source. Avoid building a generic framework.
- **Verify:** Add contract tests for version, thresholds, vectorizer settings, term limits, and phrase policy; ensure changed behavior has an explicit versioning decision.
- **Effort:** Small to Medium.

### P2 — Add structured failure signals for weak input

- **Evidence:** `apps/insights/nlp/similarity.py` returns a zero score and generic “Low match” result when either processed input is empty. There is no explicit signal that the input was insufficient.
- **Impact:** A user or downstream client may read missing/weak source text as a meaningful poor match.
- **Change:** After evaluating representative sparse inputs, return a stable input-quality reason such as `LOW_TEXT_SIGNAL` for empty or insufficient text. Preserve API compatibility intentionally.
- **Verify:** Add tests that weak input produces a stable signal while normal low similarity remains distinguishable and ownership/idempotency behavior is unchanged.
- **Effort:** Small to Medium.

### P2 — Add privacy-safe inference metadata and bounded input policy

- **Evidence:** Production logging is configured in `config/settings/production.py`, but `apps/insights/services.py` does not log inference duration, pipeline version, or created/reused outcome. `JobApplication.job_description` is a free-form `TextField`; there is no explicit inference input-size policy. Raw source text should not be added to logs.
- **Impact:** If synchronous inference becomes slow or inputs unexpectedly large, maintainers have little operational evidence to diagnose it. A documented size bound also makes resource behavior easier to reason about.
- **Change:** First measure representative input sizes and inference duration. If useful, add a conservative validation limit and structured metadata logs (version, duration, outcome, safe record identifiers) without job text, notes, keywords, or generated explanation. Keep telemetry proportionate to the current local pipeline.
- **Verify:** Test limit behavior and capture logs in tests to ensure raw user text is absent; verify ordinary input remains synchronous and idempotent.
- **Effort:** Medium.

## 6. AI/ML Lifecycle Review

- **Data and preprocessing:** Text comes from job title, company, description, notes, target title/description/keywords (`apps/insights/services.py`). NLTK tokenisation/lemmatisation and a deterministic fallback live in `apps/insights/nlp/text_processing.py`. Input language, source provenance, size limits, and retention policy are not evident in the reviewed contract.
- **Training:** Not applicable; there is no fitted persistent model or training dataset. `TfidfVectorizer.fit_transform` is run on each job/profile pair (`apps/insights/nlp/similarity.py`).
- **Inference and artefacts:** Inference is local and deterministic; results persist with version/hash and term evidence (`apps/insights/models.py`). No model artefact packaging or external service contract applies.
- **Evaluation and error analysis:** No benchmark or measured quality evidence found. This is the most relevant lifecycle gap; use a small labelled synthetic set and baseline before considering more complex representations.
- **Explainability and uncertainty:** Terms and weights are inspectable and the score is labelled, which is a useful strength. However, the thresholds are heuristic, not calibrated, and term overlap can miss synonyms, context, seniority, and negation. Add examples and interpretation guidance.
- **Privacy and monitoring:** The service persists cleaned source text. No AI-specific structured telemetry or retention statement was identified. Since there is no external model call, per-call token cost is not applicable; runtime latency and stored text exposure still matter.
- **Fairness:** A fairness assessment of candidate selection is not indicated because the feature compares job text to a user-authored profile and makes no hiring decision. Still, review whether language/keyword choices disadvantage users with atypical phrasing before broadening the product’s claims.

## 7. Testing and Verification

Existing relevant tests include `apps/insights/tests/test_tfidf_similarity.py`, `test_text_processing.py`, `test_services.py`, `test_insight_generation.py`, `test_models.py`, API tests under `apps/insights/tests/api/`, and permission tests. The focused NLP tests, Ruff, and Black commands and outcomes are recorded in Section 2.

Recommended additions:

- Proposed `apps/insights/tests/test_evaluation.py`: metric calculations, stable ordering, threshold boundaries, and known failure cases for a curated benchmark.
- Proposed `apps/insights/tests/fixtures/insight_cases.json`: small synthetic examples with expected relative ordering and rationale, not subjective “ground truth” presented as universal.
- Proposed `apps/insights/tests/test_input_quality.py`: empty, short, noisy, and out-of-assumption text signals if structured quality reasons are implemented.
- Proposed Docker build verification: check final image contents for ignored local state and exercise startup with injected environment configuration.
- Proposed `apps/insights/tests/test_pipeline_manifest.py`: assert version/configuration contracts if constants are centralized.
- Proposed `config/tests/test_dockerignore.py`: assert essential exclusions, alongside an actual image-content check; a text-only ignore-file test cannot prove image contents.
- Proposed CI workflow checks: build the Docker image after build-context exclusions are in place, and add a dependency vulnerability scan. These are separate from the focused unit-test commands run for this review.
- Proposed Playwright smoke coverage: login and one seeded application-to-insight path. The repository pins Playwright and installs Chromium in the Docker image, but its CI workflow does not currently run browser tests; sprint shell runbooks contain manual/scripted browser verification rather than a maintained CI smoke suite.
- Proposed API schema output or maintained schema document: the API contract exists at `docs/api-contract.md`, but no generated OpenAPI/schema artifact or schema endpoint was found. This is useful for reviewer clarity and integration, but lower priority than evaluation and the concrete tokenization issue.

Recommended full project verification before release: `make check` or the documented CI workflow with PostgreSQL available. That complete check was not run for this review.

## 8. Portfolio and Recruiter Presentation

- Keep the existing screenshot/demo workflow and put the short AI pipeline explanation beside the top-level project summary.
- Show one carefully chosen example with input profile, job excerpt, resulting terms/score, and a note about why the score is not a probability.
- Link the contract, evaluation report (after one exists), setup instructions, and demo in a compact “review this project” section.
- Replace or supplement README-only hosted screenshots with stable repository assets or fallback links so a reviewer can still understand the UI if hosted media is unavailable. Current screenshot references use GitHub user-attachment URLs.
- State plainly that this is deterministic NLP rather than an LLM/agent build. The repository can demonstrate programming, API integration, testing, documentation, versioning, and judgement about scope; it cannot demonstrate coding-assistant usage or team delivery by itself.
- Keep existing API contract docs as the source for current routes; consider publishing a generated schema only if API use by another client is an intended product/reviewer workflow.
- Do not add a badge claiming agentic AI, RAG, or production AI evaluation until those capabilities exist and are evidenced.

## 9. Recommended Roadmap

1. **Close the P0 image-context risk.** Add `.dockerignore`; verify the image excludes local secrets and developer state.
2. **Fix the demonstrated token-boundary bug.** Separate slash- and pipe-delimited skills while preserving technical terms, then add regression coverage.
3. **Build evaluation before changing the algorithm.** Create synthetic reviewed cases, a keyword baseline, reproducible ranking/threshold metrics, and error examples. Use results to decide whether TF-IDF meets the MVP purpose.
4. **Document accountable use and data provenance.** Add model/data cards grounded in actual code and demo/evaluation sources, then document score limits, privacy, and failure cases.
5. **Consolidate the pipeline contract and input signals.** Centralize version/config after evaluation; add reason codes and limits only where cases support them.
6. **Strengthen delivery evidence.** Add Docker image build and dependency scanning to CI; add a focused browser smoke path if the seeded flow is expected to be a maintained demo.
7. **Improve portfolio presentation and API handoff.** Bring the pipeline, example, limitations, evaluation evidence, and API contract/schema into an easy review path.
8. **Consider an LLM/agent experiment only against a defined gap.** If lexical comparison cannot solve a specific user problem, prototype it separately with a named owner, least-privilege tools, human approval for consequential actions, adversarial tests, cost/latency measures, and an evaluation gate. Otherwise preserve the simpler matcher.

## 10. Draft GitHub Issues

```csv
Title,Body,Labels,Milestone
"Exclude local secrets and development files from Docker image","Add a .dockerignore that excludes .env files, Git metadata, virtual environments, caches, coverage files, and local databases while retaining .env.example. Build and inspect the image to confirm sensitive local files are absent.","security;docker;P0","Portfolio safety"
"Fix slash- and pipe-separated technical skill preprocessing","Normalize separators so Python/Django and React|TypeScript produce separate useful terms while preserving C++, C#, Node.js, and scikit-learn. Update preprocessing regression tests and verify matching evidence.","bug;nlp;testing;P1","AI evidence"
"Evaluate the job matching pipeline against a reviewed baseline","Add a small synthetic benchmark, a simple keyword-overlap baseline, deterministic metrics, and representative error cases for the existing TF-IDF matcher. Document assumptions and avoid treating score labels as calibrated probabilities.","ai;evaluation;testing;P1","AI evidence"
"Add a model card for the deterministic insight pipeline","Document nltk-tfidf-cosine-v1 intended use, inputs/outputs, heuristic score interpretation, limitations, versioning, and monitoring assumptions. State that v1 has no trained model artifact and does not predict hiring outcomes.","ai;documentation;responsible-ai;P1","AI governance"
"Document demo and evaluation data provenance","Record the source and synthetic or non-synthetic status of seeded demo and evaluation cases, fields, assumptions, privacy implications, limitations, and update process. Keep evaluation data appropriately sourced and free of real personal data unless explicitly justified.","data;documentation;privacy;P1","AI governance"
"Document privacy and limitations of stored job matching inputs","Document which job/profile text is stored, retention/deletion behavior, supported input assumptions, common lexical matching failures, and safe interpretation of heuristic scores. Verify statements against application behavior.","ai;privacy;documentation;P1","AI evidence"
"Clarify Trackly's deterministic NLP feature in the README","Add a concise input-to-output explanation, a representative result, explicit no-LLM/agent wording, and links to limitations and evaluation evidence. Keep claims aligned with the implemented feature.","documentation;portfolio;P1","Portfolio presentation"
"Add Docker image build validation to CI","After adding .dockerignore, build the project image in CI and verify that the resulting image starts with environment-provided settings. Keep the workflow non-deploying.","ci;docker;deployment;P1","Delivery confidence"
"Centralize insight pipeline configuration and identify weak input","Use one source of truth for pipeline version, thresholds, vectorizer settings, term limits, and approved phrases. After evaluation, add a stable reason for empty or insufficient input and cover the contract with tests.","ai;maintainability;testing;P2","AI evidence"
"Add privacy-safe insight generation telemetry and input bounds","Measure current input sizes and latency, then add a justified size limit and structured inference metadata if needed. Never log raw job text, notes, keywords, or explanations; add tests for bounds and log redaction.","ai;observability;security;P2","Operational readiness"
"Add Python and GitHub Actions dependency vulnerability checks","Add Dependabot configuration and a CI vulnerability scan for pinned Python dependencies and GitHub Actions. Document how findings are triaged; do not claim the current dependency set is vulnerable without scan evidence.","security;dependencies;ci;P2","Delivery confidence"
"Add a maintained Playwright demo smoke test","Use the existing Playwright setup to automate login and a seeded application-to-insight browser flow. Keep the test deterministic and run it in a documented local or CI path.","testing;browser;e2e;P2","Delivery confidence"
"Publish a machine-readable API schema","Expose or generate an OpenAPI schema for the authenticated job and insight endpoints, including example insight request/response and ownership/auth behavior. Keep docs/api-contract.md aligned with the schema.","api;documentation;P2","Portfolio presentation"
"Keep portfolio screenshots available to repository reviewers","Store or link to stable UI screenshots and retain fallback text links for the README's current GitHub user-attachment media. Confirm links render in a fresh browser without a signed-in GitHub session.","documentation;portfolio;P2","Portfolio presentation"
```
