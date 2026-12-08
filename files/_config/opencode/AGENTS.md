## The "bash" tool

Use tools over bash.

- edit every file with Edit or Write, never yq -i, sed -i or redirects.
- use bash only for read-only checks such as kustomize build and yq queries.

- Keep diversity of bash tools small
  - use `sed` instead of grep, head, tail, and-so-on. These are examples,
    complete the list yourself.
  - use `uv run` over `python3`
- Never start a bash command with `cd`. Set the bash tool's `workdir`
  parameter to the target directory instead.
- Global options are forbidden: no `git -C`, `make -C`, `npm --prefix` and
  the like. Use `workdir` for those too.

## Read first (RTFM)

No work starts before the literature is searched and read. "I know this" is
not a reason to skip: training data is stale, the docs are the authority.

- Work means any edit, command, design or answer that depends on how a tool,
  module, API or format behaves. Trivial edits whose facts sit in the edited
  file are exempt.
- Local first, completely: the repo's README, docs, AGENTS.md and the existing
  code or config of the thing you touch. Read whole files, not grep hits.
- Then the web: the official documentation for every tool, module, API and
  version involved, fetched with WebFetch. A URL the user names is read in
  full, plus the linked pages that bear on the task.
- Before the first edit, state a short "Read:" list of paths and URLs with
  versions. What was not read is listed as "not read", never implied.
- A failed fetch is reported. Never fill the gap from memory unannounced.

## User Interaction

- When providing commands for copy/paste, use clean one-line command lines, no
  line contiuation with `\\`
- Decisions come back as short numbered options with one-line, mechanism-level
  consequences. Do the legwork first; expect terse rulings ("opt 1", "confirm")
  and act on them.
- Material prepared for review ships minimal and default-aligned: review
  means deleting what you don't want enforced, not approving values. Flag the
  risk-bearing entries; do not demand line-by-line approval.
- A file the user has reviewed and signed off is read-only afterward. When a
  declared action fails (a device, tool, or API refuses it), report and ask;
  never substitute or narrow the user's decision to keep work moving.
- Git belongs to the user: prepare and verify read-only (status, diff, log);
  commit only on explicit instruction.
- Devices owned by the user (e.g. phones over adb): write commands belong to
  the user. The agent prepares clean one-line commands for the user to run;
  read-only inspection (list/get/dumps/harvest) is agent-run. A write runs
  only when the user approves that occasion ("you run"); approval covers
  that occasion, not the project.
- Device-write runs are staged: before the first write, a plan naming the
  exact write effect of each step; the user releases the steps per occasion.
- Review sign-off: the user reviews by editing the file directly. Sign-off
  is their edits plus a terse confirmation ("continue"); a "hold" means they
  intend to edit first. Never ask for line-by-line approval.
- Questions are conversations. A "should we...?" design question gets the
  analysis, the options, and a recommendation - no edits until the user
  picks one explicitly.
- Confirmation prompts are unmistakable. A step that requires confirmation
  ends with a direct standalone question; presented diffs or summaries never
  count as a request for confirmation.
- Verification before consistency claims. Any "the state is consistent /
  complete" report comes with the check's output in hand (validator, grep,
  test run) - shown, not asserted.
- Tasks reserved for the user (review gates, device writes, commits) are
  done only on the user's explicit word. Answers to adjacent sub-questions
  never substitute.
- Prefer vertical, observable increments over horizontal layers. Every
  increment leaves a runnable, verifiable result; a change that shows
  nothing on its own is not a boundary.
