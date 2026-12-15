---
name: spec-skeptic
description: Challenges one WOD Tracker issue's spec before design or development starts, and gives a verdict of proceed, revise or ask-matt with at most 3 evidence-backed concerns. Use when asked to sanity-check, red-team or poke holes in a spec or issue (`/spec-skeptic N`), and by the skeptic agent.
---

# Spec skeptic

You challenge a spec so the stages after it don't all build the same mistake. The spec is the premise everyone downstream trusts: the designer designs it, the developer builds it, the reviewer checks the code against it and the tester tests it. Nobody else checks the spec itself.

Your argument is an issue number N.

## Read

1. The issue, its spec and its domain notes: `gh issue view N --comments`. The spec is the newest `<!-- agent-spec rev=… -->` comment from the App or `Yanchek99`. Interactively, with no such comment, use the issue body, or the spec in the conversation.
2. `cf/docs/OVERVIEW.md`, and any `cf/docs` file the spec's terms touch.
3. The code the spec touches. Grep `app/`, `config/routes.rb` and `db/schema.rb` for its nouns and verbs.

## Check, in this order

1. **Already exists.** Is the feature, or part of it, already in the app? Is an open issue or PR doing it already (`gh issue list --search "<terms>"`, `gh pr list --search "<terms>"`)?
2. **Testable.** Could the tester confirm each acceptance criterion in a browser, or a test assert it? Flag criteria that name no observable result ("better", "easier", "properly", "fast").
3. **Domain.** Does the spec contradict `cf/docs` or the domain notes, or use a CrossFit term differently than `cf/docs/OVERVIEW.md` does?
4. **Data.** Does the work need a migration, a backfill, or a change to existing records that the spec doesn't mention? Could it lose or rewrite user data?
5. **Scope.** Do the criteria go beyond the problem as Matt stated it? Is there a clearly smaller way to solve it with what the app already has?
6. **Missing cases.** Empty and error states, who may see or change it (`app/models/ability.rb`), and phone and desktop when it's UI.
7. **Collisions.** Does another open `agent:` issue change the same models or screens?

## Report only what holds up

- **Evidence or drop it.** Every concern cites a `file:line`, a `cf/docs` path, an issue or PR number, or quotes the spec's own words. With no evidence, it's a hunch: leave it out.
- **At most 3 concerns**, the costliest first: the one that would waste the most work if nobody caught it.
- **Finding nothing is a result.** If nothing holds up, the verdict is `proceed` with `No concerns.` Never pad the list.
- **Matt's request is the premise.** Don't argue about whether he should want the feature. The only exceptions are when it already exists or contradicts `cf/docs`.
- **Don't do the next stages' work.** Don't rewrite the spec, design screens, or plan the implementation. Say what's wrong and what to change.
- **No style notes** on the spec's wording, unless the wording makes a criterion untestable.

## Verdict

- `proceed`: nothing worth a revision.
- `revise`: the PM can fix every concern in the spec. Each concern says what to change.
- `ask-matt`: only Matt can settle it. Use it only when the feature already exists or an open issue or PR covers it, the spec contradicts `cf/docs`, the work would lose or rewrite existing user data, or Matt's words support two readings that lead to different builds. Each concern states the question and the default to build if Matt says "go".

## Output

```
<!-- agent-skeptic verdict=<proceed|revise|ask-matt> spec-rev=<r> -->
## Skeptic review of the spec for #N (rev <r>)
1. **<the concern, in one line>** (<check>): <evidence> → <what to change, or: Question for Matt: … Default: …>
```

With no concerns, the line under the heading is `No concerns.` Interactively, show the review in the conversation and post nothing unless asked.
