import { defineStandardsConfig } from "@bokendell/standards/config";

export default defineStandardsConfig({
	localPrefix: "<prefix>",
	// The default presets: no repo vocabulary needed. A repo with UI adds "design-scale" and "copy".
	presets: {
		hygiene: {},
		comments: { pragmas: ["shortcut"] },
		docs: { bannedVendors: [] },
		tests: {
			infraModules: /^@bokendell\/(redis|events|emails|storage|analytics|push-notifications|realtime|sms|discord)(\/.*)?$/,
			workspaceModules: /^@bokendell\/<prefix>-/,
		},
	},
	gate: {
		defaultBase: "origin/main",
		shards: ["static", "lint", "types", "unit"],
		fullEvidence: { "check-types": "check-types:full" },
		lockScript: "node_modules/@bokendell/standards/src/packages/gate/gate-lock.sh",
		heavyJobs: ["check-types", "lint", "unit-tests"],
	},
});
