import { defineStandardsConfig } from "@bokendell/standards/config";

export default defineStandardsConfig({
	localPrefix: "<prefix>",
	bannedVendors: [],
	gate: {
		defaultBase: "origin/main",
		shards: ["static", "lint", "types", "unit", "guards"],
		fullEvidence: { "check-types": "check-types:full" },
		lockScript: "node_modules/@bokendell/standards/src/packages/gate/gate-lock.sh",
		heavyJobs: ["check-types", "lint", "unit-tests", "guard-tests"],
	},
});
