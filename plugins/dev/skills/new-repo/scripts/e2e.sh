#!/bin/sh
# e2e.sh <project-template-dir> [tarball-dir]
# The new-repo skill's own test: builds a throwaway repo from project-template plus this skill's
# templates, the way the skill's steps say, and fails unless standards seed, check, guard,
# gate --self-test and gate (plain and --full, with a real change) pass. With a tarball dir, the
# @bokendell/configs and @bokendell/standards tarballs there replace the published ones.
set -eu
TEMPLATE=$(cd "$1" && pwd)
TARBALLS=${2:-}
SKILL=$(cd "$(dirname "$0")/.." && pwd)
WORK=$(mktemp -d "${TMPDIR:-/tmp}/new-repo-e2e.XXXXXX")
REPO="$WORK/acme"
mkdir -p "$REPO"
echo "e2e: $REPO"

# 1. root boilerplate, 4-6. AGENTS, docs, lint and format, 7. presets, 9. gate
(cd "$TEMPLATE" && git archive HEAD) | tar -x -C "$REPO"
cp -R "$SKILL/templates/." "$REPO/"
cd "$REPO"
for f in package.json AGENTS.md standards.config.ts README.md; do
  sed -i.bak -e 's/_app/acme/g' -e 's/<prefix>/acme/g' -e 's/<Product>/Acme/g' -e 's#<org>/<repo>#acme/acme#g' "$f"
  rm -f "$f.bak"
done

# 2. workspace, catalog, scripts, one package
node - "$TARBALLS" <<'EOF'
const fs = require("node:fs");
const tarballs = process.argv[2];
const pkg = JSON.parse(fs.readFileSync("package.json", "utf8"));
pkg.type = "module";
Object.assign(pkg.scripts, {
	lint: "oxlint --type-aware",
	format: "oxfmt",
	"check:standards": "standards check",
	guard: "standards guard",
	gate: "standards gate",
	"check-types": "turbo run check-types",
	test: "turbo run test",
});
for (const dep of ["oxlint", "oxlint-tsgolint", "oxfmt", "turbo", "vitest"]) pkg.devDependencies[dep] = "catalog:";
fs.writeFileSync("package.json", `${JSON.stringify(pkg, null, "\t")}\n`);
let ws = fs.readFileSync("pnpm-workspace.yaml", "utf8").trimEnd();
ws += "\n  oxlint: ^1.85.0\n  oxlint-tsgolint: ^7.0.2003\n  oxfmt: 0.73.0\n  turbo: ^2.9.16\n  vitest: 5.0.2\n";
if (tarballs)
	ws += `\noverrides:\n  '@bokendell/configs': file:${tarballs}/bokendell-configs-0.2.7.tgz\n  '@bokendell/standards': file:${tarballs}/bokendell-standards-0.1.0.tgz\n`;
fs.writeFileSync("pnpm-workspace.yaml", ws);
fs.mkdirSync("packages/core/src", { recursive: true });
fs.writeFileSync(
	"packages/core/package.json",
	`${JSON.stringify({ name: "@bokendell/acme-core", private: true, type: "module", scripts: { "check-types": "tsc --noEmit", test: "vitest run" }, devDependencies: { typescript: "catalog:", vitest: "catalog:" } }, null, "\t")}\n`,
);
fs.writeFileSync(
	"packages/core/tsconfig.json",
	`${JSON.stringify({ compilerOptions: { strict: true, module: "ESNext", moduleResolution: "bundler", target: "ES2023", noEmit: true, types: [] }, include: ["src"] }, null, "\t")}\n`,
);
fs.writeFileSync("packages/core/src/greet.ts", "export const greet = (name: string): string => `Hello, ${name}`;\n");
fs.writeFileSync(
	"packages/core/src/greet.test.ts",
	'import { expect, it } from "vitest";\nimport { greet } from "./greet";\n\nit("greets by name", () => {\n\texpect(greet("Ann")).toBe("Hello, Ann");\n});\n',
);
fs.writeFileSync("turbo.json", `${JSON.stringify({ tasks: { "check-types": {}, test: {} } }, null, "\t")}\n`);
fs.appendFileSync(".gitignore", "\n.gate-evidence\n.gate-lock*\n.turbo\nnode_modules\n");
EOF

git init -q
pnpm install >/dev/null

# 10. seed, check; 7. comment baseline at zero
pnpm exec standards seed
pnpm exec standards check
pnpm exec standards guard --update >/dev/null
pnpm exec standards guard

# 12. commit, a remote to compare against, then the gate
git ls-files -o --exclude-standard > "$WORK/files.txt"
git add --pathspec-from-file="$WORK/files.txt"
git -c user.email=e2e@example.invalid -c user.name=e2e -c commit.gpgsign=false commit -q --no-verify -m init
git init -q --bare "$WORK/remote.git"
git remote add origin "$WORK/remote.git"
git push -q --no-verify origin HEAD:main
git fetch -q origin
pnpm exec lefthook install >/dev/null
pnpm exec standards gate --self-test
echo 'export const bye = (name: string): string => `Bye, ${name}`;' >> packages/core/src/greet.ts
pnpm exec standards gate
pnpm exec standards gate --full
echo "e2e: new-repo passed in $REPO"
