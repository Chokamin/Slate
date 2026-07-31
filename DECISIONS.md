# DECISIONS

## Product Decisions

- Slate is a native macOS utility for creating repeatable project folder structures from templates.
- Use `OneStep` as the public-facing product name and `ONESTEP` as the compact home UI brand, paired with the Chinese descriptor “一步创建项目目录”. Retain Slate for the executable, Xcode target, bundle identifier, repository, and persistence keys unless a separate migration is explicitly requested.
- The main workflow stays intentionally compact: project name, destination, template, then generation.

## UI Decisions

- Use a soft neo-brutalist dashboard language derived from the 2026-07-31 Pinterest reference: a dark window shell, warm content surface, bold outlines, and generous continuous corners. Do not wrap the app shell in a separate colored canvas or floating-window shadow treatment.
- Reserve yellow for project setup/selection, lavender for template context, blue for supporting information, and coral for the single primary action and focus accents.
- Keep navigation in a narrow icon-only sidebar with labels exposed through tooltips and accessibility metadata; do not add a separate brand/logo tile above the navigation.
- Keep the home workflow in one unified workbench: project name, destination, and template as continuous rows, followed by a shared footer for template management and generation. Do not repeat selected data in preview or readiness cards.
- Use a custom Slate-themed template popover instead of the system-blue macOS `Menu` styling on the branded home surface.
- Use the macOS system rounded type design and SF Symbols; do not add external fonts or icon assets solely to imitate the reference.
- Drive light and dark appearances through semantic theme tokens rather than per-view color literals wherever practical.
- Keep the app icon text-free and aligned with the product UI: a dark archival box with stepped coral, lavender, yellow, and sage folders, heavy ink outlines, and subtle retro print texture; prioritize a strong small-size silhouette over letters, numerals, glow, glass effects, thin linework, or tiny decoration.

## Technical Decisions

- Use SwiftUI for the primary interface and AppKit only where native macOS integration requires it.
- Represent folder structures as recursive `Codable` `FolderNode` values inside `Template` values.
- Persist templates and last-used selections locally with `UserDefaults`; retain destination access with security-scoped bookmark data.

## Workflow Decisions

- Keep persistent project continuity in `HANDOFF.md`, `PROJECT_MEMORY.md`, `DECISIONS.md`, and `CLAUDE.md` at the repository root.
- Record only durable decisions here; short-lived status belongs in `PROJECT_MEMORY.md` or `HANDOFF.md`.
