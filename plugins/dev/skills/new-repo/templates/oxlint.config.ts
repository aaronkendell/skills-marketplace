import strict from "@bokendell/configs/oxlint/strict";
import { defineConfig } from "oxlint";

export default defineConfig({
	...strict,
	ignorePatterns: [...strict.ignorePatterns],
	rules: { ...strict.rules },
	overrides: [...strict.overrides],
});
