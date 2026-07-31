# CLAUDE

## Shared Project Workflow

- At the start of each task, read `HANDOFF.md`, `PROJECT_MEMORY.md`, and `DECISIONS.md`; use this file as the shared Codex/Claude workflow contract.
- Treat the current working tree as user-owned. Preserve unrelated edits and inspect `git status` before changing files.
- After a completed modification, update `PROJECT_MEMORY.md` and `HANDOFF.md` in the same task.
- Update `DECISIONS.md` only for a new or changed durable product, UI, architecture, data, or workflow decision.
- Update this file only when the cross-tool collaboration process changes.
- Keep memory entries concise, factual, and optimized for the next session rather than as a full changelog.

## Project Notes

- Project: Slate, a native macOS SwiftUI application.
- Xcode project: `Slate.xcodeproj`.
- Product requirements: `Slate_PRD.md`.
- Prefer an isolated DerivedData directory under `/tmp` when running command-line builds, so verification does not pollute the repository.
