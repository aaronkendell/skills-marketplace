import { describe, expect, it } from "vitest";
import { checkDesignScale } from "./design-scale.rules";

const rules = (path: string, source: string) =>
	checkDesignScale([{ path, source }]).map((finding) => finding.rule);

describe("design-scale (planted)", () => {
	it("flags a hand-set corner, an unknown corner key and a raw colour in painting code", () => {
		expect(rules("packages/ui/src/x.tsx", 'cn("rounded-[14px]")')).toEqual(["radius-from-token"]);
		expect(rules("packages/ui/src/x.tsx", 'cn("rounded-md")')).toEqual(["radius-known-kind"]);
		expect(rules("packages/ui/src/x.tsx", '{ color: "#ff0000" }')).toEqual(["colour-from-token"]);
	});

	it("leaves code that does not paint alone", () => {
		expect(rules("packages/db/src/x.ts", '{ color: "#ff0000" }')).toEqual([]);
	});
});
