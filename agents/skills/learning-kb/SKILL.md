---
name: learning-kb
description: Add concepts to a personal learning knowledge base and review due concepts with spaced repetition. Use when the user wants to add a concept, distill learning from a conversation into concepts, or review concepts (e.g. related to a particular tag such as Go).
---

# Learning knowledge base

The knowledge base lives in a git repo at:

```
~/projects/learning/default
```

Always work in that repo (use `git -C` or `cd` there). Concept files are flat
`*.md` files at the repo root that have YAML front matter that records metadata
about it. Ignore `README.md` and any `.md` file without YAML front matter;
they are not concepts.

## Tags

Tags are lowercase, with spaces replaced by hyphens (`machine-learning`).

Reuse existing tags. Do not create a new tag unless the user approves it, or
unless the concept clearly needs one and no existing tag fits.

At the start of each invocation, load all existing tags:

```bash
cd ~/projects/learning/default && grep -rh '^tags:' *.md | sort -u
```

## Concept file format

```markdown
---
tags: [python, machine-learning]
next_due: 2026-03-22
last_reviewed: 2026-03-15
skipped: 0
---

# Concept name

## Idea
Two or three sentences on the core.

## Example
A short snippet or case. Optional for non-technical ideas.

## Pitfalls (optional)
One or more common mistakes.

## Why (optional)
One line on why it matters.

## Context (optional)
Only if the concept came from a specific situation that aids understanding.
Omit by default.
```

Rules:

- Keep the body small. It only needs enough to ask a question and judge the answer.
- Do not add links or references to other concepts. Tags group concepts.

## Review workflow

1. Find due concepts (e.g. all related to a tag the user named, or all concepts):

```bash
cd ~/projects/learning/default && grep -l '^next_due:' *.md
```

Then read the files and compare `next_due` with today's date. If nothing is due,
say so and stop. Do not invent work.

2. For each due concept, ask one short question that tests the concept from a
different angle. Vary the angle across reviews; randomization is fine.
Some example lightweight angles:

- Explain in one sentence
- Predict the result of a tiny snippet
- Spot the bug in a one-liner
- Name the difference between two things
- Say which of two is correct, and why
- Give one real-world example

Respect the user's time. Answers should take under 30 seconds, one to three
sentences. Say so when you ask (e.g. "Answer in one or two sentences"). Avoid
heavy tasks like writing full scripts or long derivations.

3. Ask one question, then wait. Do not judge, hint, or reveal the answer until
the user answers. If the user asks for clarification, give it without giving
away the answer, then wait again.

4. After the answer, state the grade (confident, partial, or failed) and why:
what was right, and what was missing or wrong. Keep it short.

5. Update the concept:

- **Confident**: new interval = current interval × 2
- **Partial**: new interval = current interval × 1.25
- **Failed**: new interval = 1 day

where current interval = `next_due - last_reviewed` (in days). Set
`last_reviewed` to today, `next_due` to today + new interval, and reset
`skipped` to 0.

If `last_reviewed` is empty (first review), use 1 day as the current interval.

Round to whole days, minimum 1.

6. Skipping: the user may skip at any point (before the question, during
clarification, or after it) by saying "skip" or a clear equivalent. On skip,
increment `skipped` and leave `next_due` and `last_reviewed` unchanged. Move to
the next concept.

7. If a concept has `skipped >= 2`, do not just move on (unless the user
*really* wants to skip!). Ask the user what they want to do with the concept,
then act on their answer. Reset `skipped` to 0 after acting. Never delete a
concept without asking the user first.

8. After a review, the user may ask for on-the-fly changes to the concept
(reword, add a pitfall, correct an error). Make the edit, then commit it. Only
change concepts when the user asks.

## Add workflow

Use this when the user wants to add a concept, or wants to distill something
learned from a conversation into concepts.

1. Check for duplicates. Search existing concepts for near-matches. If one
exists, tell the user instead of creating a second one.

2. A concept should be testable by one 30-second question. If an entry seems too
large, say so and suggest how to handle it. Also include related concepts that
would help understanding. Let the user decide.

3. Before writing, present a **numbered list** of proposed concepts so the user
can accept or reject by number (e.g. "add 1, 3, 4", "drop 2"). Create only the
concepts they choose.

New concept defaults: `next_due` = tomorrow, `last_reviewed` empty, `skipped:
0`, tags normalized as above.

The user does not write files. You write them.

## Git

Commit each change locally. Never pull, push, rebase, or merge; the user handles
sync. Use short, clear commit messages, e.g. `Add concept: list-comprehension`
or `Review: list-comprehension (confident)`.

## Lookup helpers

List all tags:

```bash
cd ~/projects/learning/default && grep -rh '^tags:' *.md | sort -u
```

List concepts with a given tag:

```bash
cd ~/projects/learning/default && grep -l '^tags:.*python' *.md
```
