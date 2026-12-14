import { type App, names } from "@bokendell/infra";

/**
 * The app as @bokendell/infra sees it. `projectId` is the app org's Infisical project, `INFISICAL_PROJECT_ID` in
 * the root org's `/apps/<app>/infisical` (see README). Login is `INFISICAL_CLIENT_ID` / `_SECRET` (the `<app>-local`
 * identity) on a laptop and `INFISICAL_TOKEN` (the `<app>-ci` identity, GitHub OIDC) in CI.
 */
export const APP: App = {
	name: "<app>",
	projectId: "00000000-0000-0000-0000-000000000000",
	stages: ["development", "stage", "production"],
};
export const NAMES = names(APP);

/** Infisical folder to the keys the stack reads from it, at the stage's environment. */
export const APP_FOLDERS = {
	"/infrastructure/cloudflare": ["CLOUDFLARE_API_TOKEN", "CLOUDFLARE_ACCOUNT_ID", "ALCHEMY_PASSWORD"],
} as const;
