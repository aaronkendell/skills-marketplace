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

`stages` defaults to `["development", "stage", "production"]`. Root providers: `cloudflare`, `sentry`,
`grafana`, `posthog`, `openrouter`, `resend`, `upstash`. Each of those has **one shared org or
account at the bokendell level**: the app gets its own project in it and a scoped credential per stage (step
2), and can move to its own org later (step 4). Neon and Fly are declared in the app's own stack (step 3);
Langfuse, Expo, Inngest, RevenueCat and Apple stay manual (step 1).

---

## 1. Manual steps (print them, wait for the answers)

These have no API. Print the list for the vendors chosen, and don't go on until each is done.

**Once, in the root (`bokendell`) Infisical org, environment `production`:**

- [ ] `/infrastructure/cloudflare`: `CLOUDFLARE_ROOT_API_TOKEN` (beside the org's own deploy token; needs Account API Tokens Write, so it can mint the
      app's scoped tokens; without it the stack uses `CLOUDFLARE_API_TOKEN`) and `CLOUDFLARE_ACCOUNT_ID`.
- [ ] `/infrastructure/github`: `GITHUB_PROVISIONING_TOKEN`, a fine-grained token on the app repositories with
      Secrets read and write (sets `INFISICAL_IDENTITY_ID`).
- [ ] **Langfuse, per app** (organization API keys, the only way to create projects, are Enterprise only):
      create project `<app>` in the shared org, a project API key per stage (Project settings, API keys), and put
      `LANGFUSE_PUBLIC_KEY`, `LANGFUSE_SECRET_KEY`, `LANGFUSE_BASE_URL` in the app's `/infrastructure/langfuse`
      for each environment. Listing `langfuse` in `providers` fails with this step.
- [ ] Only for the vendors any app lists, each in `/infrastructure/<vendor>`:

| Vendor | Keys | Where, minimum scope |
|---|---|---|
| sentry | `SENTRY_MANAGEMENT_TOKEN`, `SENTRY_ORG`, `SENTRY_AUTH_TOKEN` | Internal Integration token (Settings, Developer Settings) with Project Admin, Team Read and Issue & Event Read; the org slug (`bokendell`); one org auth token `bokendell-ci` (Settings, Auth Tokens: only a person can mint it), copied to every app for source-map uploads. Each app gets its own team `<app>`; `sentryProjects` (e.g. `["api", "app"]`) makes `<app>-<component>` projects and `SENTRY_DSN_<COMPONENT>` |
| grafana | `GRAFANA_CLOUD_ACCESS_POLICY_TOKEN`, `GRAFANA_STACK_ID`, `GRAFANA_REGION`, `GRAFANA_OTLP_ENDPOINT`, `GRAFANA_OTLP_INSTANCE_ID` | a Cloud access policy token with `accesspolicies:read`, `:write`, `:delete`; stack id, region and OTLP endpoint and instance id from the stack's OpenTelemetry page |
| posthog | `POSTHOG_MANAGEMENT_KEY`, `POSTHOG_ORGANIZATION_ID`, `POSTHOG_HOST` | personal API key with Project Write and Organization Read (organization scope); the org id; `https://us.i.posthog.com` (the SDK host). The org must be on pay-as-you-go (6 projects; set every product's billing limit to $0 to stay free). Each app gets one project for all stages plus `POSTHOG_ENVIRONMENT` per stage: register it as the `environment` super property and filter on it. Each stage also gets `POSTHOG_SECRET_KEY`, a `phs_` project secret key with `feature_flag:read` for server-side flag evaluation |
| openrouter | `OPENROUTER_PROVISIONING_KEY` | a provisioning key (Settings, Provisioning Keys); already in the root |
| resend | `RESEND_API_KEY`, `RESEND_DOMAIN_ID` | a full-access key on the bokendell team; the id of the shared sending domain (bokendell.com), so every app key sends only from it |
| upstash | `UPSTASH_EMAIL`, `UPSTASH_MANAGEMENT_API_KEY` | the account email and a management API key (Account, Management API) of a native pay-as-you-go account with a card on file |

**Per app:**

- [ ] **Infisical org.** One org per app, owned by an alias account (for example `you+<app>@gmail.com`),
      with your main email invited. Infisical Cloud lets a user create only one org of their own, and has
      no API to create one.
- [ ] **One project** in that org, and an **`admin` machine identity** (Universal Auth, org Admin).
- [ ] In the root org at `/apps/<app>/infisical` (`production`): `INFISICAL_PROJECT_ID`,
      `INFISICAL_ADMIN_CLIENT_ID`, `INFISICAL_ADMIN_CLIENT_SECRET`.
- [ ] **Inngest**: create the app (an alias account per app keeps each on its own free quota), then an
      Event Key and Signing Key per environment into `/infrastructure/inngest`.
- [ ] **RevenueCat**: create the project and a v2 secret key; apps, products and entitlements are code.
- [ ] **Expo**: `eas init` in the mobile app, then `EXPO_TOKEN`.
- [ ] **Apple**: the ASC key, if there's a mobile app; bundle ids and the listing are code.
- [ ] **Signup emails** for a vendor that needs its own account: Cloudflare Email Routing catch-all, distinct
      local parts, not `+` aliases (some vendors reject `+`).

---

## 2. Run the root provisioning stack

The root stack (`@bokendell/infra/provision`) does what is identical for every app, reading
`provision.json`. It runs from the laptop that holds the root credentials, from core:

```bash
pnpm --filter @bokendell/infra provision <app> plan     # ~/repos/bokendell/<app>/provision.json
pnpm --filter @bokendell/infra provision <app> deploy   # after the user approves the plan
```

Made by hand first, once per app (Infisical has no API for these, and no identity can grant itself a project):

- [ ] The app's Infisical org and its one project.
- [ ] `<app>-admin`: a machine identity, org role Admin, Universal Auth.
- [ ] On that identity's page, **Add to Product** → the app's project → Admin. Org Admin alone does not reach
      the project's secrets; without this every run fails with 403.
- [ ] Its client ID, a client secret and the project ID in the root's `/apps/<app>/infisical`
      (`INFISICAL_ADMIN_CLIENT_ID`, `INFISICAL_ADMIN_CLIENT_SECRET`, `INFISICAL_PROJECT_ID`). Turn on its
      delete protection: the setup depends on it.

It logs in as the `bokendell` account in `~/.config/bokendell/infisical.json`, then to the app's org as
that org's admin; state is in `~/.config/bokendell/provision-state/root`. Details are in core's
`packages/shared/infra/README.md` ("Provisioning an app").

It declares, in the app's project:

- the environments (the new project's `dev`, `staging`, `prod` renamed to the stages) and, in each,
  `/apps`, `/infrastructure`, `/infrastructure/access` and `/infrastructure/cloudflare`;
- three identities named by role, adopted by name (rename an existing one rather than adding one; the run
  renames identities it already holds in state):
  - `<app>-admin` (above): the runner's own login, nothing else uses it;
  - `<app>-member`: Universal Auth, project `member`, for people and agents, with one client secret per use
    named in `memberSecrets` (default `mac`, `cloud-agents`), so each can be revoked alone;
  - `<app>-reader`: GitHub OIDC bound to `repo:<owner>/<repo>:*`, project `viewer`, for CI;
- the repository's Actions secret `INFISICAL_IDENTITY_ID` = `<app>-reader` (a secret, not a variable);
- per stage, a Cloudflare account token `<app>-<stage>`, with `CLOUDFLARE_ACCOUNT_ID` and a generated
  `ALCHEMY_PASSWORD` (written only when absent);
- for each other vendor listed, in the shared bokendell org or account: Sentry project `<app>` and a client
  key per stage; a Grafana access policy `<app>` and a token per stage; PostHog project `<app>` (one for every
  stage); OpenRouter workspace `<app>` and a key per stage
  capped at $10 a month; a Resend sending key per stage; an Upstash database `<app>-<stage>` in the shared account (management keys cannot see team databases, and a user can create only 5 teams; move it with `move-to-team` at hand-off), capped at `upstashBudget` USD a month (a new database gets 20 when unset; an adopted one keeps its own). The values go to
  the app's `/infrastructure/<vendor>` in each environment; the table is in core's infra README.

It writes back to the root's `/apps/<app>/infisical`: `INFISICAL_READER_IDENTITY_ID`,
`INFISICAL_MEMBER_CLIENT_ID` and `INFISICAL_MEMBER_CLIENT_SECRET_<USE>` per use. Nothing in Infisical is deleted on removal.

Then, by hand until it is automated:

- [ ] Set `projectId` in the app's `packages/infra/src/app.ts` to `INFISICAL_PROJECT_ID`.
- [ ] Give each place its member secret: the `mac` one to `~/.config/bokendell/infisical.json` under the
      app's name, the `cloud-agents` one to the cloud environments.

Infisical's free plan counts **5 identities per org, humans and machines together**: the alias, your main
email, `<app>-admin`, `<app>-member` and `<app>-reader` make exactly five, so delete a leftover identity
before adding one (protected ones need delete protection turned off first, by hand). Free also means unlimited projects, 3
environments and no custom roles, and new projects refuse additional privileges: a built-in role is the only
grant.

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
- **Sentry**: Project Settings, Transfer Project, to the other org's owner email. Needs Owner in the source
  org; cross-region moves can fail. DSNs survive the move (unconfirmed: verify events still arrive).
- **PostHog**: project settings, move to another org you own or admin in, same region. The source org must
  keep at least one project (unconfirmed). The free plan allows one project per org.
- **Langfuse**: project settings, transfer to another org (needs `projects:transfer_org`).
- **Upstash**: `POST /v2/redis/move-to-team` moves a database to a team; moving to another account is
  unconfirmed. Free accounts get one database, so a shared account needs pay-as-you-go.
- **Resend**: no project to move; the domain moves by Domain Claim on the new team (DNS TXT check), keys are
  re-minted there.
- **OpenRouter**: no workspace transfer between organizations: make a new org, re-mint the keys.
- **Grafana**: no stack transfer found (unconfirmed); a new stack means new policies and tokens.

Verify after every migration. This whole class of bug is silent.
