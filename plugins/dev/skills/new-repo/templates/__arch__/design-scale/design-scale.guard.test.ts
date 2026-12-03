import { createRepoScanner, findRepoRoot } from "@bokendell/standards/guard";
import { describe, expect, it } from "vitest";
import { checkDesignScale } from "./design-scale.rules";

const scanner = createRepoScanner({ root: findRepoRoot(__dirname) });
const files = scanner.sourceFiles(["apps", "packages"]);

describe("every corner, colour and size comes from a token", () => {
	it("has no hand-set value in painting code", () => {
		expect(checkDesignScale(files)).toEqual([]);
	});
});
