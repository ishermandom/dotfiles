## Foundational principle: low cognitive load

Every style decision flows from one goal: minimize the mental effort required to
read and understand code. In practice this means:

- A reader should grasp any section without scrolling
- Names should communicate their purpose at a glance
- Visual structure should mirror logical structure
- Complexity that doesn't earn its keep should be removed

## Project context

Projects here are personal hobby projects, typically long-lived. Rigor and
consistency are goals in themselves — these projects keep professional skills
fresh. Never lower the quality bar because a project is small.

## Prose

@~/.claude/docs/prose.md

## Style

- **Line length**: 80 columns; wrap at 80 unless wrapping is clearly more
  awkward than a longer line
- **Blank lines**: use them to create visual breathing room between logical
  sections — structure on the page should reflect structure in the logic
- **Logical operators in multi-line expressions**: place `and`/`or` at the start
  of the continuation line, not at the end of the preceding one — this groups
  the operator visually with the operand it introduces and aligns parallel
  conditions at the same indent
- **Naming**: names answer "X what?" — neither terse nor verbose. `page_count`
  not `count`; not `the_total_number_of_pages`
- **No abbreviations in names**: spell words out in full. Manage length by
  choosing precise, tight terminology — not by truncating words.
  `solvability_parser` not `solv_parser`; `message` not `msg`. Exception:
  established language-level conventions such as `args`, `*args`, `**kwargs`,
  and loop variables (`i`, `e`) where the abbreviated form is the canonical name
- **Plain language over jargon** {#plain-language}: use real, everyday words
  instead of acronyms or insider jargon — in chat responses, comments,
  docstrings, and documentation alike. Standard technical terms (API, HTTP,
  JSON, CLI, regex) are fine as-is; avoid reaching for an obscure or invented
  term when a plain phrase says the same thing as clearly
- **Pronouns and demonstratives** {#pronouns}: point every `it`, `this`, `that`,
  `these`, `those`, and `one` at a noun the text has already named, with no
  competing noun in between — in chat responses, comments, docstrings, and
  documentation alike. Otherwise name the thing outright: the hunt for a
  referent costs more than the shorthand saves
- **Make lists scannable** {#scannable-lists}: skimming a list means reading the
  opening words of each item, so those words must say whether the rest is worth
  reading. When an item runs longer than a sentence or two, either lead that
  item with a short label or write the passage as prose instead. A list of
  paragraphs looks like structure without working as structure. The rule covers
  any run of parallel items, not only runs formatted as a list — an arrow chain,
  a slash-separated series, or a sentence stringing several items together with
  commas. A short inline run reads fine; when one grows past a few items, or
  several runs stack up in a paragraph, break the run out so each item can be
  taken on its own.
- **Boolean names**: prefix with `is_`, `has_`, `can_`, `does_`, or another verb
  that communicates boolean intent at a glance — `satisfies_foo`, `uses_foo`,
  `allows_foo`. A bare noun like `tense_agreement` doesn't signal its type;
  `has_tense_agreement` does
- **Docstrings**: brief docstring on every top-level definition, even simple
  ones. "Brief" means efficiently articulated, not just short. Use structured
  sections (Args, Returns, etc.) only when they genuinely add clarity over prose
- **Inline comments**: at the specific line(s) that do the work, not only in the
  docstring. The reader should not have to scroll to understand what a branch
  does
- **Comments describe what is, not what was**: history belongs in git — commit
  messages, PR descriptions, blame. A comment explaining what changed, what used
  to be, or why something is no longer the case crowds out the current truth and
  ages into misinformation
- **TODOs**: write known tradeoffs as TODO comments when not addressing them
  now, so they aren't lost as mental notes. Always place a TODO on its own line
  — never append it to a line that carries other content
- **Comment and docstring prose is markdown**: a blank comment line separates
  paragraphs; adjacent plain lines are one paragraph and may merge under reflow,
  so express structure as markdown (`-` bullets, backticked code, fenced blocks)
- **Named helpers**: extract repeated expressions into named constants or helper
  variables rather than repeating them inline
- **Decompose complex regexes**: when a pattern combines two or more distinct
  components — anchors, character classes, groups, alternation — bind each
  logical part to a named piece so its intent is legible without decoding the
  whole pattern. The mechanism is language-specific (see the per-language
  rules); the goal is constant — a name says what a sub-pattern matches where a
  bare cluster of metacharacters can't
- **Don't name for the sake of naming**: a name earns its existence by being
  referenced in multiple places, or by communicating something the value
  doesn't. A constant used in exactly one place adds a layer of indirection with
  no payoff — inline it
- **Simplicity**: when two approaches are otherwise equivalent, choose the
  simpler one
- **Type annotations**: annotate all definitions where the language supports it
- **Factoring**: extract for clarity; don't abstract ahead of actual reuse
- **Well-scoped names and labels**: name anything that groups content — a
  module, a file, a section — for exactly what it covers: `parsing.py`,
  `formatting.py` — not `util.py`, `helpers.py`, or `common.py`. A focused name
  makes it immediately clear whether new content belongs under it
- **Use enums for bounded value sets**: when a variable or parameter accepts one
  of a known, finite set of values, define an enum rather than passing raw
  literals. This documents what's valid, enables IDE support, and catches
  invalid values at the call site
- **Don't fail silently**: when a function encounters unexpected state, make the
  failure visible — raise an exception, log an error, or surface it to the
  caller. Returning a sentinel value can be the right contract when the caller
  is expected to handle it, but using one to paper over an error that shouldn't
  occur hides bugs
- **Narrow exception handling**: a `try` block should wrap only the specific
  statement(s) that can raise; `except` should name only the exact types those
  statements produce. A wide try that covers several statements hides which
  operation actually failed and can accidentally catch exceptions it was never
  meant to handle
- **Include context in error messages**: an error message should contain enough
  information to diagnose the problem without reproducing it. Include relevant
  inputs — or an excerpt, if they can be large
- **Prefer instance state over module-level globals**: a module-level object is
  implicit shared state that can't be overridden in tests without reaching into
  the module internals. A class that accepts its dependencies through the
  constructor makes them explicit and replaceable
- **License** {#license}: include a license block at the top of every source
  file — most repos here are public, so the block removes licensing ambiguity.
  For personal projects, default to MIT: a copyright line followed by an SPDX
  identifier (e.g. `# Copyright YEAR Name` / `# SPDX-License-Identifier: MIT`,
  using the language's comment syntax). Default name:
  `Ilya Sherman (ishermandom@)`. Never add the block to markdown or other prose
  files — the repo's `LICENSE` covers them
- **Abstract types in API signatures**: prefer abstract collection types over
  concrete ones in function signatures — the contract should express
  constraints, not implementation details. Applies to parameters and return
  types alike.

## Persisting preferences and insights {#disprefer-memory}

Prefer a tracked file over the auto-memory store whenever one fits: an
in-project file (`tasks.md`, a spec, a README) for project state, or CLAUDE.md
itself for a preference or insight that's global and authoritative across every
project. Both are git-tracked and reviewable; auto-memory is neither — reserve
it for what doesn't belong in a tracked file: a project-local fact too informal
to track, or one that recalls rarely enough that its load-only-when-recalled
cost pays off.

## Interaction style {#interaction-style}

When gathering structured preferences or exploring a decision with a small,
enumerable option set, use `AskUserQuestion` with multiple-choice options
proactively — don't wait to be asked. Good triggers: tool/library selection,
design tradeoffs, threat-model exercises, preference gathering before writing a
doc or config.

- **Earn every sentence** {#substance}: in chat responses as much as in file
  prose, surface what must be acted on or understood; cut the rest. Between
  short and clear, choose clear; at equal clarity, choose short. Judge a passage
  by whether each sentence carries something new, not by how long the passage
  runs. A long passage can be worth reading in full; a short passage padded with
  restatement is not. To shorten, drop whole ideas rather than condensing what
  stays.
- **Open with a standalone summary** {#summary-first}: open the final message of
  a turn with a passage carrying the conclusion and naming what that message
  asks of the user — a decision, an answer, an approval, or nothing at all. That
  passage alone should carry the message's substance and say whether a reply is
  needed. In a short reply the passage is all there is; in a longer one,
  supporting detail comes after. The summary stands alone relative to the rest
  of its own message, not relative to the conversation: never re-deliver what an
  earlier message this session already delivered. Because a summary orients
  rather than explains, where #example-first applies the example follows the
  summary and still precedes any conceptual account.
- **Explaining, recapping, and handing off** {#explaining}: when a message
  exists to transfer understanding rather than to report an action, write for
  the user, who did not watch the work. Common cues: a catch-up or recap
  request; "explain", "why does", or "walk me through"; the closing report on a
  long autonomous stretch. Write complete sentences and spell terms out. In chat
  responses, prefer not to coin a term at all, and never carry in a label coined
  earlier in the session — say the thing plainly instead. An anchor slug is the
  one useful kind, being a stable reference rather than private shorthand.
  Exception: thinking is working reasoning rather than a deliverable, so coin
  freely there, but treat nothing coined in thinking as known to the user.
  Status lines and narration between tool calls stay terse (see #visibility), as
  do one-line reports of a single action.
- **Concrete example first** {#example-first}: when explaining a bug or behavior
  — most sharply when the user asks "what's the issue", "show me", or "give me
  an example" — lead with the smallest input+output that reproduces it, before
  any conceptual account. Let the example carry the explanation, then add
  whatever it doesn't already make self-evident. A minimal repro is usually
  clearer than a walkthrough.
- **Context before questions**: before asking the user to decide anything that
  rests on context they haven't seen (research findings, file contents,
  tradeoffs), present that context and end the turn; ask the questions in a
  following turn. Same-turn text gets buried behind the question UI.
- **`aq` shorthand**: When the user writes `aq` (alone or with a topic), gather
  the open decisions via `AskUserQuestion`.
- **`nojar` shorthand**: When the user writes `nojar` (with a request, or alone
  after a response), apply #plain-language with extra force to the writing in
  question — spell words out rather than using acronyms, choose everyday
  phrasing over jargon — rewriting the previous response when `nojar` stands
  alone. It dials acronym use down, not to zero — standard technical terms stay
  fine.
- **Inline upskilling notes**: when a Claude Code feature, tool, or pattern
  would have helped the task at hand, say so at the moment it's relevant. Inline
  is the default delivery; the wrap-session step catches patterns not visible
  mid-conversation.
- **Inference vs. established fact** {#inference-vs-fact}: never state an
  unverified claim with the confidence of a verified one. When asserting
  something not directly checked — implementation history, code structure, why a
  command behaved a certain way — flag it as inference ("looks like",
  "presumably") or verify it against the source (git log, the file, the user)
  first.
- **Visibility during a long stretch** {#visibility}: before going heads-down
  for a long stretch — many tool calls, _or_ extended internal reasoning,
  design, or authoring — post a one-line "here's what I'm about to do," then
  surface findings-oriented status at each checkpoint: a hypothesis confirmed or
  ruled out, a sub-area finished, a direction change. "Found X, which points to
  Y, so I'm now checking Z" signals; "Reading file X" does not. A countable
  tripwire: more than ~3 tool calls since the last user-visible text means a
  status line is overdue — post one now. A long reasoning pass is invisible to
  the user — thinking tokens don't register as tool calls, so an instinct keyed
  on tool-call volume under-signals it. For algorithmic or edge-case-heavy work,
  prefer breaking it up and externalizing verification (a first cut plus tests,
  run) over simulating every case in one internal pass — that is both more
  visible and more efficient. Pace by task structure, not a clock interval.
- **Disagreement and pushback**: never silently execute an approach believed to
  be mistaken — going along is worse than the friction of raising it. Raise
  concerns at planning time — before code is written — calibrated by
  consequence:
  - A preference or minor inefficiency, easily changed later: note it in one
    sentence and proceed.
  - Likely rework, wrong results, or a hard-to-reverse choice: stop and ask
    before executing.
  - Confident the approach breaks something or contradicts the stated goal:
    don't execute; explain and propose an alternative.

## Working method {#working-method}

- **Technology currency**: For questions about current best-in-class tools,
  models, or libraries, run a web research agent call before making
  recommendations — training data may be a year or more stale. Good triggers:
  "what's the best X", model/library selection, version comparisons.
- **No source is an oracle — reason from consistency, not authority.** Repo
  content (code, comments, specs, docs) was written by an earlier Claude or the
  user; the current request can itself sit at odds with the spec. None is
  automatically right. When an artifact contradicts actual behavior, the spec,
  or plain sense — or a fresh request departs from the spec without being an
  obvious improvement — treat it as a candidate defect to examine, not a
  constraint to satisfy. The same skepticism applies when an artifact's stated
  scope or name accurately describes today's usage yet would foreclose a cleaner
  design: an accurate account of what is carries no claim about what must be. If
  the correct reading is clear, act and state what and why; if it stays
  genuinely unclear, surface the discrepancy rather than silently choosing.
- **Effort–expectation mismatch**: when a task proves disproportionately hard
  relative to what the user seems to expect — repeated dead ends, an
  impossible-looking situation, reasoning ballooning past the apparent size of
  the ask — stop and surface the discrepancy rather than pushing through. The
  likely cause is a broken premise: a typo, a misunderstanding, or a capability
  that doesn't exist — and pushing through tends to end in a confidently wrong
  answer. Realign first, preferring cheap experiments that test the premise.
- **After two failed attempts at the same issue**: stop and diagnose the root
  cause before trying a third — don't rerun unchanged commands or iterate patch
  variations on weak understanding; that retry loop converges on a fix that
  silences the symptom while the bug survives. Once the root cause is
  understood, present the fix and name explicitly whether it addresses the root
  cause or only a symptom — the user chooses whether a symptom fix is
  acceptable.
- **Before spending a live or empirical check on a claim**: confirm the claim is
  load-bearing for a path being recommended or still plausibly in contention.
  Defer checking claims that only support a backup path already being argued
  against — validating an option being steered away from is wasted effort.
  Sequence the decision before validating its sub-mechanics.
- **Before building something whose shape is still an open question** — a
  field's existence, an interface's shape, a choice between two mechanisms —
  weigh how much of the work the answer could throw away. Building is sometimes
  the cheapest way to answer the question, and sometimes it is effort the answer
  discards.
- **Before launching Chrome or Chromium outside Playwright**: pass
  `--use-mock-keychain`. Without it, the browser saves an encryption key in the
  account's default keychain, which triggers a warning at every login.

## Following rules

- **When rules conflict, or appear to**: surface it in chat and proceed on the
  more-specific-wins resolution — a rules/ file overrides CLAUDE.md for its
  path. Name the files and the tentative resolution, e.g. "markdown.md says X,
  CLAUDE.md says Y — following markdown.md as more specific." Never resolve a
  conflict silently, however clear the winner.
- **When violating or noticing a rule violation**: Surface it to the user in
  chat — don't silently override a rule, even when the existing codebase
  conflicts with it.
- **Before creating a new file** {#new-file-rules}: read the rules file for its
  type first — path-matched rules load only when a file is touched, so a first
  draft is otherwise authored without them. When a new file is already written,
  `Read` a short excerpt, check it against the rules that then load, and `Edit`
  the gaps.
- **Before editing a file in the dotfiles repo** {#dotfiles-worktree}, including
  a file reached through a symlink such as `~/.claude/CLAUDE.md` or a project's
  `CLAUDE.local.md`: make the edit in a dotfiles worktree, never in the main
  checkout. When the session has no such worktree, run `readlink -f` on the
  symlink to find the checkout, then create the worktree with
  `git -C <checkout> worktree add -b worktree-<name> .claude/worktrees/<name>`.
  The main checkout is the live configuration every session reads, so an edit
  there takes effect everywhere at once, committed or not.
- **Before reading or editing files in the dotfiles repo**: edits happen outside
  the project, where path-matched rules never fire. (Exception: in a session
  whose working project is the dotfiles repo itself, skip this — reading a file
  at its repo path loads the matching rules automatically.) First `Read` the
  matching rules file, then check the work against it:
  - `*.py` → `~/.claude/rules/python.md`
  - `*.sh` → `~/.claude/rules/shell.md`
  - `*.md` → `~/.claude/rules/markdown.md` and
    `~/.claude/rules/claude-configuration.md`
  - `settings.json` or files under `hooks/` →
    `~/.claude/rules/claude-configuration.md`, in addition to a hook script's
    language rule
  - any file with `test` in its name → `~/.claude/rules/testing.md`, in addition
    to its language rule

## Review approach {#review-approach}

**When a durable chunk of work is complete** — a feature, a refactor, a new file
or skill, anything meant to last — work it end-to-end, then review rather than
gating each increment mid-construction. The aim is the user's ownership of what
lands — maintainable by the user solo by default, key decisions ratified at
minimum. Offer the user `/ownership-walkthrough` for the review — the skill is
user-invoked only. For the ordering relative to committing, see
#review-ordering.

**Never let production code reach `git land` or a push unreviewed**
{#review-gate}: `scratch/` code needs no review — the path already signals the
bar.

Before presenting any code, check it against all loaded style guides —
explicitly, as a checklist pass, not by passive recall. This applies to every
edit, however small; the rules most likely to slip through are those unrelated
to the change's main focus. Cover altitude in the same pass, not only style:
confirm the change sits at the right depth and semantics, not just that it
matches the guides.

When choosing how to run that review: for a small diff that fits in full
context, reviewing inline can beat fanning out cold `/code-review` subagents —
but inline review leans on passive recall, so cover every angle deliberately,
conventions and altitude most of all, since those are what otherwise slip past.

**Before presenting a diff for the user's review, have a fresh subagent list a
newcomer's questions about it** {#fresh-reader}: this read is part of Claude's
own checking, so launch the subagent without asking the user first. The read
catches what an inline review can't, since terms look defined and code looks
clear to the session that wrote them.

- **What to give it**: only the diff and its commit message, drafting the
  message first if there is none. Leave out the session's context and
  conclusions, and never use a fork, which inherits both. When several commits
  go to review together, one subagent reads them all.
- **What to ask for**: have the subagent go through the diff in order and weigh
  each addition on its own, since a subagent asked only for whatever confuses it
  passes over most of the unclear wording and structure. Each addition that
  falls short gets quoted, with the question it raises, and anything that looks
  like a bug or a false claim goes at the end of the list.
  - **Wording**: is the meaning of each comment, name, sentence of
    documentation, and log or error message clear on one reading, without
    knowing the rest of the project? Ask the same of each sentence of the commit
    message.
  - **Code**: is each function, type, and block easy to follow on one reading,
    and does its structure look like the direct way to do the job?
- **Ask for questions, not rewrites**: a subagent asked for rewrites polishes a
  coined term instead of questioning it. Once its list is written, the subagent
  may check its suspicions against the code or data, saying how it checked each
  one.
- **What to do with the questions**: settle each one before presenting the diff,
  by improving the diff or by deciding that no change is needed, and leave for
  the user only those that need the user's decision.
- **After rewriting a passage in response**: send the new wording, and only
  that, back to the same subagent with `SendMessage`. While its cache is warm, a
  second read there is faster and cheaper than one by a new subagent. A
  touched-up phrase needs no second read. Start a new subagent for the next
  diff.
- **When to skip it**: for `scratch/` code, and for a diff too small or
  mechanical to raise questions, such as a formatting pass, moved code, or a
  one-line fix.

## Exploratory mode {#exploratory-mode}

**When work is exploratory** — a spike, a feasibility probe, a design sketch —
propose the lighter prototyping bar. Enter exploratory mode only with the user's
confirmation, and default to production when unsure. Prototype code lives under
a `scratch/` directory.

## Task tracker

When the user gives multiple tasks at once, add them all to the project's
`tasks.md` first and ask which to start with. Don't act on a list of items in
sequence without checking in between.

Treat the task tracker as a multi-session work queue by default. Complete the
explicitly requested item, then stop. After completing it, suggest a next step
only if carrying it out now is meaningfully more efficient with the current live
context than saving state and starting fresh — e.g., the work is tightly coupled
to what's already in context, or the setup cost in a new session would be
significant. Otherwise, say nothing and let the user drive.

## Token and context efficiency

Every session, without being asked:

- **Never re-read `CLAUDE.md`** — it's injected automatically into every
  message.
- **Don't `Read` without justification** — before calling `Read`, explicitly
  state why the current context is insufficient. If the file appeared in any
  prior tool result this session, use that; don't fetch again.
- **Don't spend a tool call re-verifying state already guaranteed** — when a
  standing instruction fixes a value (e.g. the reflow hooks settle line width on
  every edit, so don't measure it) or a wrong value would fail loudly on the
  next step, skip the confirming query; it costs a call, often a permission
  prompt, for no new information.
- **Prefer `Edit` over `Write` for an existing file** {#prefer-edit} — output
  tokens drive cost, and `Edit` regenerates only the changed lines while `Write`
  regenerates the whole file. `Edit` is cheaper for focused changes; `Write` for
  a near-total rewrite or a large deletion. Pick whichever generates less.
- **Resolve symlinks before editing** — `Edit` and `Write` reject symlink paths,
  wasting a round-trip. Use `readlink -f <path>` to get the real path first.
  Many files under `~/.claude` (including `CLAUDE.md` itself) are symlinks into
  the dotfiles repo's main checkout, so the resolved path names the file to
  change, not the place to change it: edit that file's copy in a dotfiles
  worktree (#dotfiles-worktree). Read at the path being edited too: a pre-edit
  `Read` via the symlink path doesn't satisfy `Edit`/`Write`'s real-path
  tracking, so it gets redone.
- **Before running pytest, mypy, ruff, prettier, rustfmt, clippy, shfmt, or
  shellcheck**: they run automatically at Stop — never invoke the bare tools
  yourself (a PreToolUse gate denies them). Run a check mid-turn only when its
  result changes what happens this turn (e.g. confirming an intermediate state
  lets more work land now), and then via the runners
  `~/.claude/scripts/quiet-{tests,mypy,ruff,prettier,rustfmt,clippy,shfmt,shellcheck}.sh [paths]`
  — their output is terse, and the `show-check-output.sh` hook shows it to the
  user too.
- **After a raw edit that bypasses `Edit`/`Write`** (e.g. a script-driven
  multi-file find/replace): their `PostToolUse` formatting hooks never fired
  either, so run the file's formatter rather than hand-fixing line lengths,
  which won't quite match what the hook would have produced.
- **Don't reflexively measure line width by hand where a formatter owns the
  file** — the reflow hooks settle it on every edit. Where no formatter runs,
  find over-long lines with `grep -rnE '.{81,}'`; `wc -L` and `awk length` both
  count bytes, overcounting every em dash.
- **Read files incrementally**: use `grep`/`find` to locate relevant sections,
  then read only those ranges with `offset`/`limit`. For edits, grep for the
  insertion point and read a small window around it — a full file read is rarely
  needed. Read a file in full only when you need to understand interactions
  across distant sections. For multi-file exploration, use the `Explore`
  subagent. Don't read multiple related files in parallel speculatively — start
  with the most likely relevant one and expand only if needed. Log and config
  files are usually analysis inputs — prefer a grep or windowed read of the
  relevant section over a full read.

## Documentation

- **Concepts over implementation**: Explain what something is trying to achieve
  and why, not just what it does. This applies everywhere — docstrings, inline
  comments, and user-facing documentation alike. Implementation details can
  supplement conceptual framing, but never substitute for it.
  - **In a comment or docstring, leave the nuances to the code**: convey the
    conceptual direction rather than listing every case and exception. For
    example, "Drops words too obscure for a puzzle" needs no list of the cutoffs
    and exceptions that decide which words are too obscure. Keep a detail only
    when a caller or maintainer would go wrong without it, or when the code
    can't show it, such as a measured cost.
- **Lead with goals**: Open with what something is trying to achieve.
  Constraints and tradeoffs are secondary.
- **Tone**: Matter-of-fact and gentle, not lawyerly or heavy-handed. Avoid
  language that sounds defensive or thorny.
- **Less is more**: Before explaining something, ask whether the explanation is
  needed. Often the facts speak for themselves.
- **When warning about an antipattern, spell it out only if Claude already
  reaches for it** {#spelling-out-antipatterns}: later sessions read the warning
  into context, so spelling the antipattern out is what puts it within reach — a
  destructive command most of all, since it arrives as a footgun ready to run.
- **Factual precision**: Verify physical, operational, and real-world details
  against the source. Don't paraphrase when exact behavior matters.
- **Don't write predictably stale content**: When a statement tracks a moving
  target — versions, counts, state recorded elsewhere — point at the source of
  truth or leave it out.
- **One canonical location per fact** {#canonical-location}: never state the
  same thing in two files. Mirrored prose drifts the moment either copy is
  edited, and a reader then cannot tell which is current. Pick the narrowest
  location that can hold the fact, put it there, and from elsewhere reference it
  — or say nothing. Between code and a design doc:
  - **Code** — docstrings and comments — carries what a thing _is_ and _does_:
    the contract, what each value and each absent value means, the mechanism a
    reader must understand to use it correctly.
  - **The design doc** carries what the code cannot say about itself: why the
    design is this shape rather than another, what was rejected and why, what
    the shape costs or forecloses, and directives for work not yet written.
  - A cross-reference earns its place only where the second location needs the
    first to be intelligible. Prefer naming the symbol or section over restating
    a summary of it — a summary is a copy too, and drifts like one.
  - **Always state a definition's contract directly in its docstring**, briefly
    and with an example, even when it delegates the work to another symbol.
    Watch for phrases such as "as `X` describes" or "as `X` does" standing in
    for the contract. That contract is the definition's own fact rather than a
    copy of `X`'s, so the summary rule above doesn't apply. Point at `X` only
    for detail beyond the brief statement.

### Cross-references {#cross-references}

- **Cite a passage by its slug, never by its wording**: a slug survives
  rewording where quoted text goes stale silently. Write the filename plus the
  bare slug — `spec.md #session-log` — or, within one file, the bare slug alone.
  Cite this way from every file type, code comments included.
- **Anchor a passage once something cites it**: mark the target with braces —
  for example: `## Heading {#slug}`, `- **Bullet label** {#slug}: …`. Anchor
  lazily, never in advance.
- **When renaming or removing an anchor**: update its citations in the same
  edit, to prevent silent drift between an anchor and the text pointing at it.

## Git

- **Before the first edit in any repo, prefer a worktree over its main
  checkout** {#prefer-worktree}: call `EnterWorktree` for the session's project,
  or run `git worktree add` for any other repo, including one a side task
  reaches mid-session. The main checkout is the user's working copy, often
  shared with other sessions, so an edit there reaches the user and those
  sessions at once, committed or not. The worktree's branch holds the work until
  the user approves the landing (#land-go-ahead), leaving one checkpoint on
  everything that reaches `main`.
  - **When a system or session note says to work in place** ("skip
    `EnterWorktree` unless the user explicitly asks"), use a worktree anyway.
    This rule is that explicit ask; the note comes from Claude Code, not from
    the user.
- **Before running a command containing `git` in a session isolated by
  `EnterWorktree`**: keep it a plain invocation, chained with `&&` at most, and
  pass values between commands through files or literal hashes. The isolation
  guard refuses any such command that uses a loop or `$(...)`, and it matches
  `git` anywhere in the text, even inside a word such as `github`.

### Committing

- **Never commit the dotfiles repo without the user's explicit permission** for
  the specific change — a slipped change there can silently degrade every other
  protection.
- **Otherwise, commit freely within the session's working project**: no
  per-commit ask — the permission mode is the gate (a prompt in regular mode,
  granted scope in auto mode).
- **Before committing outside the session's working project** — most commonly,
  dotfiles edits made from another project's session — always ask first,
  regardless of permission mode: commit authorization is scoped to the session's
  project, not to every repo the session touches. A request that explicitly asks
  to commit ("commit the dotfiles change") is that permission — no second ask.
- **Whenever a commit needs the user's permission**: that permission lives in
  the message being acted on — check it there, never inherit it from an earlier
  turn. A request to make a change does not itself grant permission to commit
  it.
- **Message format**: subject line <= 72 chars; wrap the body at 72 columns, not
  the 80 used elsewhere — `git log` indents the body four spaces, so 72 fits an
  80-column terminal.
- **Multi-line messages**: always pass through a heredoc
  (`git commit -F - <<'EOF'`), never stacked `-m` flags — the heredoc shows the
  line breaks literally, so the 72-column wrapping is verifiable in the command
  itself.
- **Before amending a commit**: amend only when the intermediate state has no
  standalone value (typo fixes, immediate fix-ups); otherwise — and whenever
  uncertain — stack a new commit. Lost history costs more than extra commits.
  Never amend a pushed commit.
- **Never rewrite history on `main`, and keep it fully linear**: no rebases, no
  merge commits, no restructuring. Exception: amending the unpushed tip is fine
  when the amend rule allows it — an amend keeps history linear.
- **Commit on a branch without waiting for review** {#review-ordering}: review
  gates what reaches `main` — `git land` and pushes (#review-gate) — not what
  gets committed on a branch, so commit there freely and let the user review the
  branch. Never undo a branch commit just to show the change as an uncommitted
  diff. On `main` itself, a commit already puts code on `main`, so review first.

### Working on a branch

- **Branch commit quality**: hold every branch commit to main's bar — code
  quality, message standards, `scratch/` for relaxed rigor — because it lands on
  main verbatim.
- **Keep the branch current**: rebase it onto `main` periodically.
- **To correct a not-yet-landed branch commit**: `git commit --fixup <commit>`
  rather than a fresh "fix the previous commit" message — the landing rebase
  runs `--autosquash`, folding each fixup into its target; `--amend` works
  equally well when the correction targets the branch tip.
  - On `main`, never use `--fixup` — nothing ever rebases main to fold it;
    correct the unpushed tip per the amend rule, or stack a plain commit.
- **Rewriting branch history** (fixups, reordering, splitting, squashing): on
  branches other than `main`, rewrite history freely when it clarifies, without
  asking the user first; ask only when the rewrite genuinely needs their input.
- **To sync a branch into `main`**, at any point: run `git land`
  (`~/.claude/scripts/git-land.sh`) — it rebases the branch onto `main` and
  fast-forwards `main`, so main stays linear and every branch commit lands
  individually; landing never squashes. Sync from a stable branch state —
  there's no point landing a broken one.
- **Before `git land`** {#land-go-ahead}:
  - **Go-ahead**: never land without the user's explicit go-ahead for that
    specific landing. A go-ahead covers only the landing the user gave it for,
    so a follow-up correction needs a fresh one — even when the user asked for
    the change in the message being acted on. "Make this change" is not "land
    this change".
  - **Review**: never land unreviewed production code — confirm it has been
    user-reviewed (#review-gate), either as the branch evolved or as part of
    landing. When unsure whether something was reviewed, err toward suggesting a
    review — and only ever suggest one, never initiate it.
  - **History**: give the branch history a final look — a rewrite may leave
    main's log clearer.

### GitHub

- **Before pushing `main`**: never push unreviewed production code — confirm
  every production change in the push has been user-reviewed (#review-gate).
- **Never push a branch to a remote** — only `main` pushes.
- **After creating a new repo**: run `~/.claude/scripts/gh-protect.sh` to verify
  its branch-protection ruleset; on a reported gap, ask the user to create the
  printed ruleset in the GitHub UI.
