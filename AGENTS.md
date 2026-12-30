# WOD Tracker Agent Guide

## Project Baseline

WOD Tracker is a Ruby on Rails app for tracking CrossFit workouts, logs, movements, metrics, programs, and schedules.

- Ruby 4.0.9
- Rails 8.1
- PostgreSQL
- Node 24.x
- Yarn 1.22.22
- Minitest with fixtures and Selenium system tests
- Hotwire Turbo, Stimulus, Slim, Tailwind CSS, Propshaft
- Devise, CanCanCan, RailsAdmin, Simple Form, Kaminari

## Setup And Commands

Use the project binaries and Bundler where possible.

Local shells may default to another Ruby. When running Ruby, Rails, Bundler, or test commands from an agent shell, use the project RVM gemset explicitly:

- `rvm 4.0.9@wod-tracker do bundle exec rails test`

Pipeline agents are the exception: their shells already run Ruby 4.0.9 and the gemset through the pipeline's SessionStart hook, and `rvm … do` fails there, so they run `bin/rails` and `bundle exec` directly.

- Install Ruby gems: `bundle install`
- Install JavaScript packages: `yarn install`
- Start PostgreSQL: `docker compose up -d --wait` (one server shared by every worktree, so don't stop it or run `docker compose down`)
- Set up a new database: `bin/rails db:setup`
- Create a new worktree's own test database: `bin/rails db:test:prepare`
- Update an existing database: `bin/rails db:migrate`
- Run the app: `bin/dev` or `bin/rails server`
- Build JavaScript: `yarn build`
- Build CSS: `yarn build:css`

Verification commands:

- Rails tests: `bundle exec rails test`
- System tests: `bundle exec rails test:system`
- Full Rails test suite: `bundle exec rails test:all`
- RuboCop: `bundle exec rubocop --parallel`

CI loads the test schema, runs `bundle exec rails test:all`, and runs RuboCop through reviewdog. Keep local changes compatible with those checks.

Production app (for reproducing reported bugs, especially UI/rendering issues): https://cf.mattyanchek.com

Hosted on Railway (see issue #1781 for full history). Three environments: `production` (always-on), `staging` (seeded via `db:seed`, safe test data only), and ephemeral PR environments (auto-created per PR, cloned from `staging`, serverless). Use the `railway` CLI (`railway logs`, `railway status`, `railway variables`) for production debugging.

No environment runs a dedicated `worker` service: every environment processes Solid Queue jobs inside Puma (`SOLID_QUEUE_IN_PUMA=1`, see `config/puma.rb`). `production` also sets `SOLID_QUEUE_SKIP_RECURRING=false` and `DB_POOL=10` so web runs the scheduled scrape and has enough connections for Puma plus job threads. `staging` is the template PR environments are cloned from; it and every PR environment skip the recurring scheduler and can scale to zero.

## Rails Engineering Guidelines

- Prefer Rails conventions and existing app patterns over new abstractions.
- Keep controllers thin. Put business behavior close to the model or concern that owns it.
- Use Rails 8 strong parameter style with `params.expect` where existing code does.
- Preserve the current Minitest, fixture, and system test style.
- Add or update focused tests for behavior changes. Start with the narrowest useful test, then run broader checks when shared behavior is touched.
- Use migrations for schema changes and keep `db/schema.rb` in sync.
- Do not edit generated build artifacts unless the requested change requires it.
- Avoid unrelated refactors, formatting churn, or cleanup outside the requested scope.

## Frontend Guidelines

- Prefer Turbo and Stimulus for interactive behavior before adding heavier JavaScript.
- Keep Stimulus controllers small and tied to clear DOM responsibilities.
- Keep Slim templates consistent with the existing view style.
- Style with Tailwind utilities and the theme values in `app/assets/stylesheets/theme.css`. Shared pieces such as `.btn` and `.card` are the app's own classes, in the stylesheets beside it. Only RailsAdmin's pages use Bootstrap, which its gem supplies.
- Ensure forms, nested fields, Turbo frame responses, and system-testable workflows remain accessible and stable.

## Design Spec

The FigCraft file `~/Documents/ArtCraft/Agents/FigCraft/wod-tracker-new-look.figcraft` is the source of truth for how the app looks. It overrides the existing styling where they differ. Read it with the `figcraft` MCP tools, and only edit it when asked.

- Before changing a screen, open its page in the file. Match the layout, wording and states, on phone and desktop, in light and dark.
- Build each item on the Components page once, as a shared partial or style, and reuse it on every screen. Take colors from the `Theme` variables and type from the text styles instead of one-off values.
- If a screen or state isn't in the file, ask before designing it in code.
- Don't remove an existing feature because the design leaves it out. Ask first.
- If you can't open the file, say so instead of guessing.

## CrossFit Domain Knowledge

CrossFit is the subject matter of this app. Before implementing domain logic, read `cf/docs/OVERVIEW.md`.

## Agent Workflow

- Inspect relevant files before editing.
- State important assumptions when they affect implementation.
- Make minimal, request-scoped changes.
- Match existing style even when another style might also be reasonable.
- Do not revert or overwrite user changes unless explicitly asked.
- Remove only imports, variables, functions, or files made obsolete by your own change.
- Verify changes with the most relevant commands available.
- If verification is skipped or blocked, report exactly what was not run and why.

## Agent Pipeline

Unattended agents build `agent:`-labeled issues end to end. The pipeline, its agent definitions and its board rules live in [Yanchek99/wod-tracker-agents](https://github.com/Yanchek99/wod-tracker-agents). Worktree `agent-N` gets its own databases, `wodtracker_development_N` and `wodtracker_test_N` (`config/worktree_database.rb`).

## Agent Behavioral Guidelines

- State assumptions before implementing. If uncertain or multiple interpretations exist, ask rather than picking silently.
- Write the minimum code that solves the problem. No speculative features, abstractions, or flexibility that wasn't asked for.
- Touch only what the request requires. Don't improve adjacent code, refactor unrelated things, or clean up pre-existing dead code — mention it instead.
- Remove imports, variables, or functions that *your own changes* made unused. Leave everything else.
- Match existing style even if you'd do it differently.
- For multi-step tasks, state a brief plan with a verify step for each stage before starting.
- Every changed line should trace directly to the user's request.
