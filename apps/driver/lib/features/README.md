# Features

Every feature lives in its own folder here, layered per Clean Architecture:

- `domain/` — entities and use cases, no Flutter or Riverpod imports.
- `data/` — repository implementations, API/local-storage access.
- `presentation/` — screens, widgets, and the feature's own Riverpod providers.

A feature with no data or domain concerns yet (like `home`, for now) only has a
`presentation/` folder — the other two are added when the feature actually needs them, not
created empty in advance.
