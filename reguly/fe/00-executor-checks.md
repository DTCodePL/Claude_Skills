## FE · Executor Checks

Check only your own files, with quiet output: `npx --no-install eslint <files>`, `npx --no-install prettier --check <files>`, `ng test --include <spec>`. Never run `npm install`, `lint:fix`, `format`, or a full build or test run inside a shared wave.

**Browser.** Playwright MCP runs with `--isolated`, so every browser session starts logged out: log in with the project's test account at the start, with Playwright MCP and `pwcli` alike. Keep the scenario's forbidden actions and take no irreversible action. Never run parallel actions on one tab, and check `location.href` before every screenshot. Claude subagents take no screenshots.
