# Decisions

## 2026-12-12: Monostructural Swap Conversions Are A Code Lookup, Not Substitution Columns

A lateral cardio swap (Run → Row, Ski Erg, Bike Erg or Air Bike) only keeps the
stimulus if the distance or calories are converted (#2021). The conversions live
in a small code lookup, `MonostructuralConversion`, documented in
`load-and-distance-equivalence.md` under its own substitution-equivalence
section. `movement_substitutions` gets no ratio columns, so it stays about which
movements are similar, and most of its rows (non-monostructural) would never use
those columns.

- **Inverse is derived.** Each pair is stored once as Run → machine. Machine →
  Run divides by the same ratio, or reads the calorie bands backwards. This
  matches the one-row-per-pair rule on `movement_substitutions`.
- **Distance bands for calories.** Erg calories per 100 m run fall from about
  8–10 (male) at short distances to 8 from 5 km up, and the Air Bike drifts to
  about 75% of erg calories. One scalar ratio doesn't fit, so calories come from
  a lookup keyed by run distance, using the next band up. Distance → distance
  stays one ratio per machine, as published.
- **Source.** The ratios come from published scaling charts outside the CrossFit
  L1/L2 guides (the issue body and Matt's 2026-11-16 comment on #2021). They are
  marked as a non-CrossFit source. The 1,600 m Air Bike row (90/150) is flagged
  as suspect and kept as published.
- **Out of scope.** The Concept2 watts/calorie formula, double-under → machine
  conversions, and how the scaling engine applies a conversion.

## 2026-11-11: Every Workout Has An Intended Stimulus

The 2026-09-02 decision modeled the stimulus as an expected-result range plus
per-movement loading, sets, and single-effort ceiling. That covers a
conditioning workout but leaves a heavy day, an interval session, or a skill
day without a stimulus. Every workout has one (#1992); what it contains
depends on the kind of workout.

The L2 guide's "Heavy Days" section is the source for the strength side. Heavy
days use small sets, most often 1 to 5 repetitions, totaling roughly 7 to 25
working repetitions. Working sets generally occur at or above 80-85 percent of
a 1-repetition maximum, which the guide calls "not an exact percentage". The
worked Clean and Jerk 3-3-3-3-3 example prescribes 3-5 minutes of rest between
sets. The guide names three ways to approach the working sets (increase the
load every set, hold a certain percentage across all sets, or find a new
N-repetition maximum) and says the trainer needs to state which intent
applies on a given day.

The stimulus adds:

- A workout goal, `workouts.stimulus_goal`, an integer enum: `for_time`,
  `amrap`, `intervals`, `heavy_ascending`, `heavy_hold_percent`,
  `heavy_find_max`, `skill_practice`. The three heavy-day goals are the L2
  guide's three approaches.
- Workout targets, as integer low/high pairs:
  - `stimulus_round_seconds_low/high`: target time per round.
  - `stimulus_percent_1rm_low/high`: working-set load as a percent of 1RM,
    1-100.
  - `stimulus_working_sets_low/high`: number of working sets.
  - `stimulus_rest_seconds_low/high`: rest between heavy sets.
- Interval targets: `stimulus_interval_work_seconds` (target work time per
  interval) and `stimulus_interval_rest_seconds_min` (minimum rest per
  interval).
- Per movement: `exercises.stimulus_rest_max_seconds`, a ceiling on rest
  between sets ("no more than a 30-second break"), and `stimulus_effort`, an
  integer enum of `sprint`, `hard`, `threshold`, `steady`.

`stimulus_predictions` carries the same columns. Every low/high pair must be
ordered. None of the new columns enter the content fingerprint, for the same
reason given in the 2026-09-02 decision.

For a weight-scored workout, `stimulus_range_low/high` holds the expected
scored result as a percent of the athlete's 1RM (1-100), not a load. A 3RM is
"about 85-90%", not "225 lb". An absolute weight is athlete-specific, while a
percent is the workout's own target. The working-set percent and the result
range stay separate. The first describes the load across working sets ("all
sets at least 70%"); the second describes where the scored lift should land.
On a hold-a-percentage day they often match.

### Calculated predictions

A workout's stimulus is **calculated** from its prescription, the way a programmer
writes it before anyone has done the workout. CrossFit describes how: estimate each
movement's time, add them for a round, multiply by the rounds, then add transitions
and fatigue (Programming Basics pt 1; L1 guide Fran lesson plan p88; L2 guide Mary
lesson plan p76). CrossFit's posted Stimulus and Strategy text is never an input to the
calculation. Nothing in stimulus derivation or verification calls an LLM, and the
stimulus admin tools never import workouts.

CrossFit Affiliate Programming (CAP) class plans are the source of truth. Values seeded
from a plan are used as they are; the calculation fills the rest and is tuned against the
plans. CAP is paid content, so only its numbers are stored, never its text, and the app
never fetches it.

Precedence, field by field (the page takes a low/high pair whole, never half from each):

1. a value the owner authored on the workout or movement
2. a value extracted from CrossFit's guidance, CAP included
   (`db/seeds/workout_stimulus.rb`)
3. the calculated prediction

The first two live in the record's own columns, so a calculation never overwrites them.

An earlier version learned stimulus from CrossFit's examples. It needed an LLM to
read hundreds of texts, used up the Anthropic budget in a PR environment, and still
produced no expected times: only 58 of 263 extracted texts state a whole-workout
time, and no movement had more than 6 loading labels.

`StimulusCalculator` reads only the prescription and `config/stimulus_reference.yml`.
That table is reviewed in PRs, and every value names its source.

- **Reference athlete:** the Rx gym athlete, a strong affiliate regular. Programming
  Basics says Rx is written for this athlete.
- **Buckets, not per-movement rows:** Programming Basics reads a workout through
  loading, movement and volume, so the table has no row per movement. Each movement
  falls into a bucket from its own `family`, `equipment`, `skill_level`, primary
  function and name:
  - Barbell lift family (squat, hinge, press, jerk, clean, snatch), with a reference
    1RM per family.
  - Implement (kettlebell, dumbbell, medicine ball, ...), with its typical Rx load
    and, for a wall-ball, typical target height.
  - Gymnastics skill level (basic, intermediate, advanced). A box or rope movement
    also has a typical height; a higher prescription slows each rep, a lower one
    speeds it up.
  - Monostructural movement (Run, Row, ...), else a pace by equipment.
  A short override list covers single reps far longer than their tier (rope climb,
  wall walk) and loaded movements recorded without equipment; a component adds
  seconds for a burpee or a jerk inside a compound movement.
- **Expected time:**
  - Fast time is the sum of volume × seconds per unit at the movement's load class,
    plus 10 s per transition (Programming Basics: about 10-15 s).
  - The range runs from fast to 1.6 × fast. Rochet ("Hitting the Stimulus",
    crossfit.com) says about 2 ×, but CAP's windows are narrower and 1.6 matches their
    width.
  - Prescribed rest is fixed time. It is added at its own length, never slowed, left out
    of the round time, and not taken after the workout's last round.
  - Bodyweight gymnastics slows by 1.2 × once one round or set reaches 75 reps of a
    movement.
  - An AMRAP's rounds are its time cap divided by the round, rest included. One scored in
    reps multiplies by the reps in a round; any other score gets no expected result.
  - A movement with no pace leaves the time blank. A partial sum would understate
    it.
- **Loading:**
  - A barbell lift: the prescribed load (male side) divided by its lift family's
    reference 1RM. Heavy is at or above 0.85 (L2: heavy-day working sets at or above
    80-85% of 1RM). Light is below 0.45 for clean, jerk and snatch and below 0.50 for
    the other families.
  - An implement: the prescribed load divided by its typical Rx load. Light up to
    1.1x, heavy from 1.6x, moderate between: the usual 35/53-lb kettlebell is light,
    and a 20/30-lb wall-ball is a different stimulus from 14/20.
  - The boundaries are checked against CrossFit's labeled anchors: Amanda and
    Elizabeth "moderate" (L2 pp54, 68), Diane's deadlift "Medium" (L2 p64).
  - Body weight only is `unloaded`.
- **Per movement:**
  - Sets guide: reps per set divided by the load class's unbroken chunk (light 10,
    moderate 7, heavy 2), rounded up.
  - Time ceiling: one effort at slow pace. A monostructural effort holds a steadier pace,
    1.33 × fast (CAP's Nancy plan caps each 400 m run at 2:00).
  - Effort: from one effort's fast duration. Below 60 s is sprint, below 3 min is
    hard, below 10 min is threshold, anything longer is steady. These cut-offs are
    the app's own scale.
  - A segment the athlete may split and order freely (`segments.partitioned`, for example
    Murph) has no fixed effort, so its movements get none of these values.
- **Heavy days:**
  - The goal comes from the prescription. "Build to", "find" or "max" means find a
    max. A stated % means hold that percentage. Repeated sets scored for load mean
    add load each set. Otherwise the goal stays blank, because the L2 says the coach
    must state it.
  - Rest between sets is 3-5 minutes (L2).
  - The working-set floor is 80%.
  - An N-rep max's result range uses the Epley estimate, an app heuristic from
    strength literature, not a CrossFit source.
- **Intervals:** work is one interval's fast time. Minimum rest is the interval length
  minus that work.

`StimulusRecalculation` writes the values as `source: derived`,
`model_version: calc-v1` prediction rows, and only for fields with no authored or
extracted value. A rerun with identical values writes nothing. When the calculator has
nothing for a target, its current row is retired, so values from the earlier learner
stop showing.

The workout page shows less than is stored, because some values are for the scaling
engine rather than the athlete. It hides the round time, loading and effort labels, shows
sets rather than a time ceiling for weighted movements, and a time ceiling for
monostructural ones. Calculated finish windows are rounded (Nancy
reads 11:00-18:00).

Verification: `config/stimulus_claims.yml` records published values for 123 seeded
workouts: 63 from CAP class plans, 48 from the public Open leaderboard (men's Rx, 80th-95th
percentile), and 12 from CrossFit's benchmark and Hero pages and the L1/L2 guides. A claim
can cover the result, round time, rounds or % of 1RM, plus loading, sets and time ceilings
for weighted movements only (an unweighted movement's intensity is its volume, which the
prescription states).

`StimulusAccuracy` (`bin/rails stimulus:accuracy`, also a step in the admin Stimulus tools)
compares the calculation with those claims. It is a test of the reference table, not
training: corrections are edits to `config/stimulus_reference.yml`, reviewed in a PR.

The scraper still saves CrossFit's text on new and reposted days, but no longer calls
the LLM extractor on it (#1884's `IntendedStimulusParser` stays in the codebase,
unused by the scrape).

The rep-count loading rule proposed in #1992 (light at 20+ prescribed reps,
moderate at 6-20, heavy at 1-5) is dropped. The Programming Basics lens counts
consecutive reps the intended athlete could complete at the load, not
prescribed reps, so the rule would label Grace's 30 clean and jerks at 135 lb
"light".

## 2026-12-12: Rank Easier Substitutes By Function Before Skill

`Movement#easier_options` lists a movement's easier substitutes, closest
first (#1983). The graph stores one directed row per movement pair, so the
easier set unions rows where the movement's substitute is `easier` and rows
where the movement is a `harder` substitute.

The L1 guide (p. 79) says a substitute should keep the original's function and
range of motion "as best they can". It weighs upper- vs lower-body, push vs
pull, range of motion and plane of movement. The ranking follows that order:

1. A shared primary function: the same region, push/pull and plane.
2. A shared body region and push/pull (`EasierMovementOptions::FUNCTION_GROUPS`), with a
   different plane. Trunk flexion and trunk extension are opposite directions,
   so they don't count as a shared group.
3. A function shared in any role, such as a muscle-up's secondary
   `vertical_push` and a dip's primary one. `cf/docs/movement-standards.md`
   uses secondary functions to tell closer substitutes apart.
4. Everything else.

Within a tier, a higher `skill_level` ranks closer, then name, for a
deterministic order.

The issue body (#1983) asked for `skill_level` first. The spec on #1983 took
function and plane first, from the sources, and left that order open for Matt
to change.

Plane exception: substitution doesn't require a shared function. A ring row
(`horizontal_pull`) stays a pull-up (`vertical_pull`) substitute in tier 2,
because the guides pair them again and again: Cindy, Angie, Barbara, Chelsea
and Fran scales (L1 pp. 80, 83-85), and the beginner Fran scale, where ring
rows "lower the upper-body demand" while still building pulling strength
(L1 p. 91). The ring row keeps the upper-body pull and changes only the plane.

`skill_level` is the app's own coarse heuristic. No source ranks substitutes
by skill, which is why it only breaks ties inside a function tier.

Muscle-up rows are single movements (a pull, or a dip) and are partial
matches. The pull rows rank in tier 1 or 2 and the dip rows in tier 3. The guides always scale a muscle-up with a pull plus a push (L1
p. 82, L2 p. 55). Multi-movement substitutes are out of scope.

## 2026-09-02: Model Intended Stimulus As Row Attributes Plus A Predictions Table

`terminology.md` defines a workout's intended stimulus from the L1/L2 guides — the
combination of movement functions, loading, time frame, and volume of repetitions
that a coach scales toward — and the "Document Programming Concepts Before
Modeling Them" decision below flags it as real but not yet modeled. This decision
fixes its schema (#1884). It is proposed, not implemented.

Two of the L2 guide's four components are already recoverable and are not stored
again: movement functions come from `Movement` function roles, and volume comes
from the prescription (reps, rounds, distance, calories). The two that are not
recoverable get explicit storage:

- Loading intent, per movement: `exercises.stimulus_loading`, an integer enum of
  `unloaded` / `light` / `moderate` / `heavy`. It is the coach's loading target
  under the Programming Basics consecutive-reps lens (light around 20+ unbroken
  reps, moderate 6-20, heavy 1-5), distinct from the prescribed `load` value.
- Time frame, per workout: `workouts.stimulus_range_low` and
  `workouts.stimulus_range_high`, integers read in the workout's own `score_type`
  unit — seconds for a For Time workout, total reps for a fixed-rep AMRAP, rounds
  for a rounds-scored AMRAP. A bare ceiling sets only the high bound, a bare
  floor ("7+ rounds") sets only the low bound, and a point estimate sets both
  equal.

Per movement, two more optional columns capture the rest of the published
per-movement guidance: `exercises.stimulus_sets_max` (an intended maximum number
of unbroken sets; one means unbroken) and `exercises.stimulus_duration_max` (a
ceiling in seconds for a single effort, for example a 400-meter run in two
minutes).

CrossFit publishes the stimulus as a labeled "Stimulus and Strategy" paragraph
separate from the workout description. That prose is the source of truth and is
kept in `workouts.intended_stimulus_notes` (text). The structured columns are its
extracted, queryable projection — populated by an LLM extraction pass over the
prose (a follow-up issue), by a coach authoring directly, or by a model. Every
row that has structured values carries `stimulus_source`, an integer enum of
`authored` (a coach entered them) or `extracted` (pulled from the prose), as one
value for the whole row rather than per field. Editing an `extracted` value
re-stamps the row `authored`.

Model- and rule-generated values are never written to those columns. They accrue
in a `stimulus_predictions` table: `workout_id` xor `exercise_id` (a check
constraint enforces exactly one), `source` (`derived` for a rule-based estimate,
`predicted` for a model), `model_version` (string), an optional `confidence`
(numeric, 0.000-1.000), the same value columns as the target level
(`stimulus_range_low` / `stimulus_range_high` for a workout row,
`stimulus_loading` / `stimulus_sets_max` / `stimulus_duration_max` for an
exercise row), and a `current` boolean marking the row to use when the target has
no authored or extracted value. The table is append-only: predictions are
retained as history and `current` moves as new ones arrive. Indexes: a partial
index on `workout_id` where `current`, a partial index on `exercise_id` where
`current`, and `(workout_id, model_version, created_at)` /
`(exercise_id, model_version, created_at)` for history and evaluation scans.

A value resolves as the authored/extracted column when present, otherwise the
`current` prediction row (carrying its `confidence`), otherwise nil. A coach's
authored value always wins, and predictions stay comparable against it so a model
can be scored on how close it came.

All new columns on `workouts` and `exercises` are excluded from the content
fingerprint (`WorkoutFingerprint` / `RefreshesWorkoutContentKey`). This refines
the "Repeat/Benchmark Workouts Are One Workout On Many Schedules" decision, which
names intended stimulus as part of workout identity: the structural fields that
already feed the fingerprint — movements, loads, rep scheme, structure, volume —
are what determine the stimulus, and the new columns are a derived annotation on
top, treated like `notes`, which is already excluded. Two workouts with identical
structure but different hand-tuned expected ranges are the same workout, and a
predicted range cannot sit in a key meant to be stable.

`time_cap_seconds` is unchanged and orthogonal: it is a hard boundary (the
athlete stops), while `stimulus_range_*` is the expected finish, normally inside
the cap for a task-priority workout. That ordering is coaching guidance, not a
database constraint, consistent with `programming.md` treating time buckets as
planning guidelines rather than validation rules. The whole-workout range and the
per-movement columns are independent: the range is authored or extracted
directly, not summed from the per-movement values. A future rule-based "estimate
each movement, sum the round, add transitions" pass (the single-workout workflow
in `programming.md`) writes a `derived` prediction row rather than overwriting an
authored range.

Rejected alternatives: a polymorphic `intended_stimuli` table keyed by
`(target_type, target_id)` — every read becomes a polymorphic `OR` with no
foreign key and needs `DISTINCT ON` to pick the live row; and two parallel
per-level tables — real foreign keys, but two extra indexed queries on the
workout page for two near-duplicate concerns. Columns on the rows the page
already loads, with prediction provenance isolated in one append-only table,
keeps the common read free and confines the source/confidence/version shape to
the batch paths that use it.

Not modeled: per-field provenance (the row-level `stimulus_source` is
deliberately coarse), history of authored values (only predictions are
versioned), `Segment`-level stimulus (not seen in sources; the same columns can
be added to `segments` later if it appears), and a movement-level nominal cycle
time (load-, volume- and athlete-dependent, i.e. pace, which the stimulus
definition excludes; if a future `derived` estimator needs it, it attaches to
`Movement` then).

## 2026-08-12: Set Breakdown Is A Flat, Ordered Reps-Per-Set Array On MovementLog

`MovementLog` had no way to record how a logged rep count was actually performed — e.g.
Diane's Deadlift entry is `reps: 45` (`Metric#calculated_value` sums 21+15+9 across an
interval ladder's rounds), which is a fabricated total nobody performed as one continuous
effort, and a movement like Murph's 100 pull-ups is large by design specifically because
it's expected to be broken up. Per `programming.md`, this app's stated goal is
individualized scaling via machine learning over athlete history: "given an athlete's
history and a workout's intended stimulus, design a workout variation that preserves the
stimulus for that athlete." This decision is about the athlete-history half of that input
only — it makes no claim about what "intended stimulus" itself requires; that remains
separate, not-yet-modeled work per the "Document Programming Concepts Before Modeling Them"
decision below, and deserves its own dedicated, source-grounded design when it's taken up.

`movement_logs.set_breakdown` is a flat, ordered Postgres integer array — the sequence of
individual unbroken-set sizes as actually performed, e.g. `[21]` (one continuous set),
`[8, 7, 6]` (broken across three sets), or twenty `5`s for "20 rounds of 5." A single
boolean was considered and rejected: it collapses away exactly the information that
matters here — Diane's Deadlift done as 21/15/9 (each round fully unbroken) is materially
different training signal from the same 45 total reps broken raggedly across 8-7-6/8-7/9,
but both would read identically as "not one unbroken set" under a boolean. A structured
per-round nested breakdown was also considered and rejected: round boundaries, when
needed, are already reconstructable later from existing structural data
(`Segment#interval_scheme`, `logs.reps_per_round`) by slicing the flat array against known
per-round targets, so storing round boundaries redundantly in the new column isn't
necessary. The array is optional/self-reported in general (empty means "not captured"),
except that a `reps <= 1` movement log is always auto-populated as `[reps]` unconditionally
— a single rep is trivially one continuous set by mathematical certainty, not a domain
inference — and a single-exercise weightlifting-only workout (e.g. "5x5 Back Squat") is
auto-populated the same way, since that shape of workout is unbroken by construction.

Rationale: this is deliberately general-purpose raw signal rather than a data shape guessed
to fit one consumer. It still answers the narrower question that motivated it (#1860 — was
a specific rep-max claim actually one continuous set: `set_breakdown == [reps]`), and gives
a strictly better fallback than a boolean could (the largest verified unbroken effort in a
log: `set_breakdown.max` — e.g. a legitimate 21RM from Diane's Deadlift rather than
suppressing the record entirely), without foreclosing other derivations a future ML feature
pipeline might need once intended stimulus is modeled and its actual requirements are known.

## 2026-07-03: CrossFit.com Workout Pages Require Cache-Busting And A Retry, Not A Headless Browser

The epic's "Key findings" note (#1679) said plain HTTP GET + Nokogiri is enough to scrape
crossfit.com — true, but two non-obvious behaviors of the live site had to be confirmed
before `CfWod::Fetcher` (#1674) could rely on it, since a naive implementation following
the issue text literally would intermittently fetch an empty page:

- **There is really one canonical URL to request, not two.** `https://www.crossfit.com/workout/{YYYY}/{MM}/{DD}`
  serves the pre-redesign static template directly (`200`) for old-enough dates, and
  redirects (`301`, `Location: /{YYMMDD}`) to the modern short-slug route for newer dates.
  The exact cutover date doesn't need to be known or hardcoded — always request the
  `/workout/...` URL first and follow whichever response you get.
- **The modern `/{YYMMDD}` route is flaky, and the cause is not bot detection** (a
  dead-end initially suspected and ruled out by comparing response headers/status
  across repeated requests — there is no WAF/anti-bot signature involved, just an
  unreliable server-render). The same URL, requested twice, can return either a full
  page (400-600KB, containing `<article><span class="_text-block_HASH...">` with the
  real workout body/description/scaling as sequential `<p>` tags) or a content-less
  client-rendered shell (~130KB, no `<article>` at all) depending on the origin's
  own SSR success for that request — independent of any header or User-Agent
  difference. A fresh, unique cache-busting query parameter (plus `Cache-Control:
  no-cache`) must be applied to *every* hop, including the request made after
  following the redirect (not just the initial request) — verified by comparing dozens
  of live fetches side by side. Even with cache-busting, the shell still appears
  occasionally, so the Fetcher retries (up to 3 attempts) specifically when the
  response can't be matched to either known template.
- Confirmed real markup for both templates (via live fetch, not assumption): the old
  template's body lives in `div#wodContainer div.wod.active div.content`, with inline
  scaling after an `<hr>` as `<strong>Scaling this WOD</strong>`/`<strong>Intermediate
  Option</strong>`/`<strong>Beginner Option</strong>` paragraphs, and next/previous
  navigation as plain `<a class="next arrow">`/`<a class="prev arrow">` links. The
  modern template's `previousUrl`/`nextUrl` live in the page's embedded
  `window.__PRELOADED_STATE__` JSON instead, and its description/scaling are
  paragraphs within the same `<article>` span, marked by a leading `<strong>Stimulus
  and Strategy:</strong>` / `<strong>Scaling:</strong>` respectively.

Rationale: without the cache-busting-on-every-hop behavior, a scheduled daily scrape
job (#1677) fetching "today's" workout — always the newest, most redirect-prone date —
would intermittently import an empty workout, silently degrading the whole epic's
data quality. Documented here rather than only in code comments because it is a
durable fact about the external source, not an implementation detail, per this file's
purpose.

## 2026-06-30: Partner/Team Workouts Are A team_size Count Plus Notes

Some workouts define their work as shared across multiple athletes — a partner or
team splits a total, performs synchronized reps, alternates "one works while one
rests", or carries a buddy. The 14 such Hero workouts (City 100, Eva Strong,
Goose, Horton, Josh-O, Kev, Laura, Martin, Maxim 56, McCartney, Partner Weston,
Ryan Comas, Scooter, Timothy Helton) could not be seeded faithfully without a way
to say "this is shared work" (#1697).

The only structural addition is `workouts.team_size` (integer, nullable): `nil` is
an ordinary individual workout, `2` is a partner workout, `3+` a team of N. It
participates in the content fingerprint, so a partner version is a distinct
workout from a content-identical solo one rather than being deduped into it.

The choreography itself — total-vs-per-athlete reps, synchronized movements,
alternating/"one works one rests" stations, buddy carries — is **not** modeled as
new structured columns. It lives in `Segment#name`/`Segment#notes` and
`Exercise#notes` and renders through the existing name/notes fallbacks, mirroring
the event-triggered-penalty decision below. Seeded rep counts transcribe the
published Hero-workout numbers as written; `team_size` plus notes convey whether a
count is shared, per-athlete, or synchronized.

Logging is unchanged: a partner/team workout is logged once as the team's combined
result (its time or total reps) through the existing `Log`/`MovementLog`, with no
per-athlete schema. `team_size` is the feature that makes that score
interpretable.

Rationale: precise prescription structure is deliberately low-stakes here. The
app's individualized scaling is intended to come from machine learning over logged
history (see `programming.md`), not from a richly-structured partner prescription.
ML can normalize a combined team result by `team_size` (e.g. score-per-athlete) or
learn the team-size effect directly, so a single team log plus a `team_size`
feature is a usable training signal without splitting work per athlete. Adding one
count and reusing `Segment`/`Exercise` notes keeps these workouts seedable and
loggable today without a parallel multi-athlete model.

## 2026-06-21: Model Event-Triggered Penalties as a Named Segment

Some workouts attach work that is triggered by an event rather than sequenced
into the round — for example crossfit.com/260620, a 1,600-meter loaded carry
where "every time you stop, complete 15 bent-over rows before resuming." The
number of penalty reps is not known when the workout is programmed; it depends on
how the athlete performs.

This reuses the existing `Segment`, with no schema change. The penalty movement(s)
live in a segment whose `name` is the trigger phrase (e.g. "Every time you stop");
the exercises carry the per-occurrence quantum as `reps` (15). The segment renders
through the existing name fallback as the trigger phrase followed by its movements.
When logging, the athlete records the total reps actually completed on the movement
log, so the open-ended volume is captured per performance.

Rationale: the penalty is genuinely a grouped unit of work, which is what
`Segment` already represents, and a named segment already renders and orders
correctly — so no new column or "penalty"/"condition" concept is needed.

## 2026-06-18: Prescribed Load Identity Is A Canonical Magnitude, Not (Value, Unit)

Implemented 2026-07-01 (#1684). Loads are stored canonically in **pounds**; lb/kg/pood
are input/display conventions normalized through the source-confirmed table in
`load-and-distance-equivalence.md`. The per-record `load_unit` column and enum were
removed with no replacement column: a find-a-max prescription (load-bearing, no fixed
value) is expressed as the `load: 0` sentinel, the same "unspecified" convention `reps`
and `calories` already use for their own max variants, so `Exercise#load_bearing?` and
`MovementLog#records_load?` are plain presence checks. The content fingerprint hashes the
canonical pounds value directly (no unit or marker alongside it), so the same prescription
entered/imported as lb, kg, or pood resolves to one `content_key`. A transient `load_unit=`
writer on `Exercise`/`MovementLog` is the write/import seam that normalizes an input unit
to pounds. Display unit is a `User#unit_system` preference (imperial → lb, metric → kg);
the stored magnitude and workout identity never depend on it.
Travel distance is likewise canonical **meters**, with mile/km normalized on import
(`DistanceEquivalence`); `foot`/`inch` distances and all height cases are left unchanged, and
a metric distance display toggle is deferred.

CrossFit expresses a single prescribed load in whichever unit suits the audience —
pounds, kilograms, or pood — and these are display conventions for the same
prescription, not different prescriptions. The current model stores load as a
value plus a `load_unit` enum on the exercise, which folds the display unit into
the load's identity. That is the wrong layer: the prescribed *magnitude* is the
identity, and lb/kg/pood are presentations derived from it.

The equivalences are rounded conventions tied to standard implements, not exact
arithmetic. CrossFit kettlebell prescriptions are the standard 16/24/32 kg
implements, labeled 1/1.5/2 pood and (approximately) 35/53/70 lb; 2 pood is
exactly ~72 lb but is published as 70 lb. Barbell Rx similarly publishes pairs
such as 95 lb / 43 kg even though 43 kg is ~94.8 lb. So load cannot be canonicalized
by physics (converting everything to grams would split 95 lb from 43 kg, which is
backwards) — canonicalization must follow CrossFit's published standard-equivalence
table.

Direction (to be confirmed in the implementing issue): store load as one canonical
magnitude and treat lb/kg/pood as input/display formats normalized through a
source-confirmed CrossFit standard-equivalence table; display unit becomes a
presentation/user-preference concern rather than part of load identity. A heavier
alternative is a first-class `StandardLoad` concept that exercises reference for Rx
loads, with arbitrary/user loads keeping a raw magnitude.

The exact equivalence table (pood and lb/kg Rx pairs) must be source-confirmed
from the L1/L2 guides and CrossFit prescriptions before encoding, per
`OVERVIEW.md`; the specific values above are stated as illustration and are not yet
source-verified.

Rationale: this is a prerequisite for content-based workout deduplication (see the
repeat/benchmark decision below). A content fingerprint can only guarantee
uniqueness up to its canonical form, so if the same prescription can be stored as
both 95 lb and 43 kg the fingerprint will create duplicate `Workout` rows. Fixing
load identity first makes the fingerprint reliable. Scoped to its own issue to keep
the idempotency schema/seed change (#1673) small.

## 2026-06-18: Repeat/Benchmark Workouts Are One Workout On Many Schedules

A repeated or benchmark workout (Fran, Cindy, Grace, Murph, etc.) is modeled as a
single canonical `Workout` placed on multiple dates through multiple `Schedule`
records (`posted_at`). It is not a new duplicate `Workout` per date. The same
workout scheduled five times is one `Workout` and five `Schedule`s, and the
system must not create duplicate `Workout` rows for identical content. Workout
identity is content-based — defined by its movements, loads, rep scheme,
structure, and intended stimulus — and is independent of when it is scheduled.

Rationale: a benchmark is a measurement instrument. The L1 guide's argument that
comparing two attempts of a workout reports the change in an athlete's power and
work capacity ("This is your fitness") only holds when the work is constant across
attempts, so both attempts must reference the same workout definition. Treating
each scheduled occurrence as a distinct `Workout` would fragment a benchmark's
history and break score-over-time comparison. One `Workout` reused across many
`Schedule` (`posted_at`) rows is the direct extension of the existing
`Program`/`Schedule`/`Subscription` model — a `Schedule` already places one
workout on a date — so repeating a workout means adding schedules, not workouts,
and an athlete's logs across those schedules form the benchmark's progress
history.

Deduplication mechanism: each `Workout` carries a `content_key`, a fingerprint of
its scoring scheme and ordered parts (with a unique index). On save, a workout whose
content matches an existing one keeps a nil key, and `Workout#absorb_duplicate!`
folds its schedules (deduped on program + `posted_at`) and logs into the existing
canonical workout, then deletes the duplicate. So editing or importing a workout
into an existing one's content yields a single workout, with the edit redirected to
the survivor. Free-text notes are excluded from the fingerprint; canonical load
identity (lb/kg/pood) is the remaining gap (see #1684).

## 2026-06-29: Find-A-Max Prescriptions Are Weight-Scored Load Tests

A workout part that asks the athlete to find an N-rep max or build to a heavy
single is modeled as a weight-scored exercise with prescribed reps,
`duration_seconds`, a load unit, and no fixed prescribed load. The reps define
the successful attempt requirement; the duration defines the window; the empty
load with a unit means the athlete must record the load found during that window.

Single-movement max-finding workouts can derive the workout score from the logged
load once the prescribed reps are completed. Multi-movement max-finding workouts
preserve each movement's logged load and keep the workout-level score explicit,
because the published scoring rule may combine loads differently by workout.

Rationale: this reuses the existing direct prescription columns and weight score
type instead of adding a parallel prescription model. The duration belongs on the
exercise because the ML-relevant logged fact is that the athlete completed the
prescribed reps at a recorded load within that exercise's time window. It also
keeps workouts such as Dragon seedable before the app has a richer multi-component
score model.

## 2026-07-18: Variable Heavy-Day Set Schemes Are Per-Set Load Rows

Load-scored lifting prescriptions such as `Power clean 3-3-2-2-1-1-1-1 reps`
are not interval ladders. The dash-separated numbers are the reps for separate
sets, and each set needs its own logged load. A fixed-rep sequence can use one
exercise with segment `rounds`; a variable-rep sequence is modeled as one
exercise per set in order. The workout score remains load-based and is derived
from the heaviest successful set.

## 2026-06-20: Store Movement Taxonomy On Movements

Movement metadata is stored on `Movement` using one primary family, one
equipment class, one skill level, and role-based movement functions.
Substitutions live in a directed join table with an easier/harder/lateral
direction.

Rationale: future scaling needs queryable movement similarity and directed
substitution options before it can choose individualized variations. Family,
equipment, and skill level stay scalar, while functions are role assignments so
compound movements can expose each meaningful component without a generic mixed
function or hard-to-maintain contribution weights. External load is inferred from
the weightlifting family and equipment/prescription data rather than duplicated
as a movement-level boolean.

## 2026-06-17: Document Programming Concepts Before Modeling Them

The app will add programming concepts in this order: intended stimulus, time
domains, strength percentages, and coach notes. Each is documented in
`programming.md` and `terminology.md` so follow-up implementation issues can be
created from a shared model rather than ad hoc choices.

Scaling is treated as individualized to the athlete, not as a set of generalist
versions the programmer authors. The programmer prescribes the workout and its
intended stimulus; adapting it to keep a specific athlete inside that stimulus is
the core problem the app aims to solve, eventually through machine learning. The
concepts modeled first are therefore the inputs that future individualized scaling
will depend on. Published CrossFit option levels (Rx, intermediate, beginner)
remain useful as source data but are not the app's scaling model.

Intended modeling direction, to be confirmed per concept in its own decision when
implemented:

- Intended stimulus is modeled as the fixed target a workout prescribes, not as
  one of several authored scale levels, so that individualized scaling can be
  evaluated against it. Per the L1/L2 guides, the stimulus is the combination of
  movements (functions), loading, time domain/frame, and volume; it is not a
  prescribed pace. Priority type (task vs time) and time domain are inputs to it,
  not the whole.
- Strength percentages are stored on the prescription, but resolving them into a
  working load requires modeling athlete maxes (1RM or training max). Until maxes
  exist, percentages are display-only.
- Coach notes are distinguished from athlete log notes. `Workout`, `Segment`, and
  `Exercise` already carry `notes`; those are coach-authored programming notes,
  while athlete notes belong with `Log`/`MovementLog`.

Cycle/week/day training blocks and parallel tracks are intentionally excluded.
Fixed multi-week blocks run counter to CrossFit's constantly-varied prescription,
and individualized scaling is intended to remove the need for separate tracks.

Rationale: documenting the concepts and their preferred mapping to existing models
first keeps later implementation aligned with current functions (metrics,
exercises, schedules, subscriptions) and avoids parallel structures.

## 2026-06-05: Scope Exercise Positions to Their Workout Part

Top-level exercises and segments are ordered together within the workout.
Exercises inside a segment are ordered within that segment, so each segment may
restart movement positions at 1.

Rationale: segmented CrossFit workouts commonly number movements per part. A
workout-part position constraint preserves the order between unsegmented
exercises and segments, while a segment-level constraint lets independent parts
use the same child exercise positions. Existing exercise and segment positions
are renumbered within the new ordering scopes while preserving their prior
relative order.

## 2026-06-03: Store Sex-Specific Prescriptions on Metrics

Metrics support nullable `female_value` and `male_value` columns for prescribed
female/male pairs. A metric may have one unisex `value`, both sex-specific
values, or no value. It may not mix `value` with sex-specific values, and it may
not store only one side of a sex-specific pair.

Rationale: exercise prescriptions are already represented as metrics, and the
measurement determines whether the value is load, distance, height, calories, or
time. Keeping the pair on `metrics` avoids recreating a second prescription
model and supports mixed prescriptions such as wall-ball load plus target
height.

Seed definitions must be source-driven. Existing user-created workouts are not
rewritten. Seeded CrossFit workouts may include sex-specific values inline when
CrossFit Hero or daily workout source data clearly identifies the female/male
pair.
