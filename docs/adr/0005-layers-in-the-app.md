# Layers live in the app, no Domain or Data packages

Supersedes [ADR 0001](0001-three-local-packages.md).

Each feature keeps its layers inside the app target: `Features/<Section>/Data`, `Domain` and `Presentation`. VellutoDomain and VellutoData are deleted. VellutoKit stays a package because it's the design system, not a layer. A UseCase is still written only where a real rule lives (trim, validate).

## Considered options

- Three packages (ADR 0001). Rejected: every type needs `public`, use cases can't reach `Strings`, and both packages stayed empty while auth was built in the app.

## Consequences

- Presentation → Domain ← Data is a review rule now, not a compiler rule.
- `AppContainer` is still the only place that builds concrete repositories.
- The app links `supabase-swift` itself instead of getting it through VellutoData.
