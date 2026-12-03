import { describe, expect, it } from "vitest";
import { budget } from "./comment-budget.rules";

describe("comment-budget (planted)", () => {
	it("counts narration and keeps this repo's pragmas", () => {
		expect(budget.countedCommentLines("a.ts", "// load the rows first\nconst a = 1;\n")).toEqual([1]);
		expect(budget.countedCommentLines("a.ts", "// shortcut: no paging yet, T-1\nconst a = 1;\n")).toEqual([]);
	});

	it("fails a new file past the allowance", () => {
		expect(budget.overBudget(new Map([["new.ts", budget.allowance + 1]]), {})).toHaveLength(1);
	});
});
