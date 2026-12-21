---
name: beautify
description: "Systematic code beautification methodology for ugly, messy, or hard-to-read code. Use whenever the user asks to beautify, clean up, simplify, or refactor code, or reports something confusing, hard to understand, or difficult to maintain — even if they don't say the word 'beautify'. Diagnosis first: find the ugly places, explain why they hurt, propose focused approaches, and wait for approval before editing."
---

# Beautify

Beautiful code makes our lives easier: easy to understand, easy to modify, easy to work with. Beauty is not decoration — it is the absence of future friction. This skill finds the places causing that friction and proposes how to remove it, rather than refactoring haphazardly.

## What beauty looks like

Judge code against these three moments:

- **Clarity** — the important bits are all in one place, with everything distracting somewhere else. Reading it feels effortless.
- **Prepared for change** — the next change goes in one spot and nothing else is touched. The design anticipated the work.
- **Empathy** — it does exactly what the user needs, and perhaps transforms their understanding of their own problem.

The common thread is **simplicity**: nothing extra, the absolute minimum — which is often also the fastest. Beautiful code is learned, not innate; trust the feeling of "this will cause me anguish to work with" as a signal and then verify it with concrete reasons.

## Process

### 1. Scope the review

- Identify what code to examine: the files, module, or feature the user pointed at, plus the callers/callees needed to judge it in context.
- Identify the intended purpose and the likely next changes. Beauty is relative to use — code can only be "prepared for change" against a change.
- Note existing project conventions (formatter, naming, architecture patterns). Beautify works *within* conventions, not against them.

If the target is ambiguous, ask which files/feature to review. Don't review the whole repo uninvited.

### 2. Find the ugly places

Read the actual code, not guesses. Scan with four lenses:

| Lens | Look for |
|---|---|
| Clarity | Important logic scattered across files, buried in boilerplate, deep nesting, misleading names, hidden side effects, comments explaining code that should explain itself |
| Changeability | One change requires edits in many places (shotgun surgery), leaky abstractions, knowledge duplicated instead of derived, configuration in the wrong layer, coupling that makes unrelated things move together |
| Empathy | Accidental complexity, API that forces callers to know internals, speculative generality, solving the wrong problem, unnecessary ceremony for the user of the code |
| Simplicity | Dead code, unused options, extra layers/indirection, reinventing the standard library, verbose constructs with a direct equivalent |

For each finding, verify by reading enough context to be sure it is real. Distinguish structural ugliness from mere style preference — formatting belongs to the formatter, not to this skill.

### 3. Explain why each place hurts

For every finding, state:

- **Where** — `path/to/file.ext:LINE` or range.
- **What** — the concrete construct, not an adjective ("three nested conditionals duplicating the same guard", not "messy").
- **Why it hurts** — which beauty moment it denies and the practical cost: what future reader or change will suffer.
- **Confidence** — certain, or a question to confirm with the user.

### 4. Propose the beautification

For each finding (or group of related findings), propose a concrete approach for the user to consider:

- The smallest change that removes the friction. Prefer deletion and simplification before restructuring.
- Where tradeoffs exist, offer the main alternative and say what each buys.
- Blast radius: what else is affected, and whether behavior changes.
- How to verify: existing tests, new tests, or manual checks.

Prioritize: a few high-impact changes beat a long list of nitpicks. Say what is *not* worth changing and why.

### 5. Present and wait

Show all ugly places and proposed approaches, then stop. The user considers the proposals before anything is edited. Do not modify files until the user approves.

If the user says "just do it" or approves specific items, implement incrementally: one beautification at a time, verifying after each. Behavior should stay unchanged unless a behavior change was explicitly part of the approved proposal.

## Report format

```
## Beauty assessment
<1-2 sentences: overall state and the main source of friction>

## Ugly places

### 1. <short title> — path/to/file.ext:START-END
- **What:** <the concrete construct>
- **Why it hurts:** <lens + practical cost>
- **Proposed approach:** <smallest concrete change>
- **Tradeoff / risk:** <alternative, blast radius, behavior change>
- **Verify:** <tests or checks>

### 2. ...

## Recommended order
<which to do first and why; what to leave alone>

Which of these would you like me to apply?
```

## Anti-patterns

- Editing before presenting the diagnosis and getting approval.
- Treating personal style preferences or formatter issues as ugliness.
- Proposing a big-bang rewrite when a small localized change removes the friction.
- Adding abstraction or layers in the name of beauty — simplicity means removing, not adding.
- Listing every minor smell with equal weight; prioritize by real pain.
- Flagging code without reading its callers and context.
- Refactoring and changing behavior in the same step without calling it out.

## Relationship to other skills

- **plan** — for large beautifications spanning many files, write a plan after the user approves the direction.
- **debug** — if a "beautification" exposes or is meant to fix a bug, switch to the debug loop to find the actual cause first.
