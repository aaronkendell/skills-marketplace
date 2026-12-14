import { join } from "node:path";
import * as Cloudflare from "@alchemy.run/cloudflare";
import { secretsLayer, state } from "@bokendell/infra";
import * as Alchemy from "alchemy";
import * as Effect from "effect/Effect";
import { APP, APP_FOLDERS, NAMES } from "./src/app.ts";

/** The app, one Worker per stage: `pnpm deploy:app --stage stage`, or `--stage pr-<n>` for a preview. */
export default Alchemy.Stack(
	"App",
	{
		providers: Cloudflare.providers(),
		state: state(APP),
		secrets: ({ stage }) => [secretsLayer(APP, stage, APP_FOLDERS)],
	},
	Effect.gen(function* () {
		const { stage } = yield* Alchemy.Stack;
		if (!NAMES.isStage(stage))
			throw new Error(`infra: unknown stage "${stage}" (${NAMES.stages.join(" | ")} | pr-<n>)`);
		const worker = yield* Cloudflare.Worker("Worker", {
			name: NAMES.workerName(stage),
			main: join(import.meta.dirname, "src/worker.ts"),
			compatibility: { date: "2026-11-30", flags: ["nodejs_compat"] },
		});
		return { stage, url: worker.url };
	}),
);
