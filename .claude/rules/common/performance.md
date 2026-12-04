# Performance

App-level performance requirements live in `docs/batch7-performance-a11y-contract.md`.

- Backend: avoid N+1 queries, paginate lists, use the read caches in
  `app/core/cache.py` (keep `TABLE_DEPENDENCIES` complete). GZip is already enabled in
  `app/main.py`.
- Frontend: lazy-load routes (preloading via `SelectivePreloadingStrategy`), OnPush +
  signals, the 60s GET cache interceptor, compress images before upload
  (`core/utils/image-compress.ts`).
- Mobile: compress images via `prepareImage()`, respect data-saver
  (`lib/core/data_saver/`), avoid rebuilding large widget trees.

## Build failures

Fix incrementally and re-run the area's check after each fix (`npm run build`,
`flutter analyze`, `pytest`). Use `build-error-resolver` / `dart-build-resolver` if stuck.
