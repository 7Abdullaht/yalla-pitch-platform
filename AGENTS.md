# Project Working Agreement

## Source of truth

- Read `docs/status.md` at session start, then load the relevant sections of `docs/prd.md` and `docs/technical-design.md` for the task.
- Follow approved requirements and decisions. Do not treat assumptions or chat proposals as approved project rules.
- Keep project documentation and code in English. Discuss and teach in Arabic unless the owner requests English.

## Development approach

- Select a bounded vertical slice and identify the applicable PRD rule IDs.
- Discuss consequential design decisions and trade-offs with the owner before implementing them.
- Work in small micro-steps; explain unfamiliar mechanisms at first meaningful use.
- Keep implementation scoped. Introduce abstractions, infrastructure, and modules only as justified.
- Use the appropriate verification for the user's request and the risk of the change. Report actual results and any verification gaps; never invent evidence.
- Reference applicable PRD rule IDs where business rules are enforced.
- Update the technical design and status when meaningful decisions or progress occur.

## Git workflow

- Use a feature branch and pull request for reviewable changes.
- Keep commits coherent and focused.
- The owner approves consequential decisions and integration into the default branch.
- Update the project status before a session handoff.
- Avoid committing secrets or local environment files.

## Collaboration

The owner is the decision owner. AI agents may propose and carry out approved scoped work. Keep shared project context in the repository and avoid duplicating it across documents.
