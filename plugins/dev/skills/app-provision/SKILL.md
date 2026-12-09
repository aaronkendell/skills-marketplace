---
name: app-provision
description: Provision a new app's vendors: decide which it needs, walk the manual steps (its Infisical org, the root secrets, the vendors with no API), run the root provisioning stack from the app's provision.json, then the app's own Alchemy stacks. Use for a new app, a new vendor on an existing app, or "provision", "set up Infisical / Cloudflare for <app>".
---

# App Provisioning

Stand up a new app's infrastructure. Everything that can be code is code: Alchemy stacks built from
`@bokendell/infra` (core). This skill is the order of operations and the steps no API can do.

**Repo side first.** `dev:new-repo` makes the repo from `project-template`, which already holds
`provision.json` at the root and `packages/infra/` (an Alchemy stack, its own pnpm project). This skill
fills them in and runs them.

**Never unattended.** Do what's scriptable, list the manual steps, wait for the ids. Plan every stack
(`alchemy plan`) and show the plan before any deploy. A session never deploys production; that is CI's job.

Layout rules, reference syntax and the split-vs-share table live in `references/patterns/infisical.md`.
Read it before writing any secret.

---

## 0. Decide which vendors this app needs

Most apps need fewer than half the list. Ask before provisioning:

| Vendor | Include when |
|---|---|
| Infisical, Cloudflare | always: secrets, Workers, DNS, state |
| Neon | there's a database |
| Fly | a long-running server that Workers can't host |
| Upstash | caching, rate limiting, or a queue |
| Sentry, Grafana | errors and telemetry |
| Resend | the app sends email |
| Inngest | crons or async workflows |
| OpenRouter, Langfuse | LLM work (Langfuse only for tracing) |
| PostHog | a product surface worth measuring |
| Expo, RevenueCat, Apple | a mobile app, paid subscriptions |

Write the answer into `provision.json` at the repo root:

```json
{ "app": "<app>", "repository": "<owner>/<repo>", "providers": ["cloudflare"] }
```

`stages` defaults to `["development", "stage", "production"]`. Only `cloudflare` is a root provider so far;
every other vendor is declared in the app's own stack (step 3).

---

## 1. Manual steps (print them, wait for the answers)

These have no API. Print the list for the vendors chosen, and don't go on until each is done.

**Once, in the root (`bokendell`) Infisical org, environment `production`:**

- [ ] `/infrastructure/cloudflare`: `CLOUDFLARE_ROOT_API_TOKEN` (beside the org's own deploy token; needs Account API Tokens Write, so it can mint the
      app's scoped tokens) and `CLOUDFLARE_ACCOUNT_ID`.

**Per app:**

- [ ] **Infisical org.** One org per app, owned by an alias account (for example `you+<app>@gmail.com`),
      with your main email invited. Infisical Cloud lets a user create only one org of their own, and has
      no API to create one.
- [ ] **One project** in that org, and an **`admin` machine identity** (Universal Auth, org Admin).
- [ ] In the root org at `/apps/<app>/infisical` (`production`): `INFISICAL_PROJECT_ID`,
      `INFISICAL_ADMIN_CLIENT_ID`, `INFISICAL_ADMIN_CLIENT_SECRET`.
- [ ] **Inngest**: create the app (an alias account per app keeps each on its own free quota), then an
      Event Key and Signing Key per environment into `/infrastructure/inngest`.
- [ ] **Langfuse**: create an organization API key once (org settings). With it, projects and their keys
      can be created by API; whether the free plan allows that is unconfirmed, so try it before assuming.
- [ ] **RevenueCat**: create the project and a v2 secret key; apps, products and entitlements are code.
- [ ] **Expo**: `eas init` in the mobile app, then `EXPO_TOKEN`.
- [ ] **Apple**: the ASC key, if there's a mobile app; bundle ids and the listing are code.
- [ ] **Signup emails** for a vendor that needs its own account: Cloudflare Email Routing catch-all, distinct
      local parts, not `+` aliases (some vendors reject `+`).

---

## 2. Run the root provisioning stack

The root stack (`@bokendell/infra/provision`) does what is identical for every app, reading
`provision.json`. It runs from the laptop with the `bokendell` identity (`INFISICAL_CLIENT_ID_BOKENDELL`
and `_SECRET`) and `INFISICAL_TOKEN` unset; it logs in to the app's org as that org's admin. The stack file
and its providers are in core's `packages/shared/infra/README.md` ("Provisioning an app").

It declares, in the app's project:

- the environments (the new project's `dev`, `staging`, `prod` renamed to the stages) and, in each,
  `/apps`, `/infrastructure`, `/infrastructure/access` and `/infrastructure/cloudflare`;
- `<app>-ci`: GitHub OIDC bound to `repo:<owner>/<repo>:*`, `viewer` plus a `ci-deploy` privilege that
  writes under `/infrastructure/**` and `/apps/**`, and nothing else;
- `<app>-local`: Universal Auth, `admin`, for the laptop;
- per stage, a Cloudflare account token `<app>-<stage>`, with `CLOUDFLARE_ACCOUNT_ID` and a generated
  `ALCHEMY_PASSWORD` (written only when absent).

It writes back to the root's `/apps/<app>/infisical`: `INFISICAL_CI_IDENTITY_ID`,
`INFISICAL_LOCAL_CLIENT_ID`, `INFISICAL_LOCAL_CLIENT_SECRET`. Nothing in Infisical is deleted on removal.

Then, by hand until it is automated:

- [ ] Set `projectId` in the app's `packages/infra/src/app.ts` to `INFISICAL_PROJECT_ID`.
- [ ] Add the local identity to `~/.config/bokendell/infisical.json` under the app's name.
- [ ] Set the GitHub secret `INFISICAL_IDENTITY_ID` to `INFISICAL_CI_IDENTITY_ID` (a secret, not a variable: see the pattern doc).

Infisical's free plan counts **5 identities per org, humans and machines together**: the alias, your main
email, `<app>-ci` and `<app>-local` leave one spare (for example a read-only cloud-agents identity). Free
also means unlimited projects, 3 environments, and no custom roles (an additional privilege on a built-in
role is the way to narrow a grant).

---

## 3. The app's own stacks

Everything else is declared in the app's `packages/infra`, from core's subpaths:
`@bokendell/infra/neon/database`, `/neon/pg-role`, `/upstash`, `/resend`, `/sentry`, `/grafana`,
`/posthog`, `/openrouter/workspace`, `/openrouter/key`, `/inngest`, `/langfuse`, `/expo`, `/revenuecat`,
`/apple/*`, `/fly`, `/r2`, and `/infisical/*` to write outputs back. Golf's providers stack is the full
example; house's `infra/` the Cloudflare-only one.

Each vendor's root credential comes from the root org at `/infrastructure/<vendor>`; the app's stack mints a
scoped key from it and writes that into the app's own org. Never fall back to another app's credential: if a
root credential is missing, say so and stop for that vendor.

Plan first (`pnpm plan:app --stage stage`), show the plan, then deploy `stage`. Production deploys from CI.

**Before creating anything, check whether the app already has a working one.** Probe the credential the
app holds (ping the database, call the key's info endpoint) and adopt it. Do not infer "missing" from a
name you'd have chosen: apps provisioned by hand use their own names, and several vendors can't list what
they own. Getting this backwards overwrites a live credential, which is silent until something fails.

### Vendor notes

- **Upstash.** One database per environment; never share one across apps (key collisions are silent).
  `GET /v2/redis/databases` lists only personal databases: a database moved to a team vanishes from it.
  Keep `database_id` from the create response; a lost id means the database can only be removed in the
  console. Verify by pinging its REST URL.
- **Sentry.** An Organization Auth Token (`sntrys_…`) is CI-only (sourcemaps, releases). Creating projects
  needs an Internal Integration's token with `project:admin`; use its token, not its client secret.
- **Grafana.** Per-app OTLP tokens are access policies (`metrics:write`, `logs:write`, `traces:write`) on
  the stack, minted with a cloud token that has `accesspolicies:write`. `GRAFANA_STACK_ADMIN_TOKEN` is
  inside-stack only and 401s on access policies.
- **OpenRouter.** Create the workspace first, then keys inside it; a key minted before the workspace lands
  in the personal account. One workspace per app, a spend cap per key.
- **Resend.** Free is one domain per account, so a new app usually means a new account.
- **PostHog.** Free is one project per org; pay-as-you-go with a $0 limit allows six.
- **Cloudflare.** Account tokens are account-wide: Workers permissions can't be scoped to one app.

### Verify

A token that authenticates is not one that's scoped correctly: check what it can see. Read-only probes:
Sentry `GET /api/0/organizations/`, Grafana `GET /api/v1/accesspolicies`, Neon `GET /api/v2/projects`,
Cloudflare `GET /user/tokens/verify`, OpenRouter `GET /api/v1/key`, Resend `GET /domains`, PostHog
`GET /api/organizations/`, Upstash `GET <rest-url>/ping`, Langfuse `GET /api/public/projects`.

Then expand every Infisical reference and assert none resolves empty. A dangling reference is invisible
otherwise.

---

## 4. Promoting or transferring later

- **Neon**: transfer between orgs; the connection string doesn't change.
- **Fly**: `fly apps move -o <org>`.
- **Cloudflare**: move the zone; registrar locks can delay this about 10 days after a transfer.
- **Infisical**: no transfer. The app's org is already its own: hand over the alias account.

Verify after every migration. This whole class of bug is silent.
