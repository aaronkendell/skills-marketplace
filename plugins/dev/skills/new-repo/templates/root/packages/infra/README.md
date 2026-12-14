# packages/infra

The Alchemy stack. It is its own pnpm project, outside the app workspace (`!packages/infra` in
`pnpm-workspace.yaml`), pinned exactly to Alchemy 2.0.0-beta.88 and its Effect peer, so neither leaks into
the app's dependency tree. There is no wrangler file.

| File | What it holds |
|---|---|
| `app.run.ts` | One Worker per stage: `development`, `stage`, `production`, and `pr-<n>` previews |
| `src/app.ts` | The app as `@bokendell/infra` sees it: name, Infisical project, stages, the folders the stack reads |
| `src/worker.ts` | A placeholder Worker until the app has its own entry |

## Before the first deploy

The root stack provisions the app from `provision.json` at the repo root (`@bokendell/infra/provision`; the
`dev:app-provision` skill walks it). That gives the app its Infisical environments and folders, its CI and
local identities, and a Cloudflare token and `ALCHEMY_PASSWORD` per stage. Then set `projectId` in
`src/app.ts`.

## Use

```bash
pnpm install --ignore-workspace
pnpm check-types
pnpm plan:app --stage stage
pnpm deploy:app --stage stage
```
