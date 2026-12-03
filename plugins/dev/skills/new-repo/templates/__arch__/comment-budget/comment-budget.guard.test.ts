import { readFileSync } from "node:fs";
import { join } from "node:path";
import { createRepoScanner, findRepoRoot } from "@bokendell/standards/guard";
import { isGenerated } from "@bokendell/standards/rules/comment-budget";
import { describe, expect, it } from "vitest";
import { budget } from "./comment-budget.rules";

const BASELINE = "comment-budget.baseline.json";
const SKIPPED = /\/(dist|build|\.expo|\.next|\.turbo|__snapshots__)\/|\.d\.ts$/;
const scanner = createRepoScanner({ root: findRepoRoot(__dirname) });

const counts = new Map(
	[...scanner.treeSources("apps"), ...scanner.treeSources("packages")]
		.filter(({ path, source }) => !SKIPPED.test(path) && !isGenerated(path, source))
		.map(({ path, source }) => [path, budget.countedCommentLines(path, source).length] as const),
);
const baseline = JSON.parse(readFileSync(join(__dirname, BASELINE), "utf8"));

describe("comment-budget", () => {
	it("grows no file's comments past its baseline, and no new file past the allowance", () => {
		expect(budget.overBudget(counts, baseline)).toEqual([]);
	});

	it("records today's counts: after a purge, regenerate with `vitest -u`", async () => {
		await expect(`${JSON.stringify(budget.baselineOf(counts), null, "\t")}\n`).toMatchFileSnapshot(
			`./${BASELINE}`,
		);
	});
});
