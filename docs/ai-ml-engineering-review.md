# Trackly AI Engineering Portfolio Review

Review date: 2026-12-09

Target: Graduate / junior AI Engineer  
Role specifications considered: FDM Agentic Engineering and Build Capability Graduate; Compare the Market AI Engineering Graduate.

## 1. Executive Summary

Trackly is a Django job-application tracker with a user-owned job matching feature built from NLTK preprocessing, scikit-learn TF-IDF, and cosine similarity. It demonstrates solid applied software engineering and a small, inspectable NLP inference path: a service boundary, persisted/versioned results, deterministic evidence terms, browser and API integration, and substantial tests. The documentation clearly says it does not call an LLM, train on user data, or claim hiring probability.

This is credible evidence of a practical, explainable NLP feature and production-minded web development. It is not yet evidence of LLM/agent construction, prompt/tool security, RAG with a knowledge store, or evaluation against labelled examples. Those are central to both supplied graduate role descriptions, so the portfolio fit is partial. The strongest engineering next steps are to repair preprocessing, narrow and evaluate the matching signal, then clearly explain its limits. For product value, prioritize next-action dates and in-app follow-up reminders as the next feature after the high-priority safety and inference safeguards. The review also found a production-risky demo seeder, an unbounded/N+1-prone application API list, and a root-running container. Do not add an agent or LLM merely to match keywords.

Before presenting the repository, fix the Docker build-context exposure risk: `Dockerfile` copies the entire context, `.env` exists locally, and there is no `.dockerignore`.

## 2. Project Context and Review Scope

README and `docs/architecture.md` describe a Django SaaS MVP for tracking applications, notes, pipeline status, and user-scoped dashboard metrics. `apps/insights/` compares job-side text to a user target-role profile and stores the resulting score and evidence. The deployment path uses Docker, PostgreSQL, GitHub Actions, Gunicorn/WhiteNoise, and a Render blueprint.

The AI/NLP contract (`docs/ai-nlp-contract.md`) describes a deterministic retrieval-style matcher. Inspection of `apps/insights/nlp/text_processing.py`, `similarity.py`, `services.py`, and `models.py` confirms preprocessing, TF-IDF/cosine scoring, explanation terms, persistence, source hashing, and pipeline versioning. No LLM provider, agent framework, model training, labelled evaluation dataset, or evaluation command was found in the reviewed app/docs/config. This is an observation about this repository, not a judgement that the product needs those components.

Scope included application source, tests, settings, dependency pins, README and architecture/AI docs, Docker/deployment configuration, and CI workflow. Generated/cache files and dependency directories were excluded. A local `.env` file is present; its contents were not opened or reproduced. No network or package installation was used.

This review remains static. For the 2026-12-09 update, repository files and documentation were cross-checked only; no app run, test suite, lint, migration check, Docker build, or network access was used. The commands below record validation from the earlier review and were not rerun for this update.

A second product/engineering review was cross-checked against the current implementation. Repeated recommendations were folded into existing items; provider-specific free-tier and latency claims were not treated as verified architecture guidance.

Checks run:

- `PYTHONDONTWRITEBYTECODE=1 .venv/bin/python -m ruff check .` — passed.
- `PYTHONDONTWRITEBYTECODE=1 .venv/bin/python -m black . --check` — passed; 121 files unchanged.
- `PYTHONDONTWRITEBYTECODE=1 .venv/bin/python -m pytest -q -p no:cacheprovider apps/insights/tests/test_tfidf_similarity.py apps/insights/tests/test_text_processing.py` — passed; 35 tests.
- `PYTHONDONTWRITEBYTECODE=1 .venv/bin/python -c 'from apps.insights.nlp.text_processing import preprocess_tokens; print(preprocess_tokens("Python/Django APIs; React|TypeScript CI/CD C++ C# node.js scikit-learn"))'` — confirmed the current delimiter issue: slash/pipe terms concatenate, `CI/CD` loses the slash distinction, and some technical names (`C#`, `node.js`) are not preserved as expected.
- Full pytest/CI, PostgreSQL-backed integration suite, migration/deploy checks, and Docker image inspection were not run.

## 3. Current Strengths

- **Clear problem boundary:** README and AI contract describe job/profile matching and disclaimers against hiring prediction or replacing user judgement.
- **Simple, explainable inference:** `apps/insights/nlp/similarity.py` contains readable preprocessing-to-score logic and deterministic ranking; no external model/service dependency is required at runtime.
- **Useful operational contract:** `apps/insights/services.py` owns inference and persistence, checks ownership, hashes cleaned sources, and returns whether a result was created or reused. This prevents duplicate persisted results, but the current service still runs preprocessing and TF-IDF before discovering a reusable record; the separate cache-efficiency issue covers that gap.
- **NLP runtime data handling:** `Dockerfile` sets `NLTK_DATA` and downloads required corpora during image build; `text_processing.py` raises an actionable missing-data error, and tests cover that contract. No separate NLTK-download issue is needed.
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
| Demo safety | Missing | `seed_demo_data` can create a fixed-credential superuser, prints demo credentials, and has no local/test-only guard; it also removes stale seeded records. |
| API scale and request bounds | Partially demonstrated | Querysets are user-scoped, but the nested application list has no related-object prefetch, pagination, or configured throttles; job description and notes are `TextField`s. |
| Frontend interaction | Partially demonstrated | HTMX is loaded in `templates/base.html` and documented in the design system, but no `hx-*` attributes were found in templates; current flows do not use HTMX interactions. |
| Container runtime hardening | Partially demonstrated | Docker image exists and CI checks app/deployment settings, but image is not built in CI and Dockerfile has no non-root `USER`. |
| AI feature integration | Demonstrated | The deterministic NLP pipeline is called through application services and browser/API workflows; current inputs include company and application-level private notes. |
| LLM/agent building | Missing | No LLM calls, prompt contracts, tools, agent orchestration, or MCP integration found. |
| Retrieval/RAG | Partially demonstrated | TF-IDF compares two supplied texts; this is not corpus retrieval or RAG. |
| Evaluation before/after build | Missing | Tests cover expected behavior and determinism; no labelled benchmark, baseline comparison, or evaluation report found. Pair-specific TF-IDF scores are sorted and bucketed across stored jobs without validation that they are comparable. |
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

### P0 — Make demo seeding fail safely outside local/test environments

- **Evidence:** `apps/jobs/management/commands/seed_demo_data.py` hardcodes a demo admin with `is_staff=True` and `is_superuser=True`, assigns a deterministic password, prints all demo credentials, and has no environment guard. Its handler upserts those accounts and deletes stale seeded records.
- **Impact:** Running the command against a production database can create a predictable privileged account and mutate demo data. The README warning alone does not prevent an accidental invocation.
- **Change:** Refuse to run outside local/test settings unless an explicit, loud override is supplied; do not create a production-capable demo superuser or print credentials outside local/test. Keep destructive stale-record cleanup clearly guarded too.
- **Verify:** Add management-command tests proving production settings refuse by default, an override is explicit, and no privileged demo account or credentials are emitted in the protected path.
- **Effort:** Small to Medium.

### P1 — Correct technical skill token boundaries

- **Evidence:** In `apps/insights/nlp/text_processing.py`, `lemmatise_token()` takes the shortest string from WordNet outputs, fallback rules, and the original. This can prefer a crude fallback (`business` → `busines`, `making` → `mak`) over a valid lemma. The same module strips unsupported punctuation after tokenization; a direct check confirmed `Python/Django` → `pythondjango`, `React|TypeScript` → `reacttypescript`, and `CI/CD` → `cicd`.
- **Impact:** Damaged or concatenated tokens feed TF-IDF scores and explanations, undermining the matching signal even when the UI is deterministic.
- **Change:** Use WordNet lemmatization when its data is available and invoke fallback rules only when WordNet raises `LookupError`; preserve the original token when uncertain. Normalize separators between adjacent terms while retaining meaningful technical forms (`C++`, `C#`, `Node.js`, `scikit-learn`). Do not choose a lemma solely because it is shortest.
- **Verify:** Expand `apps/insights/tests/test_text_processing.py` with singular `s` endings (`business`, `analysis`), inflected verbs (`making`, `testing`), slash/pipe examples, acronym/technical-token preservation, and Unicode inputs. Document supported language assumptions rather than implying multilingual support.
- **Effort:** Small.

### P1 — Add a small, reproducible evaluation for the current matcher

- **Evidence:** `apps/insights/nlp/similarity.py` fits `TfidfVectorizer` separately on each job/profile pair and applies fixed thresholds. `apps/insights/selectors.py` sorts and summarizes saved scores across different jobs/profiles. No labelled cases, baseline metric, or threshold validation against human judgments was found.
- **Impact:** Pair-dependent vocabulary affects scores, so cross-job ordering and score buckets are not established as comparable. Current “match” labels may imply stronger fit evidence than has been measured.
- **Change:** Add a small, documented benchmark with within-profile pairwise ranking checks, baseline keyword overlap, threshold/error analysis, and explicit uncertainty. Include boilerplate-heavy and short descriptions, acronyms, Unicode, and changed preprocessing versions. Use synthetic cases by default; use user-labeled examples only when voluntarily supplied with clear consent and safe handling. Until evaluation supports stronger claims, present results as lexical overlap evidence rather than calibrated fit scores. Consider embeddings only if reviewed failures show a meaningful synonym/context gap, and compare them against this baseline rather than adding pgvector or semantic scores by default.
- **Verify:** Run the evaluator from a clean setup; assert deterministic output and test representative false positives/negatives; document case provenance and what the metrics do not establish.
- **Effort:** Medium.

### P1 — Narrow and clarify the text sources used for matching

- **Evidence:** `apps/insights/services.py::build_job_source_text()` combines title, company, job description, and `JobApplication.notes`. `JobApplication` also has separate related `ApplicationNote` timeline records, which are not used by insight generation; the demo seeder stores similar note text in both paths.
- **Impact:** Company names and private application notes can influence lexical similarity even though they are not role requirements. The two note paths also make it unclear to users which notes affect results.
- **Change:** Use job title and description as the default match inputs; only include other sources through an explicit, user-understood option if evaluation supports them. Document the distinction between application-level notes and timeline notes, and identify which inputs are hashed/persisted.
- **Verify:** Add source-contract tests proving the selected fields affect the result and excluded fields do not; test hash/idempotency behavior when a non-input field changes.
- **Effort:** Small to Medium.

### P1 — Optimize and paginate the job application API list

- **Evidence:** `apps/jobs/api/serializers.py::JobApplicationSerializer` emits `owner.email` and nested `application_notes`; `apps/jobs/api/views.py::JobApplicationListCreateAPIView.get_queryset()` returns `application_queryset_for_user()`, which filters by owner but does not `select_related()` or `prefetch_related()`. No pagination configuration was found.
- **Impact:** Listing many applications can issue repeated owner/note queries and return an unbounded response. The endpoint is authenticated and user-scoped, but those controls do not bound response size or query count.
- **Change:** Add `select_related("owner")`, `prefetch_related("application_notes")`, and pagination. Keep ownership filtering intact.
- **Verify:** Add query-count and pagination contract tests; verify users still only see their own records.
- **Effort:** Medium.

### P1 — Bound and rate-limit synchronous insight generation

- **Evidence:** Job descriptions, profile descriptions, and notes are free-form text fields without clear length limits. Browser and API insight-generation views call the service synchronously and have no endpoint-specific throttling. Empty processed text currently returns a zero score labeled “Low match.”
- **Impact:** Very large or repeated requests can consume CPU, while missing or insufficient text can appear to be a meaningful negative match.
- **Change:** Set sensible input limits across forms and API serializers, add rate limits to insight-generation entry points, and show an “Add a job description to compare” or equivalent insufficient-input state instead of a low score when there is not enough text. Keep the lightweight deterministic path synchronous while it meets measured latency targets; move batch or external-model work to a bounded background queue only if measured latency and product needs justify it.
- **Verify:** Test maximum lengths and rate limits at each entry point; verify empty/short inputs return the insufficient-input state and ordinary low-overlap inputs remain distinguishable.
- **Effort:** Medium.

### P1 — Add next-action dates and in-app follow-up reminders

- **Evidence:** `JobApplication` has workflow status and applied date but no next-action or due-date field. `apps/dashboard/services.py` counts screening applications as “follow-ups,” while landing-page copy describes deadlines and visible next actions. The dashboard therefore cannot show a user's actual due or overdue follow-ups.
- **Impact:** Users can record status and notes, but Trackly cannot help them decide what to do next or keep a follow-up from slipping.
- **Change:** Add an optional next action and due date per application; show upcoming and overdue items on the dashboard and in an in-app reminder surface. Let users update, complete, or clear an action. Start with in-app reminders; consider email only as an explicit opt-in after the workflow is validated.
- **Verify:** Test date validation, due/overdue filtering, ownership, completion/clearing, and dashboard empty/upcoming states. Keep dates consistent with the user's configured/local date behavior.
- **Effort:** Medium.

### P1 — Run the production container as a non-root user and build it in CI

- **Evidence:** `Dockerfile` has no `USER` directive, so Gunicorn runs as root by default. `.github/workflows/ci.yml` runs Python checks and tests but does not build the Docker image.
- **Impact:** A process compromise has unnecessarily broad container privileges, and the deployment artifact is not checked by the main CI workflow.
- **Change:** Create an unprivileged runtime user and grant only required file access. Add a Docker build check after `.dockerignore` is in place.
- **Verify:** Build the image in CI, assert the runtime UID is non-zero, and start the app with injected configuration.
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

### P2 — Skip TF-IDF scoring when an unchanged insight already exists

- **Evidence:** `apps/insights/services.py::generate_job_insight()` calls `analyse_text_similarity()` before `JobInsight.objects.update_or_create()`, so repeated requests for unchanged inputs still preprocess and fit the vectorizer before reuse is discovered.
- **Impact:** Idempotent persistence avoids duplicate records but currently does not avoid repeated inference work.
- **Change:** Normalize the job/profile inputs once, compute the source hash, and return a matching stored insight before vectorization when one exists. Keep the pipeline-version check in the cache key.
- **Verify:** Add a service test proving the scorer is not called on a cache hit and that changed text or pipeline version still triggers fresh analysis.
- **Effort:** Medium.

### P2 — Prototype source-grounded requirement extraction with user correction

- **Evidence:** Trackly currently compares raw job text and target-profile text using TF-IDF; it does not extract must-have/nice-to-have requirements or cite source passages.
- **Impact:** A user-authored, corrected requirements list could make comparison more specific and easier to audit than whole-document lexical overlap.
- **Change:** Prototype extraction that proposes requirement type and short source quote, lets the user edit/accept it, and keeps extracted items out of scoring until confirmed. Start with the simplest suitable approach; any external provider call must be clearly disclosed and user-approved.
- **Verify:** Evaluate extraction against reviewed examples for coverage, incorrect classifications, and quote fidelity; test that edits are respected and unconfirmed output does not change scores.
- **Effort:** Medium.

### P2 — Guide new users to their first application comparison

- **Evidence:** The dashboard empty state already tells users to create a target profile, open an application, and generate an insight, but it does not present a state-aware sequence of direct next steps.
- **Impact:** New users may have to move between sections and infer which step is missing before they see Trackly's first useful result.
- **Change:** Build on the existing empty state with a compact, state-aware path through target profile creation, adding one application, and generating the first comparison. Derive completed steps from existing records; keep navigation flexible and avoid a forced multi-page wizard.
- **Verify:** Test each step for a new account and partially completed accounts, ensure each action opens the correct form or comparison, and confirm users can leave and resume without losing data.
- **Effort:** Small to Medium.

### P2 — Import a CV to draft a target-role profile

- **Evidence:** `TargetRoleProfileForm` requires users to enter a title, description, and keywords manually. The model supports multiple profiles, but no CV/document import flow was found.
- **Impact:** Profile setup adds friction before a new user can see a first comparison, especially when their existing CV already contains the relevant experience.
- **Change:** Let a user optionally upload a PDF or DOCX and create an editable target-profile draft from its text. Validate file type and size, handle malformed files safely, delete temporary uploads promptly, and do not send CV content to an external provider without explicit disclosure and approval.
- **Verify:** Test allowed/rejected file types, size limits, parse failures, ownership, temporary-file cleanup, user edits before saving, and provider consent if external extraction is later added.
- **Effort:** Medium.

### P2 — Capture job postings from pasted text with user review

- **Evidence:** `JobApplicationForm` accepts title, company, source URL, and description as separate manual fields; no posting parser or capture workflow was found.
- **Impact:** Manually transferring role details adds friction and can leave descriptions incomplete, which also weakens later comparison.
- **Change:** Let users paste a posting and save its source URL. Propose a title, company, and description for review and editing before saving. Keep extraction assistive and use only supplied text; do not fetch job-board pages or build broad scraping in this feature.
- **Verify:** Cover varied and incomplete posting formats, user edits, missing fields, URL validation, and that no record is saved until the user confirms it.
- **Effort:** Medium.

### P2 — Add bounded bulk capture for saved roles

- **Evidence:** The current form creates one `JobApplication` at a time, and insight generation is invoked for one application/profile pair. No bulk capture or triage flow was found.
- **Impact:** Users tracking many roles still repeat the same entry steps and cannot prepare a small review queue efficiently.
- **Change:** Allow a bounded batch of pasted job descriptions or source URLs to be reviewed and saved in the Saved stage. Keep field extraction user-confirmed. Only rank applications against one profile if the matcher evaluation supports cross-job score comparisons; otherwise show per-role evidence without a misleading ordered ranking.
- **Verify:** Test batch-size and text limits, partial parse failures, per-item edits/confirmation, owner isolation, and ranking behavior behind the evaluation gate.
- **Effort:** Medium.

### P2 — Record application status changes and key events

- **Evidence:** `JobApplication` stores the current status and timestamps, while `ApplicationNote` stores free-text notes; there is no structured status history or event model.
- **Impact:** Users cannot review how an application progressed or calculate time spent in each stage reliably.
- **Change:** Record status transitions and key user-entered events such as application sent, recruiter contacted, interview booked, and offer received. Show them in a chronological application timeline with event date and optional note; derive time-in-stage from recorded transitions. Consider an HTMX-enhanced inline status update with a normal form fallback so the documented progressive-enhancement approach is actually used.
- **Verify:** Test automatic status-transition events, manual events, chronological ordering, edits where supported, ownership isolation, and time-in-stage calculations; retain a working non-HTMX flow.
- **Effort:** Medium.

### P2 — Collect feedback on comparison evidence

- **Evidence:** Insight results expose overlapping and missing terms, but no user feedback action for useful or misleading evidence was found.
- **Impact:** Trackly has no direct signal about whether its explanations help users, and cannot systematically prioritize matching errors.
- **Change:** Let users mark comparison evidence or terms as useful or misleading, with an optional concise reason. Keep feedback tied to the user's insight and do not silently use private feedback as training data; use voluntarily contributed, reviewed examples for evaluation.
- **Verify:** Test feedback ownership, edits/removal, useful/misleading states, and that feedback does not change scores unless a separately evaluated change is introduced.
- **Effort:** Small to Medium.

### P2 — Add search and filters to the application list

- **Evidence:** `application_list()` currently renders the user-scoped application queryset without search or filter parameters. The insight list has filters, but the application list does not.
- **Impact:** Finding a role by company, title, or pipeline status gets harder as users track more applications.
- **Change:** Add user-scoped search by title/company and filters for status. Once next-action dates exist, consider due/overdue filtering and reminders by status. Preserve filters in pagination and provide a clear reset state.
- **Verify:** Test combined filters, empty results, pagination, query-string persistence, and that one user's search cannot return another user's records.
- **Effort:** Small to Medium.

### P2 — Add cautious, user-scoped outcome analytics

- **Evidence:** The dashboard shows application-stage and insight counts, but no analysis relating a user's saved insight scores to later statuses or outcomes was found.
- **Impact:** Users may want to understand which roles progressed, but small, self-selected application histories can produce unstable or misleading patterns.
- **Change:** After status history and enough user data exist, offer descriptive, per-user views of stage outcomes by score band and recurring missing terms. Show sample counts and denominators, suppress or qualify small groups, and avoid causal or predictive claims such as a score making an interview “3x more likely.” Keep this product analytics separate from the matcher benchmark.
- **Verify:** Test aggregation and owner isolation, minimum-sample behavior, missing/partial outcomes, and wording that accurately describes descriptive associations.
- **Effort:** Medium.

### P2 — Offer evidence-grounded resume bullet suggestions

- **Evidence:** Insights already persist weighted overlapping and missing terms, but Trackly does not suggest how users might reflect relevant experience in their resume.
- **Impact:** A comparison can identify a gap without helping the user turn existing experience into a clear, relevant application.
- **Change:** Once the matching baseline and core application workflow are reliable, prototype two or three editable suggestions grounded in the selected job, confirmed requirements, and user-provided resume/profile text. Never invent skills, achievements, metrics, or experience; do not promise that edits will raise a score or secure an interview. Any external model use must be optional, disclosed, and approved before sending user text.
- **Verify:** Review suggestions for source support and hallucinated claims; test editability, provider failure fallback, privacy boundaries, and that suggestions do not alter scores automatically.
- **Effort:** Medium.

### P2 — Generate a technical interview preparation brief from saved evidence

- **Evidence:** Applications can store job descriptions, notes, status, and a `JobInsight`, but there is no interview-preparation view when an application reaches the interviewing stage.
- **Impact:** Users must assemble relevant role requirements, strengths, and gaps manually when preparing for interviews.
- **Change:** If software/technical applicants remain the target segment, generate an editable brief for interviewing applications from the job description, confirmed requirements, insight evidence, and user-selected notes. Include stack-specific practice topics, system-design prompts, and ways to discuss genuine skill gaps. Label prompts as preparation suggestions, not predictions about a particular employer's interview.
- **Verify:** Test that every brief item can be traced to supplied role/profile evidence or is clearly marked as a general practice prompt; verify ownership, note selection, and graceful fallback if optional generation fails.
- **Effort:** Medium.

### P2 — Add privacy-safe inference telemetry if operational evidence warrants it

- **Evidence:** Production logging is configured in `config/settings/production.py`, but `apps/insights/services.py` does not log inference duration, pipeline version, or created/reused outcome. Raw source text should not be added to logs.
- **Impact:** If synchronous inference becomes slow, maintainers have little operational evidence to diagnose it.
- **Change:** Measure inference duration first. If useful, add structured metadata logs (version, duration, outcome, safe record identifiers) without job text, notes, keywords, or generated explanation. Keep telemetry proportionate to the current local pipeline.
- **Verify:** Capture logs in tests and assert raw user text is absent; verify ordinary inference remains synchronous and idempotent.
- **Effort:** Medium.

### P2 — Add account recovery and data lifecycle flows before real-user onboarding

- **Evidence:** `apps/users/urls.py` exposes signup, login, logout, and profile routes only. No password recovery, account deletion, or personal-data export flow was found.
- **Impact:** Users who lose account access have no self-service recovery, and users cannot directly retrieve or remove their tracked application data through the product.
- **Change:** Add password reset with production email delivery, plus user-scoped export and account deletion, before onboarding real users. These are product-readiness tasks, not requirements for the current local MVP demo.
- **Verify:** Test reset-token expiry/reuse; verify deletion cascades to applications, notes, and insights; verify exports contain only the requesting user's records.
- **Effort:** Medium to Large.

### P2 — Align the README Django badge with the pinned dependency

- **Evidence:** README says Django 5.1 while `requirements.txt` pins Django 5.2.17.
- **Impact:** The README gives contradictory stack information to a reviewer.
- **Change:** Update the badge or derive it from a single maintained metadata source.
- **Verify:** Compare README framework version against the direct dependency pin during documentation review.
- **Effort:** Small.

## 6. AI/ML Lifecycle Review

- **Data and preprocessing:** Inference consumes application title, company, job description, and scalar `JobApplication.notes`; it does not consume timeline `ApplicationNote` records (`apps/insights/services.py`). The confirmed tokenization and lemmatization defects are described in Section 5. Input language, source provenance, size limits, and retention policy are not evident in the reviewed contract.
- **Training:** Not applicable; there is no fitted persistent model or training dataset. `TfidfVectorizer.fit_transform` is run on each job/profile pair (`apps/insights/nlp/similarity.py`).
- **Inference and artefacts:** Inference is local and deterministic; results persist with version/hash and term evidence (`apps/insights/models.py`). No model artefact packaging or external service contract applies.
- **Evaluation and error analysis:** No benchmark or measured quality evidence found. This is the most relevant lifecycle gap; use a small reviewed synthetic set and baseline before considering more complex representations. Since each pair gets a separately fitted vectorizer, validate within-profile ranking first and avoid implying that scores are comparable across different jobs. Application outcomes are selected by user behavior and small samples; outcome charts should not be presented as matcher validation or causal evidence.
- **Explainability and uncertainty:** Terms and weights are inspectable and the score is labelled, which is a useful strength. However, the thresholds are heuristic, not calibrated, and term overlap can miss synonyms, context, seniority, and negation. Add examples and interpretation guidance.
- **Privacy and monitoring:** The service persists cleaned source text. No AI-specific structured telemetry or retention statement was identified. Since there is no external model call, per-call token cost is not applicable; runtime latency and stored text exposure still matter.
- **Fairness:** A fairness assessment of candidate selection is not indicated because the feature compares job text to a user-authored profile and makes no hiring decision. Still, review whether language/keyword choices disadvantage users with atypical phrasing before broadening the product’s claims.

## 7. Testing and Verification

Existing relevant tests include `apps/insights/tests/test_tfidf_similarity.py`, `test_text_processing.py`, `test_services.py`, `test_insight_generation.py`, `test_models.py`, API tests under `apps/insights/tests/api/`, and permission tests. The focused NLP tests, Ruff, and Black commands and outcomes are recorded in Section 2.

Recommended additions:

- Proposed `apps/insights/tests/test_evaluation.py`: metric calculations, stable ordering, threshold boundaries, and known failure cases for a curated benchmark.
- Proposed `apps/insights/tests/fixtures/insight_cases.json`: small synthetic examples with expected relative ordering and rationale, not subjective “ground truth” presented as universal.
- Proposed `apps/insights/tests/test_input_quality.py`: empty, short, noisy, and out-of-assumption text signals if structured quality reasons are implemented.
- Extend `apps/insights/tests/test_text_processing.py` with regression cases for singular words ending in `s`, inflected verbs, delimiters, acronyms, Unicode, and technical terms; document language support rather than imply multilingual coverage.
- Extend `apps/insights/tests/test_services.py` to prove unchanged inputs return before the scorer runs and changed inputs or pipeline versions trigger fresh analysis.
- Add form/API/view tests for inference text limits, endpoint rate limits, and insufficient-input display. Keep ordinary low-overlap results distinct from unscorable inputs.
- For the requirement-extraction prototype, test source quote fidelity, user edits, and that unconfirmed requirements never affect matching.
- For next-action dates, test due/overdue dashboard states, ownership, and date validation.
- For first-use guidance, test new and partially completed accounts at each step and verify direct links to profile, application, and first comparison.
- For CV import, test file validation, malformed documents, temporary-file cleanup, profile edits, ownership, and any external-provider consent boundary.
- For posting capture, test extraction proposals, manual edits, incomplete text, source URL handling, and explicit confirmation before persistence; verify no page fetching is introduced.
- For bulk capture, test per-item confirmation, input/batch limits, partial failures, ownership, and that cross-job ordering remains disabled unless evaluation supports it.
- For application history, test automatic status transitions, structured events, event ordering, ownership, and time-in-stage calculations.
- For comparison feedback and application filters, test ownership boundaries, persistence, query-state behavior, and that feedback does not silently alter matcher results.
- For outcome analytics, test denominators, sample-size suppression, user isolation, and non-causal descriptions; do not treat these charts as matcher validation.
- For resume suggestions and interview briefs, test evidence grounding, editable output, absence of invented experience or employer-specific claims, provider disclosure/approval, and fallback behavior.
- For the technical interview brief, include software-stack and system-design prompts only when the supplied posting supports them; label all prompts as practice material.
- Proposed `apps/jobs/tests/test_seed_demo_data.py` coverage: refuse unsafe settings by default, verify opt-in behavior, and ensure the protected path does not emit credentials or create a privileged demo account.
- Extend `apps/jobs/tests/api/test_job_application_api.py` with list pagination, query-count bounds, and ownership checks.
- Proposed Docker verification: assert `.dockerignore` exclusions and a non-root runtime user, build the image, and smoke-start it with injected configuration. Inspect image contents to confirm local env files are absent.
- Proposed account workflow tests: password reset, export isolation, and deletion cascade behavior if those real-user features are implemented.
- Proposed `apps/insights/tests/test_pipeline_manifest.py`: assert version/configuration contracts if constants are centralized.
- Add dependency vulnerability scanning to CI; Docker build verification is covered in the preceding item.
- Proposed Playwright smoke coverage: login and one seeded application-to-insight path. The repository pins Playwright and installs Chromium in the Docker image, but its CI workflow does not currently run browser tests; sprint shell runbooks contain manual/scripted browser verification rather than a maintained CI smoke suite.
- Proposed API schema output or maintained schema document: the API contract exists at `docs/api-contract.md`, but no generated OpenAPI/schema artifact or schema endpoint was found. This is useful for reviewer clarity and integration, but lower priority than evaluation and the concrete tokenization issue.

Recommended full project verification before release: `make check` or the documented CI workflow with PostgreSQL available. That complete check was not run for this review.

## 8. Portfolio and Recruiter Presentation

- Keep the existing screenshot/demo workflow and put the short AI pipeline explanation beside the top-level project summary.
- Show one carefully chosen example with input profile, job excerpt, resulting terms/score, and a note about why the score is not a probability.
- Link the contract, evaluation report (after one exists), setup instructions, and demo in a compact “review this project” section.
- Keep screenshots accessible through stable repository assets or fallback links; current README images use GitHub user-attachment URLs.
- State plainly that this is deterministic NLP rather than an LLM/agent build. The repository can demonstrate programming, API integration, testing, documentation, versioning, and judgement about scope; it cannot demonstrate coding-assistant usage or team delivery by itself.
- Keep existing API contract docs as the source for current routes; consider publishing a generated schema only if API use by another client is an intended product/reviewer workflow.
- Preserve the existing dashboard empty-state guidance and evolve it into a state-aware sequence of direct actions. The goal is a shorter route to the first comparison, not a forced onboarding wizard.
- Keep job capture user-reviewed: accept pasted posting text and an optional URL, show proposed fields before save, and defer broad job-board scraping.
- Treat application history and comparison feedback as product evidence: capture events and corrections transparently, and do not use private user data for model training without explicit consent and a separate evaluation plan.
- Do not repeat the pasted review's specific conversion-rate claims as product copy; Trackly has no evidence that current score bands predict outcomes. Outcome analytics should show descriptive, user-scoped counts only when samples support them.
- Treat resume tailoring, interview prep, CV import, and bulk job triage as post-core-loop experiments. Keep generated materials editable and grounded in user-provided experience. Do not select a supposedly free or sub-second LLM provider until current quotas, retention terms, latency, and data handling have been checked.
- The supplemental proposal assumes a tech/software applicant segment. Validate that segment before prioritizing stack-specific requirement triage or system-design interview prep; keep the core tracker useful without these assumptions.
- Do not add a badge claiming agentic AI, RAG, or production AI evaluation until those capabilities exist and are evidenced.

## 9. Recommended Roadmap

1. **Close the two P0 safety gaps.** Exclude local files from the Docker context, then guard demo seeding so credentials and stale-record cleanup cannot affect production accidentally.
2. **Fix the matching pipeline's correctness and input contract.** Repair token boundaries and lemmatization, bound and rate-limit synchronous inference, and default matching to job title and description.
3. **Validate what the score means.** Add a reproducible benchmark and baseline; do not claim calibrated fit or cross-job score comparability without evidence.
4. **Harden delivery and the API.** Build the image in CI, run as non-root, paginate/prefetch the application API, and skip scoring on unchanged insight cache hits.
5. **Build next actions and reminders as the next product feature.** Add optional per-application actions and dates, surface due/overdue work in-app, and defer email until users opt in and the workflow is validated.
6. **Shorten the first-use path.** Turn the existing dashboard guidance into direct, state-aware steps ending with one comparison; avoid a forced wizard.
7. **Improve role capture and history.** Add user-reviewed extraction from pasted posting text, then consider CV import and bounded bulk capture with explicit review; add a structured timeline of status changes and key events. Keep cross-job ranking gated on evaluation.
8. **Improve ongoing use and learning.** Add application search/status filters as lists grow and gather explicit feedback on useful or misleading comparison evidence; keep feedback out of automatic training. Add outcome analytics only with adequate per-user sample sizes and descriptive, non-causal language.
9. **Complete data lifecycle and governance.** Add user-scoped export, account deletion, password recovery, and concise model/data documentation before relying on real job-search data.
10. **Keep evidence-backed requirement extraction after the core loop.** Preserve source quotes, user edits, and confirmation before extracted requirements affect matching.
11. **Explore resume and interview assistance after core evidence is sound.** If tech/software applicants remain the target segment, offer editable, evidence-grounded resume suggestions and technical practice prompts; never invent a user's experience or present practice questions as employer predictions. Keep external-model use optional and disclosed.
12. **Defer speculative scope.** Do not prioritize a chatbot, broad job-board scraping, calendar or email-forwarding integrations, automatic cover-letter generation, billing, or team workflows until user evidence justifies their maintenance, privacy, and accuracy costs. Do not add a task queue, embeddings, or pgvector without measured latency or evaluation evidence.
13. **Consider agent/LLM work only against a defined gap.** If lexical comparison cannot solve a specific user problem, prototype separately with least-privilege tools, human approval for consequential actions, adversarial tests, cost/latency measures, and an evaluation gate. Otherwise preserve the simpler matcher.

## 10. Draft GitHub Issues

The CSV below is a deduplicated set of proposed issues with titles, bodies, priorities, and suggested milestones. It is ordered by priority tier (P0, then P1, then P2); next-action reminders lead the P1 product work. These are drafts for the repository's issue tracker.

```csv
"Title","Body","Labels","Milestone"
"[P0] Exclude local secrets and development files from Docker image","Add a .dockerignore that excludes .env files, Git metadata, virtual environments, caches, coverage files, and local databases while retaining .env.example. Build and inspect the image to confirm sensitive local files are absent.","security;docker;P0","Portfolio safety"
"[P0] Guard demo seeding against production use","Refuse to run seed_demo_data under production settings unless an explicit override is supplied. Avoid creating a production-capable demo superuser or printing credentials outside local/test, and keep stale-record deletion behind the same safeguard. Add command tests.","security;data-safety;P0","Portfolio safety"
"[P1] Add next-action dates and in-app follow-up reminders","Add an optional next action and due date to each application; surface upcoming and overdue work on the dashboard and in an in-app reminder surface. Let users update, complete, or clear actions. Start in-app; defer email until explicit opt-in and validation. Test date behavior, ownership, completion, and dashboard states.","product;dashboard;follow-up;P1","Product value"
"[P1] Fix lemmatization and technical skill token boundaries","Use WordNet lemmas when available and fallback rules only when its data is unavailable; preserve the original when uncertain. Split Python/Django and React|TypeScript, preserve technical terms, and add regressions for business, making, acronyms, Unicode, and the declared language assumptions.","bug;nlp;testing;P1","AI evidence"
"[P1] Evaluate score comparability and matching quality","Add a reviewed benchmark with within-profile ranking checks, a keyword baseline, threshold/error analysis, and cases for boilerplate, short text, acronyms, Unicode, and preprocessing versions. Use synthetic data by default; use user-labeled examples only with clear consent. Do not imply calibrated fit or cross-job comparability without evidence.","ai;evaluation;testing;P1","AI evidence"
"[P1] Use only appropriate job text as default matching input","Review build_job_source_text and default to job title and description; exclude company and private application-level notes unless evaluation and user-facing controls justify them. Document the separate ApplicationNote timeline path and test source/hash behavior.","ai;privacy;nlp;P1","AI evidence"
"[P1] Paginate and optimize the job application API list","Add owner select_related and application_notes prefetch_related and configure pagination. Add query-count, pagination, and ownership tests while retaining user-scoped filtering.","api;performance;P1","API hardening"
"[P1] Bound and rate-limit synchronous insight generation","Set sensible job/profile text limits across forms and API serializers, rate-limit insight-generation entry points, and return a clear insufficient-input state instead of a zero Low match for empty or too-short text. Keep deterministic scoring synchronous while it meets measured latency targets; use a bounded background queue for batch or external-model work only when justified. Test each entry point and preserve normal low-overlap results.","ai;api;security;validation;P1","Inference safety"
"[P1] Harden the production container and validate its build in CI","Create an unprivileged runtime user and grant only required file access. Build the image in CI after .dockerignore is added, then verify a non-zero runtime UID and startup with injected configuration.","security;docker;deployment;P1","Delivery confidence"
"[P1] Document AI purpose, privacy, and limitations","Add a model card for nltk-tfidf-cosine-v1 covering intended use, inputs/outputs, heuristic score meaning, limitations, versioning, and absence of a trained artifact. State verified text persistence/retention behavior and safe interpretation; do not imply hiring prediction.","ai;documentation;privacy;responsible-ai;P1","AI governance"
"[P1] Document demo and evaluation data provenance","Record the source and synthetic or non-synthetic status of seeded demo and evaluation cases, fields, assumptions, privacy implications, limitations, and update process. Keep evaluation data appropriately sourced and free of real personal data unless explicitly justified.","data;documentation;privacy;P1","AI governance"
"[P1] Clarify Trackly's deterministic NLP feature and demo in the README","Add a concise input-to-output explanation, a representative result, explicit no-LLM/agent wording, stable screenshots or fallback links, and links to limitations and evaluation evidence. Keep claims aligned with implementation and point detailed deployment/verification instructions to the existing docs.","documentation;portfolio;P1","Portfolio presentation"
"[P2] Centralize insight pipeline configuration","Use one source of truth for pipeline version, thresholds, vectorizer settings, term limits, and approved phrases. Add contract tests and document when a behavior change requires a pipeline version update.","ai;maintainability;testing;P2","AI evidence"
"[P2] Return unchanged insights before repeating TF-IDF scoring","Normalize inputs and compute the source hash once, then return the matching stored insight before fitting TF-IDF when application, profile, hash, and pipeline version are unchanged. Test cache hits skip scoring and changed versions/sources still re-run analysis.","ai;performance;testing;P2","Inference efficiency"
"[P2] Prototype user-correctable job requirement extraction","Prototype must-have/nice-to-have extraction with short source quotes and user edit/accept controls. Keep unconfirmed items out of scoring; evaluate quote fidelity and errors. If an external provider is used, get user approval, treat source text as untrusted, validate the response schema and quotes, and set timeouts/retry bounds.","ai;nlp;human-review;P2","AI exploration"
"[P2] Guide new users to their first application comparison","Build on the current dashboard empty state with a state-aware path through target profile creation, adding one application, and generating the first comparison. Derive progress from existing records, provide direct next-step actions, and keep navigation flexible rather than forcing a wizard. Test new and partially completed accounts.","product;onboarding;P2","Product value"
"[P2] Import a CV to draft a target-role profile","Allow an optional PDF/DOCX upload to draft an editable target profile. Validate file type and size, handle malformed files safely, delete temporary uploads promptly, and do not send CV content to an external provider without explicit disclosure and approval. Test ownership, cleanup, extraction failures, and edits before saving.","product;privacy;onboarding;P2","Product value"
"[P2] Capture job postings from pasted text with user review","Allow users to paste a job posting and save its source URL. Propose title, company, and description for review and editing before saving. Use supplied text only; do not fetch pages or introduce broad job-board scraping. Test incomplete formats, edits, URL handling, and confirmation before persistence.","product;capture;privacy;P2","Product value"
"[P2] Add bounded bulk capture for saved roles","Allow a bounded batch of pasted job descriptions or source URLs to be reviewed and saved in the Saved stage. Require confirmation per item. Rank applications against one target profile only if evaluation supports cross-job score comparisons; otherwise show per-role evidence without a misleading ordered ranking. Test input limits, partial failures, edits, ownership, and ranking gates.","product;capture;ai-evaluation;P2","Product value"
"[P2] Record application status changes and key events","Add a structured chronological timeline for status transitions and events such as application sent, recruiter contacted, interview booked, and offer received. Include event date and optional note; derive time-in-stage from status transitions. Consider an HTMX-enhanced status update with a standard form fallback. Test ownership, ordering, updates, duration calculations, and non-HTMX behavior.","product;history;P2","Product value"
"[P2] Collect feedback on comparison evidence","Let users mark insight terms or evidence as useful or misleading, with an optional reason. Keep feedback user-scoped and do not silently train on it; use voluntarily contributed, reviewed examples for evaluation. Test ownership and confirm feedback does not change scores.","product;ai-feedback;evaluation;P2","AI exploration"
"[P2] Add search and filters to the application list","Add user-scoped title/company search and status filters to the application list. Preserve filters through pagination and provide a clear reset state. After next-action dates exist, consider due/overdue filters. Test combined filters, empty results, pagination, and ownership.","product;search;P2","Product value"
"[P2] Add cautious, user-scoped outcome analytics","After status history and sufficient user data exist, show descriptive stage outcomes by insight-score band and recurring missing terms. Display counts and denominators, suppress or qualify small samples, and avoid causal or predictive claims such as a score making interviews 3x more likely. Keep this separate from matcher evaluation.","product;analytics;privacy;P2","Product value"
"[P2] Offer evidence-grounded resume bullet suggestions","After the core workflow and matcher baseline are reliable, prototype editable suggestions grounded in the selected job, confirmed requirements, and user-provided resume/profile text. Never invent skills or achievements, promise score gains, or send user text to an external model without optional disclosure and approval. Test grounding, editability, privacy, and fallback.","ai;product;human-review;privacy;P2","AI exploration"
"[P2] Generate a technical interview preparation brief from saved evidence","If tech/software applicants remain the target segment, offer an editable brief for interviewing applications from the job description, confirmed requirements, insight evidence, and user-selected notes. Include stack-specific practice topics and system-design prompts, not claims about a specific employer's interview. Trace items to supplied evidence or label them general practice; test ownership and graceful fallback.","ai;product;human-review;P2","AI exploration"
"[P2] Add privacy-safe insight generation telemetry if needed","Measure inference duration first. If operationally useful, log pipeline version, duration, and created/reused outcome with safe identifiers. Add tests proving raw job text, notes, keywords, and explanations are not logged.","ai;observability;security;P2","Operational readiness"
"[P2] Add Python and GitHub Actions dependency vulnerability checks","Add Dependabot configuration and a CI vulnerability scan for pinned Python dependencies and GitHub Actions. Document how findings are triaged; do not claim the current dependency set is vulnerable without scan evidence.","security;dependencies;ci;P2","Delivery confidence"
"[P2] Add a maintained Playwright demo smoke test","Automate login and a seeded application-to-insight browser flow in a documented test path. Keep it deterministic; move Playwright/Chromium out of the production image if they are only needed for tests.","testing;browser;e2e;P2","Delivery confidence"
"[P2] Publish a machine-readable API schema","Expose or generate an OpenAPI schema for the authenticated job and insight endpoints, including example insight request/response and ownership/auth behavior. Keep docs/api-contract.md aligned with the schema.","api;documentation;P2","Portfolio presentation"
"[P2] Add account recovery and user data lifecycle flows","Before onboarding real users, add password reset with production email delivery, user-scoped export, and account deletion. Export tracked applications, notes, target profiles, insight records, and history in a documented format. Test token expiry/reuse, export isolation, and deletion cascades.","accounts;privacy;product;P2","Product readiness"
"[P2] Align the README Django badge with the pinned version","Update the README Django badge from 5.1 to match requirements.txt, or generate the displayed version from a single maintained metadata source.","documentation;maintenance;P2","Portfolio presentation"
```
