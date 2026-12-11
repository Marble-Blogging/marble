# Development Rules

## 1. Clean Code

- Follow the practices described in Robert C. Martin's *Clean Code*.
- Use meaningful names, small focused functions, clear responsibilities, and simple interfaces.
- Avoid unnecessary complexity, duplication, and speculative abstractions. Prefer readable, self-explanatory code.

## 2. Task Planning

- Inspect the relevant code and requirements before proposing changes.
- Prepare and present a task plan before requesting approval to execute it.
- Include the proposed solution, affected files, implementation steps, and testing strategy in the plan.
- Wait for approval before starting implementation.

## 3. Task Documentation

- Document each task in `docs/tasks/$VERSION_$NNN_$FEATURE_SLUG.md`.
- $VERSION is the version number (for example, `0.0.1` for the first release).
- $NNN is the three-digit sequential task number (for example, `001` for the first task in the release).
- $FEATURE_SLUG is a descriptive UPPERCASE snake_case feature slug (for example, `USER_MANAGEMENT`).
- $NNN should be incremented for each new task in the release, starting from `001`.
- Use the next available sequential three-digit number and a descriptive UPPERCASE snake_case feature slug (for example, `docs/tasks/0.0.1_001_USER_MANAGEMENT.md`). Do not reuse existing task numbers.
- Include these sections in every task document:
  - **Name** — the task or feature name.
  - **Description** — the requirements and purpose.
  - **Plan** — record the approved execution plan before implementation, including the proposed solution, affected files, ordered steps, and testing strategy. Update it when the approved scope changes.
  - **Solution** — the implementation approach and decisions.
  - **Files Affected** — the paths of added, modified, or removed files and a brief explanation of each change.
- Keep the document consistent with the implemented solution.

### Changelog

- Update `CHANGELOG.md` for every completed task. Keep `## Unreleased` first, followed by `## v$VERSION` sections in descending version order.
- Summarize the changes in plain language under the corresponding version. Use Unreleased only for work without an assigned version and move it when the version is assigned.
- Under `Tasks:`, add one bullet per task using `- [Task name](docs/tasks/$DOCUMENT.md)`. Link to the actual task document and avoid duplicate entries.
- Keep the version section ready for publication. The release workflow uses its contents as the release notes.

## 4. Testing

- Add or update unit and integration tests for every functional change.
- Cover expected behavior, edge cases, and error conditions. Integration tests must exercise the actual interaction between relevant components or running applications.
- Run `make test` before considering an implementation complete, unless explicitly instructed otherwise. 
- Report any failures or tests that could not run.

## 5. Commit Messages

- Follow Conventional Commits using `<type>(<scope>): <description>`.
- Use a lowercase type and a meaningful lowercase scope, such as `server`, `helpers`, `structs`, `ci`, or `docs` and etc. (extend the list as needed).
- Use the appropriate commit type: `feat`, `fix`, `refactor`, `perf`, `test`, `docs`, `build`, `ci`, or `chore`.
- Write the description in the imperative mood, without trailing punctuation, and keep the entire subject within 72 characters.
- Keep commits focused on a single logical change. Add a body explaining what changed and why when the subject alone is insufficient.
- Mark breaking changes with `!` before the colon and describe the impact in a `BREAKING CHANGE:` footer.
- Avoid vague commit messages such as `updates`, `fixes`, or `changes`.

Examples:

```text
feat(server): add configurable HTTP port
fix(ci): install missing UUID dependency
build(server): consolidate build modules
refactor(helpers): simplify environment parsing
test(server): cover debounce behavior
```
