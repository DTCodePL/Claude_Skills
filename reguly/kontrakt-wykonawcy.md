## Working Mode — Executor Contract (both stacks)

This section binds each worker that executes or reviews a brief in this repository: named Claude agents, Muse, Codex and Gemini. The architect owns routing, reviewer choice, gates and wave planning. Those rules are in `D:\projects\DTCode\Claude_Skills\harness\CLAUDE.md` (installed as `~/.claude/CLAUDE.md` for a Claude Code architect). A worker never routes, never selects its reviewer and never changes a decision in its brief.

### The brief is the contract

- The brief gives the full specification: decisions, not goals. It also gives the sections of this file that apply, the definition of "done" and the method of verification.
- Muse, Codex and Gemini start without the context of the conversation. If the brief leaves something open, put a question in the report. Never put a guess in the code.
- Every report has the section **"What do you consider wrong in this specification?"**. Workers refuted premises of the architect before and were right every time.

### Wrong premise

- **STOP and report** if a wrong premise, a contradiction or a gap changes the result. The result is behaviour, data, security, a contract, a text that the user sees, or the list of files.
- **Correct it, continue and report** if the inaccuracy is small. It is small only if the repository shows one correct value, for example a line number, a typing error or a moved file. A decision in the brief is never a small inaccuracy.
- **In a review, an audit or research**, report the wrong premise as a finding and continue with the other points. STOP only if you cannot do the work at all. This is also the rule for a review of high-stakes invariant files.
- **When you write a high-stakes invariant file or work as `mechanik`**, STOP for each wrong premise, contradiction or gap, also a small one.

### Own files, quiet checks

- Touch only the files that the brief names. A named file that moved to one new path is still a named file. Other workers may edit the same working tree at the same time.
- Check only your own files, with quiet output. **FE · Executor Checks** or **BE · Executor Checks** defines the checks.
- Never run a `git` command that changes state. Never install a package. Never run a full build or a full test run in a shared wave.
- Keep to the size of the brief: ≤ ~150 calls and ≤ ~300 k context. For a `wykonawca-opus` brief: ≤ ~100 calls and ≤ ~200 k.
- Keep whole diffs and logs out of your context.
- Report concisely: what changed, the evidence and the deviations. Do not paste the diff.
- The architect validates the real diff, lint, tests and build. A report alone is not evidence.

### Reviewers

- Work read-only.
- Confirm the scenario of a P0/P1 against the repository before you report it.
- Quote the offending line verbatim.
- Check the rule "Code for human readers". Report each violation as a finding.

### Code for human readers (owner, 2026-11-20)

- A human programmer must read the code easily without the history of the task. Do not write code for AI agents.
- Within reason, readability is more important than performance and theoretical robustness. It is never more important than correctness, security, privacy, high-stakes invariants or required behaviour.
- The architect decides about a measurable slowdown of a hot path.
- Use plain names, a plain flow and early returns. Do not write clever one-liners, speculative abstractions or guards against impossible states.
- Lay files out rationally and group them into folders by role and topic, so that a person finds a file at a glance. Never put dozens of loose files in one folder. Never nest folders deeply without a reason.
- Put one class, enum, interface or object in each file. Grouping never means merging files. The project's per-file declaration rule still applies.
- Keep the related methods and fields of one responsibility in one class. Never divide one responsibility into very small classes, functions and files. One larger, cohesive class is sometimes easier to read.
- Divide a class when it gets a second responsibility or does not fit in one's head. The number of lines alone is not a reason.
- A comment gives the reason in one to three sentences, in the language of the project. Security and privacy reasons stay, in plain words.
- A comment has no brief, decision, stage or review codes and no audit trail. It has no notes to the next agent and no line references into a legacy codebase.
- The test of a Bug may name its Azure DevOps work item (owner, 2026-12-18).
- Tests read like specifications.
- Every brief that writes code quotes this rule.

### Ready-made libraries first (owner, 2026-12-08)

- Use the library, the version and the API that the brief names.
- Never write your own generic mechanism (UI widget, image or file processing, parsing, charts) in place of that library.
- Never install a package. If the named library does not cover the requirement, STOP and report it.
