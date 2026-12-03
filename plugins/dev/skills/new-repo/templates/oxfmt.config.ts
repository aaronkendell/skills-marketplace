import base from "@bokendell/configs/oxfmt";
import { defineConfig } from "oxfmt";

export default defineConfig({ ...base, ignorePatterns: [...base.ignorePatterns] });
