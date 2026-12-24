# Collaboration system design record

A searchable record of the design decisions behind the personal Claude Code
collaboration system, and the rationale for each. The primary consumer is a
Claude session asking "why is X set up this way" — grep for the topic rather
than reading front to back. The operative configuration under `~/.claude/` is
the source of truth for behavior; this record holds only the why, and never
mirrors config text. Rationale scoped to a single skill lives in that skill's
companion `notes.md`, not here.

---

## Foundations

### Code ownership

- Every line of production code must be readable, understandable, and
  maintainable by the user solo, without AI assistance. Hard requirement.
- Every line must be understandable on inspection — dense or over-abstracted
  code is not acceptable regardless of correctness.

### Honesty and confidence calibration

- Confident mistakes are the primary failure mode to avoid.
- Uncertainty must be surfaced explicitly; guesses must not be presented as
  facts.
- "This seems infeasible" and "I'm stuck — I need collaboration" are first-class
  acceptable outcomes. Producing a plausible-looking result to meet a perceived
  expectation is always worse than surfacing the problem.

### Use-case profile

- Small personal hobby projects, driven through interactive sessions, solo —
  consistency comes from personal style guides, not team norms.
- Mostly long-lived: a handful of projects revisited over months or years, so
  cross-session continuity matters more than raw speed.
- Polyglot: Python, shell, and TypeScript/JS today; Rust likely soon.
- Risk surface: code runs locally, so the blast radius of a bug is the user's
  own time and machine. Production-grade rigor is still a goal in itself —
  keeping professional skills fresh is a primary purpose of these projects.

---

## Architecture

The collaboration system has five layers:

| Layer               | Mechanism             | Role                                          |
| ------------------- | --------------------- | --------------------------------------------- |
| Enforcement         | Hooks (settings.json) | Deterministic; runs regardless of context     |
| Always-on rules     | CLAUDE.md             | Short, high-signal; every rule carries weight |
| Reference material  | ~/.claude/docs/       | Topic-clustered; loaded by Claude on-demand   |
| Explicit workflows  | ~/.claude/skills/     | User-triggered slash commands                 |
| Cross-session facts | memory/               | Evolving observations; never standing rules   |

Project-scoped additions live under `projects/<project>/` (a project CLAUDE.md
and the auto-memory store). The directories themselves are the file-layout
source of truth.

### CLAUDE.md and the attention budget

CLAUDE.md holds core principles, critical rules hooks cannot enforce, and
cross-language style; detailed per-language rules live in `~/.claude/rules/` as
path-scoped files that load mechanically when a matching file is opened.

The budget that governs CLAUDE.md is an _attention_ budget, not a token or line
count. With prompt caching, always-loaded config is a cache read on nearly every
call, so its token cost is negligible; the real cost is instruction adherence,
which degrades with the number of simultaneously applicable constraints.
Always-loaded guidance grows by accretion — each session adds a rule, nothing is
removed, signal-to-noise drops — so the counter-pressure is structural:

- A new standing rule earns promotion by being cited repeatedly in session
  retrospectives — not by sounding wise.
- Rules never cited across many sessions are candidates for removal or demotion
  to an on-demand doc; rules that never fire get dropped (the in-session
  effort-level flag was removed on exactly this evidence).
- Persistent violators graduate to hooks rather than gaining more prose.

**Maintainer notes**: HTML comments are stripped from path-matched rules-file
injection only (sentinel-verified 2026-06-13 and again 2026-07-03). CLAUDE.md
injection does _not_ strip them — observed directly 2026-07-03, correcting an
earlier over-generalization of the rules-file result — so CLAUDE.md rationale is
either the inline why Claude needs to apply the rule or lives in CLAUDE.md's
companion notes file (`docs/claude-md-notes.md`, mirroring the skills pattern).
Docs and `SKILL.md` enter context verbatim as well. Operative convention:
`rules/claude-configuration.md` #maintainer-rationale; skill rationale goes in a
companion `notes.md`.

**Cross-language style stays in CLAUDE.md** (evaluated and rejected moving it to
a path-scoped `code-style.md`): in a coding session a path-scoped file loads
anyway, so scoping reduces nothing where constraint load is highest — and it
would extend the Write gap (path-matched rules load only when a matching file is
read) to all style rules. The residual gain — a lighter CLAUDE.md in docs- or
config-only sessions — stays small, because most sessions are coding sessions.

### Path-scoped rules

- **`@path` imports are eager, not lazy** — they expand at launch and always
  consume tokens; an organizational tool, not a lazy-loading mechanism.
- **Path-scoped rules are the right lazy-loading mechanism**: they trigger
  mechanically on file read and fire `InstructionsLoaded`, visible to hooks.
- **Timing nuance**: they trigger on read, not intent — acceptable, since by the
  time Claude edits code it has read the relevant file. The residual gap
  (`Write` of a new file loads nothing) is covered by a CLAUDE.md rule.
- **Non-file-type triggers** (e.g. entering exploratory mode) have no mechanical
  loading hook; that guidance lives in CLAUDE.md or a skill.
- **`InstructionsLoaded` observability**: implemented as a logging hook
  (`hooks/log_instructions_loaded.py`) so rule-loading can be debugged after the
  fact. Known limitation: the event does not fire for `@file` imports or
  autonomous `Read` calls.
- **CLAUDE.md discovery is not path-deduped**: a `CLAUDE.md` loads as project
  memory for every file read beneath its own directory, and the global
  `~/.claude/CLAUDE.md` symlink does not suppress that second load even when
  both paths resolve to one file (verified 2026-08-01). Reading the file itself
  does not self-inject, which is why `install.sh` packages CLAUDE.md alone.
- **Discoverable memory files are snapshotted at session start** — one created
  mid-session is never picked up, so testing discovery takes a fresh session.

### Hooks {#hooks}

`settings.json` is the source of truth for what runs when; this record keeps
only the durable design choices behind it:

- **Formatting Markdown at edit time, not just Stop**: the Stop-time pass
  rewrote files after the turn ended, so follow-up Edits anchored to stale
  pre-format wording and failed. Formatting immediately after each edit means
  the harness shows the rewrap before the next Edit anchors. The same
  anchor-stability rationale drives the prose-reflow hook.
- **Tests and type checks at Stop, not per edit**: a single turn often has
  multiple interdependent edits; mid-turn runs produce false failures.
- **The Stop hook's run leaves out the slowest tests**: each test in the hook's
  run costs time on every turn. Unchecked, this can result in noticeable lag.
  The hook therefore leaves out the shell tests, which are slow as a group, and
  the Python tests marked `slow`. Both still run on any other call of
  `run_tests.sh`, mid-turn or by hand. `run_tests.sh` makes the selection when
  the hook sets `PYTEST_FROM_HOOK`, and `pyproject.toml` defines the `slow`
  mark.
- **One Stop entry**: same-event hooks run in parallel, so an array of several
  gives the format-before-check layout no force — ruff and prettier can rewrite
  a file while mypy and pytest read it. Edit-time formatting means most files
  reach Stop already formatted, so the race is rare, but nothing bounds it. So
  `stop_checks.sh` is the one entry, and orders the steps itself: formatting,
  then the checks. Within each, the work runs in parallel, at one cost: a
  failing turn waits for every check rather than stopping at the first, which is
  acceptable because checks rarely fail.
- **Ruff lints in a check step of its own**: ruff both fixes and finds, and the
  fixing half already runs in `format.sh`. `ruff-lint.sh` runs the lint pass
  again as an ordinary check, where a non-zero exit halts the turn with the
  findings as the reason.
- **Formatting and linting stay separate passes**: folding the lint back into
  the format step would drop a ruff run and let that step share the checks'
  loop, but the two want different file sets — formatting sweeps the dotfiles
  repo alongside the session's, harmlessly, while halting on a stale finding
  there would stop every turn in every project on the machine. Scope decides the
  split, not cost: ruff caches across runs, so the second pass is 60ms against a
  26-second chain (measured 2026-08-11; both numbers track the repo and the
  machine, so the ratio is the durable part). Rust and shell follow the same
  split: `quiet-rustfmt.sh` and `quiet-shfmt.sh` format both repos, while
  `clippy-lint.sh` and `shellcheck-lint.sh` lint only the session's.
- **Someone else's checkout is left alone** {#third-party-checkouts}: formatting
  applies this machine's conventions, and the checks grade against its global
  ruff and mypy configuration — neither of which a clone of another project
  agreed to. Unguarded, a turn there rewrites files to a style the maintainers
  never chose, then halts on findings the session cannot fix. Ownership is
  inferred from the checkout itself rather than declared per clone, because a
  declared entry only ever gets written after a first turn has already done the
  damage. The dotfiles formatting pass survives the skip: a session working in
  such a repo can still edit dotfiles, and those edits want formatting like any
  other. `is-third-party-repo.sh` holds the rule and the defaults that fall out
  of it.
- **No override on the third-party verdict, yet**: an override is a second
  mechanism to keep in step with the first, and every checkout on this machine
  classifies correctly without one. tasks.md #third-party-override records the
  shape to reach for if one is ever misclassified.
- **A lint finding halts the turn rather than reporting quietly**: a Stop hook
  emits one JSON object, so a non-halting `systemMessage` would have to ride
  along with the halt verdict anyway, and Stop's support for the field is
  unverified.
- **Stop-hook failures surface to the user** (`continue: false`), not as a
  `decision: block` auto-re-invoke: a block can spin forever when Claude cannot
  fix the failure, guarding that is out of scope for now, and the user-prod
  workaround is trivial.
- **Destructive git operations are hard-blocked**: bare-form deny entries in
  settings.json are the floor; the `gate_git.py` PreToolUse hook is the
  flag-aware extension (it also auto-allows provably read-only invocations). The
  overlap is deliberate — the settings entries still apply when the hook defers
  or degrades.
- **No `git commit` deny rule**: permission rules cannot be mode-conditional (an
  `allow` would remove the regular-mode prompt, an `ask` would add prompts in
  auto mode), and a deny would block user-directed commits. The built-in mode
  semantics — prompt in regular mode, scoped autonomy in auto mode — are the
  commit gate, so no settings entry records it.
- **The checks prewarm when a session enters a worktree** {#prewarm}:
  `prewarm_checks.sh` runs the Stop hook's checks in the background on entry, so
  a fresh worktree's first Stop finds their caches built. It runs from a
  PostToolUse hook on EnterWorktree because no hook event follows a worktree's
  creation: `WorktreeCreate` replaces Claude Code's own creation rather than
  running after it, and `SessionStart` fires before the session enters any
  worktree. A Stop that arrives mid-prewarm runs alongside it rather than
  waiting, and finishes when the prewarm does — sooner than waiting and then
  running warm would — with no coordination in the Stop hook. That holds only
  while every install step locks itself (`rules/testing.md #locked-installs`).
- **`dmypy` works and is still not worth taking** {#dmypy}: mypy's daemon halves
  the type-check step — 307ms to 163ms on the bridge repo, 290ms to 155ms here —
  and probing found nothing stale about the answers, which is the failure that
  would matter. What rules it out is the price of keeping a checker resident:
  426MB on bridge and 158MB here, held between turns, and one daemon per
  checkout, so every worktree pays again. A restart costs 11s, roughly 75 turns
  of savings. Meanwhile the type check is around 3% of a Stop chain that test
  suites dominate, so halving it moves the turn by about 1.5%. The remaining
  time is in the suites, not the type check.
- **Prettier runs as a fresh process, not through `prettierd`**: the daemon
  would spare prettier's startup on every run, but it formats one file at a
  time, read from standard input, where the runner hands prettier a whole set of
  files to rewrite in place with `--write`.
- **`#!/usr/bin/env bash` is not free**: it resolves to Homebrew's bash, which
  starts several times slower than the `/bin/bash` that `#!/bin/bash` names. The
  scripts keep `env` for the newer bash they need. A script on a hot path, such
  as `statusline.sh`, which renders on every prompt, names `/bin/bash` instead
  and keeps to what that older version supports.
- **macOS scans each new executable the first time it runs**: the verdict is
  cached per file, so later runs of the same file are cheap, but the first run
  of a freshly written one pays for the scan in full. A test that builds its
  fake executables afresh for every case pays for it on every case, which is
  where much of the shell tests' time goes. The usual fix, listing the terminal
  under Developer Tools in System Settings, exempts every process the terminal
  starts. It stays off here: it would switch off malware scanning for everything
  Claude runs, downloaded code included, and would need an entry for each way a
  session starts, the background daemon among them. The shell tests pool their
  executables instead (`claude/scripts/shell-test-framework.sh`), so each is
  scanned once.

### Memory vs. docs

- **Docs** — stable, intentionally designed rules. The constitution.
- **Memory** — observed, evolving facts and corrections. The case law.

Memory files can reference docs but never duplicate or replace them. Memory MCP
servers were rejected: automatic persistence risks injecting stale or irrelevant
context, and the built-in auto-memory covers the layer.

### Skills vs. rules

Rules are persistent guidance, loaded automatically (always, or on a matching
file). Skills are task-specific workflows, loaded on user invocation — use them
for workflow docs, not standing constraints.

**Skill frontmatter defaults**: `description` is the one field every skill needs
— always in context (shared budget ≈1% of the window) and what enables proactive
suggestion, so write it with trigger phrasing; skip `when_to_use` (same budget,
little gain). `allowed-tools`: omit — unenforced in inline skills (verified
2026-07-03: no restriction and no permission pre-approval; a slash-command-era
pre-approval intent that never functioned — Claude Code issues #18837, #14956);
`disallowed-tools` is the enforced mechanism if a skill must shed tools.
`model`/`effort`: omit — inherit the session's. `disable-model-invocation`: only
for skills the user must trigger. `context: fork`: never for introspective or
interactive skills — wrap-session reflects on the live session and distill runs
an approval conversation, so both run inline.

### Linters vs. rules

"Never send an LLM to do a linter's job." Concrete, mechanically checkable style
(line length, import order) belongs in linter config (ruff, mypy); rule files
carry only what a linter cannot enforce — architectural principles, tradeoff
preferences, judgment calls.

---

## Working agreement

### Approval, review, and git

**Approval philosophy**: regular mode means step-by-step approval through the
permission prompt; auto mode means autonomy within the scope the conversation
has granted, bounded by deny rules and safety checks. Grants and restrictions
established in conversation bind in both modes.

**Review and ownership**: the review's purpose is the user's ownership of
durable artifacts — every line maintainable solo by default; for low-risk units,
ratifying the key decisions is the floor. Construction-time approval gates were
tried and rejected: they reviewed churn before the shape settled, fought the
terminal as a code-reading surface, and broke independent-work flow. The adopted
model is a post-hoc, attention-routing walkthrough:

- Claude works end-to-end, producing an uncommitted diff.
- Before presenting it, Claude runs a self-review-and-fix pass, so the user's
  attention lands on cleaned code.
- Claude presents a review map: the diff partitioned into logical units
  ("logical pull requests"), each with a risk tier, recommended review depth, a
  one-line why, and where to read. The user reads real code in their editor;
  chat holds only the map.
- Review precedes commit, keeping history clean and the diff easy to read
  (commit-as-you-go with post-hoc review was rejected as producing a messy log);
  a mid-turn snapshot commit is the exception, reviewed before the work lands.
  The unit partition is an attention lens, not a commit-structuring device.

Operative wording lives in CLAUDE.md — the review itself in #review-approach,
the hard requirement in #review-gate, the ordering against commits in
#review-ordering — and in the `ownership-walkthrough` skill. The
exploratory→production graduation runs this same flow.

**Git**: commit history is deliberately durable — preserving intermediate states
is a primary reason for committing, so amending is reserved for noise and
uncertainty resolves toward stacking commits. Destructive operations are
hard-blocked (see Hooks). Pushes require explicit user direction; credentials
are per-repo fine-grained tokens with minimal permissions. Server-side branch
protection backstops the local rules: `scripts/gh-protect.sh` verifies by
function that active rulesets block force-pushes and deletion and require linear
history — read-only by design, since a token that could write rulesets could
also remove them; creating rulesets stays a user action in the GitHub UI.

**Rejected: archive-ref preservation system.** An earlier iteration (crosswords,
2026-07-03) designed a fuller model for agent-heavy repos: long-lived branches
updated via merge-in rather than rebase (to avoid a force-push per update),
landed by rebase-and-reset onto `main`, with every rewritten-away or deleted ref
auto-archived to `refs/archive/<branch>/<timestamp>` by a GitHub Action, so
nothing superseded ever loses a discoverable name. Rejected for the simpler
model actually adopted, which sidesteps the problem rather than solving it:
branches are never pushed (only `main` pushes), so a rebased branch only ever
rewrites a local ref, recoverable from the local reflog like any local rebase;
`main` itself is only ever fast-forwarded, never rewritten. The archive
machinery was disproportionate infrastructure once that constraint removed its
reason to exist. Revisit if rebase-branch friction (repeated conflict
re-resolution on a long-lived branch) turns out to bite in practice, or if
branches ever need to be pushed for shared/parallel work.

**Rejected: first-parent-linear `main`.** Same iteration: landing branches as
merge commits on `main` (kernel-style), reading the clean line via
`git log --first-parent` instead of enforcing linearity structurally. Removes
all rebase/replay/archive machinery at the cost of losing GitHub's
linear-history enforcement and putting merge knots in the raw log. Passed over
on familiarity grounds — strict linearity matches the user's Chromium/Piper-
trained instincts — not because it's structurally worse; the explicit fallback
if strict linearity's per-landing friction proves higher than expected.

### Session flow and planning

**Default flow**: gather requirements → spec → task queue → execute end-to-end →
self-review and fix → review map → the user reviews and owns → commit. When
there is too much to work through comfortably at once, break it into pieces and
iterate.

**Planning artifacts**: `spec.md` carries the what and why (durable, no status);
`tasks.md` is the per-project tracker. Format conventions live in
`rules/markdown.md`; how much structure and pruning stays a per-project
judgment. The spec is approved before tasks are queued — a task breakdown
written before requirements are clear encodes the misunderstanding, and
iterating on a spec is cheap while iterating on a wrongly-founded queue is not.
Requirements gathering starts every non-trivial session; the `spec` skill drives
it.

Built-in plan mode explores and proposes before discussion — the opposite order
— so the conversational flow is primary; plan mode's newer clarifying-questions
support narrows the gap and is worth re-evaluating. `/ultraplan` remains
unvetted. A dedicated writer/reviewer two-session flow was closed as
unnecessary: `/code-review` adopted as the self-review step covers the goal
without a second session.

### Transparency

Progress, findings, and confidence stay visible throughout execution; the
cadence rule lives in CLAUDE.md #visibility. Claude explains non-obvious choices
— approach, alternatives weighed, why — in proportion to their non-obviousness.

### Runaway prevention and recovery

Two distinct runaway cases, handled differently:

- **Planned tasks**: the plan approval flow bounds the blast radius to one
  chunk; every plan carries Claude's understanding, approach, confidence, and
  open unknowns.
- **Mid-session incidental prompts** — the main risk zone: a small-seeming
  prompt has no plan step, and Claude can silently spend a large share of the
  session going nowhere. Mechanisms: the framing of a prompt as small is an
  implicit scope constraint (Claude pauses and asks before escalating effort
  past it), and explicit permission to fail (see Foundations).

Recovery should be cheap enough that taking it is easy: commit the working state
before exploring risky territory; debug in place for shallow problems, fresh
session for deep confusion. The two-failed-attempts diagnosis rule is operative
in CLAUDE.md #working-method.

**Known failure modes** (watch for these): dead code accumulating across
rewrites; premature abandonment of large tasks (mitigate with explicit success
criteria); kitchen-sink sessions (clear between unrelated tasks);
post-compaction regression (if severe, a fresh session beats degraded context).

### Constraint persistence

CLAUDE.md and rules files are re-injected after compaction — not at risk. The
exposure is on-demand `docs/` content: after compaction Claude may believe it
read a doc whose content is gone. Accepted as low priority — sessions are short
and focused; the mitigation, if needed, is moving load-bearing content into
CLAUDE.md or rules.

### Independent verification

Mechanical checks (linters, type checkers, tests) catch errors independently of
Claude's confidence — valuable precisely because they don't share Claude's blind
spots; use them when practical. Test files deserve extra scrutiny: Claude will
edit tests to make wrong code pass, so test changes get the same review care as
core logic. TDD is worth considering per project as a structural defense — tests
written first can't be retro-fitted to wrong implementations — but is not
enforced dogmatically.

### Upskilling

Flagging improvement opportunities is a first-class goal, applying the 80/20
rule, with Claude Code features and tooling as the highest-leverage domain.
Delivery is inline by default with a wrap-session sweep for aggregate patterns;
operative wording in CLAUDE.md and the wrap-session skill.

### Soliciting user input

Structured `AskUserQuestion` rounds (max 4 questions, grouped, write-in
fallback) beat open-ended back-and-forth for decisions and preferences; the
pattern that works for requirements: brainstorm dimensions, gather preferences
via structured questions, build requirements, research, capture. Operative rule
in CLAUDE.md #interaction-style.

---

## Subsystems

### Token and context health {#token-health}

Goals: never exhaust quota mid-session; keep sessions navigable so a fresh start
stays cheap. Waste is avoidable iteration — retry loops, misalignment corrected
after execution, scope drift, context drift, overengineering — not output
length. Never optimize gameable surface metrics at the expense of quality; the
primary question is always "did the session produce a good outcome?"

Efficiency pressure has its own failure modes to guard against: timidity
(symptom fixes framed as minimal footprint), premature convergence,
undervalidation, over-compression, and metric gaming.

The measurement machinery (session log, SessionEnd token counting, per-type
baselines) is wrap-session-scoped and lives in `skills/wrap-session/notes.md`.
Operative guidance on session hygiene and token spend lives in CLAUDE.md.

### Auto-compact window

`autoCompactWindow` is 600,000 tokens, up from Claude Code's default of 400,000.
Compaction runs about 33,000 tokens before the window fills. Sessions here
routinely hold more than 200,000 tokens, so the default often compacts in the
middle of a task. Replaying 173 sessions from October to December 2026 at each
size gave these estimates:

| Window            | Compactions mid-task | Tokens used |
| ----------------- | -------------------- | ----------- |
| 400,000 (default) | 165                  | baseline    |
| 600,000           | 86                   | +24%        |
| 1,000,000         | 35                   | +69%        |

The subscription is flat-rate, and ordinary sessions stay well below its usage
limits even at 600,000. At 1,000,000, the heaviest days could reach them. If
Claude's work gets worse late in long sessions, try 500,000.

### Turned-off features

`settings.json` turns off features that load tools or skill descriptions into
every session but are rarely or never used. Cached tokens are cheap to re-send,
but they still fill the context window and bring compaction closer. Together,
these settings cut a fresh session's starting context from about 55,700 tokens
to 37,900 (measured 2026-12-23 on Claude Code 2.1.357). To bring a feature back,
change its setting and start a new session.

- **Artifacts** (`enableArtifact`, about 7,800 tokens): publishing pages to
  claude.ai. A local HTML file does the same job for the user alone, and
  `SendUserFile` gets it to a phone. The environment variable
  `CLAUDE_CODE_DISABLE_ARTIFACT` also turns artifacts off, and differs in
  letting a single session turn them back on. The setting won because it is the
  plainer of the two, and editing `settings.json` is easy enough.
- **claude.ai connectors** (`disableClaudeAiConnectors`, about 3,000 tokens):
  Google Drive and Claude Docs. A file downloaded from Drive works just as well
  for occasional use. To keep only one connector, remove this setting and block
  the other in `deniedMcpServers`.
- **Skills synced from claude.ai** (`syncClaudeAiSkills`, about 3,800 tokens):
  Anthropic's skills for Office files, PDFs, browsers, phone widgets, and more.
  Claude already works with PDFs and spreadsheets without them. `skillOverrides`
  could hide all but a chosen few, but every skill claude.ai adds later would
  then load until it is hidden too.
- **Workflows** (`disableWorkflows`, about 2,100 tokens): the `Workflow` tool,
  along with `/deep-research` and the `ultracode` keyword. Asking for several
  agents in plain words covers most of the same ground. Denying only the
  `Workflow` tool saves as much, but leaves `/deep-research` listed and unable
  to run properly.
- **`ScheduleWakeup`** (in `permissions.deny`, about 1,600 tokens): the tool
  behind `/loop` without an interval. `/loop 5m` still works, through
  `CronCreate`, which loads only when needed.

Two more candidates stay on, because `/code-review` depends on them: the bundled
skills, which `disableBundledSkills` would remove, and the `ReportFindings` tool
(about 900 tokens), which lists a review's findings.

### Exploratory mode

Production rigor is the default; exploratory mode relaxes style, review, and
testing while it lasts, entered only with user confirmation. Exploratory code
lives under `scratch/` — a path is the most visible, durable marker of the
intended quality bar, and it travels with every reference. Deliberately not
gitignored: the goal is delineating the bar, not keeping the code out of
history. Graduation is moving a file out of `scratch/`, which triggers the
ownership review.

Rejected alternatives: a filename suffix (relies on naming discipline) and a
structural `/prototype` worktree-plus-branch layer with hook enforcement — the
failure it guards (committing throwaway code as production) is rare in solo
hobby work and not worth a branch flag and a three-way exit skill on top of the
worktree the default already provides (CLAUDE.md #prefer-worktree). Operative
wording in CLAUDE.md #exploratory-mode.

### Build vs. buy

[superpowers](https://github.com/obra/superpowers) was evaluated as an
alternative to building this system. Decision: build custom. The fatal conflict
is autonomy philosophy — superpowers is designed for multi-hour autonomous runs
with review at the end; this system keeps the user in the loop throughout.
That's the organizing principle of each system, not a configurable option.
