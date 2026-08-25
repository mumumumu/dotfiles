---
name: wt
description: "Start a new herdr git worktree from a Linear ticket id in any connected org (Mighty M-*, dili DILI-*). Resolves the ticket via that org's Linear MCP, builds a Linear-style branch slug, creates a herdr worktree on the branch, and starts a Claude Code instance in its pane already planning the ticket. Use when the user gives a ticket id (e.g. M-745, DILI-312, 'start a worktree for M-745', '/wt DILI-312')."
---

# wt — ticket → herdr worktree

Given a Linear ticket id from any connected org, create a new herdr worktree on a Linear-style
branch and leave a Claude Code instance running in it, planning the ticket. The current pane keeps
focus — the new worktree works in the background until the user switches to it.

Ticket id comes from the skill args (e.g. `M-745`, `DILI-312`, case-insensitive). If none given,
ask for it and stop.

## Org routing

Each org has its own streamlinear MCP server (token = one workspace). Route by the team prefix —
the text before the `-` in the ticket id, uppercased.

| Team prefix | Linear MCP tool               | Branch prefix |
|-------------|-------------------------------|---------------|
| `M`         | `mcp__linear-mighty__linear`  | `jeff/`       |
| `DILI`      | `mcp__linear-dili__linear`    | `jeff/`       |

Routing is verifiable, not guessed: each `mcp__linear-*__linear` tool description lists its team
key (e.g. `Teams (workflow states):\n  M: ...`). If the prefix isn't in the table, load the
`mcp__linear-*__linear` tools (ToolSearch `linear`) and match the prefix to the tool whose
description names that team key. If no tool matches, tell the user that org's MCP server isn't
connected and stop — never guess a tool or a title.

## Preconditions

- `HERDR_ENV` must be `1`. If not, say not running inside herdr and stop.
- The routed `mcp__linear-*__linear` tool must be loaded (ToolSearch `select:<tool>` if deferred).

## Steps

1. **Parse id.** Split on `-`: team prefix (uppercase, e.g. `DILI`) + number. Lookup id =
   uppercase (`DILI-312`); branch id = lowercase (`dili-312`).

2. **Pick tool + branch prefix** from the routing table.

3. **Fetch title.** Call the routed tool `{action: "get", id: "DILI-312"}`. Take the issue title
   (text after `**DILI-312**:`). On failure, report and stop.

4. **Build branch slug.** `<branch-prefix><id-lower>-<title-slug>`.
   - title-slug = title lowercased, every run of non-alphanumeric → single `-`, trim leading/
     trailing `-`.
   - Example: `M-745` "[POLICY] Update police report and insurance intake workflows" →
     `jeff/m-745-policy-update-police-report-and-insurance-intake-workflows` (matches Linear's URL slug).

5. **Create worktree.**
   ```bash
   herdr worktree create --branch "<branch>" --label "<id-lower>" --no-focus --json
   ```
   Parse `result.workspace.workspace_id`, `result.root_pane.pane_id`, `result.worktree.path`.

6. **Start Claude Code in the new pane, in auto mode.**
   ```bash
   herdr agent start "<id-lower>" --kind claude --pane "<root_pane_id>" -- --permission-mode auto
   ```
   Auto, not `--permission-mode plan`: the instance has to fetch the ticket and read the repo
   without stopping for permission on every call. It stays in auto for the whole session, so the
   step 7 prompt has to tell it to enter plan mode itself — auto mode otherwise goes straight from
   reading the ticket to editing code.

   The pane must be at its shell prompt, which a freshly created worktree pane is. The command
   waits for the agent to become ready (default 30s) and only succeeds once Claude is detected in
   that terminal, so no polling is needed. If it fails, stop and report — step 7 has nothing to
   talk to, and the worktree is still usable by hand.

7. **Seed it with the ticket.**
   ```bash
   herdr agent prompt "<root_pane_id>" "Work on <TICKET-UPPER>: <title>. Read the ticket in Linear first, then enter plan mode and write up a plan for tackling it for my review. Don't change any code until I approve the plan."
   ```
   The Linear fetch comes before plan mode on purpose — plan mode is the review gate, not the
   research gate.

   No `--wait`: planning takes as long as it takes, and this skill has nothing to do with the
   answer. Pass the text as one shell argument and watch for quotes in the ticket title.

8. **Report** branch, workspace id/label, checkout path (`result.worktree.path`), and that a Claude
   instance is drafting a plan there for the user to review — they have to switch to that workspace
   to see it.

## Notes

- **Worktree lands in the focused workspace's repo.** `herdr worktree create` (no `--cwd`) branches
  off whatever repo is focused — so the ticket's org should match the current repo's project. If the
  focused repo's repo name doesn't obviously match the ticket's org (e.g. a `DILI-*` ticket while
  focused on `mighty-v3`), confirm the target repo with the user before creating, and pass
  `--cwd <repo-path>` to `herdr worktree create` to point at the right repo.
- Branch exists already → `herdr worktree create` errors; surface it, offer
  `herdr worktree open --branch <branch>` to attach instead.
- Do not push or run setup commands unless asked — create, start Claude, seed the ticket, done.
- The seed prompt is a starting point, not a spec. Don't pad it with a plan, an approach, or
  instructions cribbed from this session; the new instance reads the ticket itself.

## Adding an org

Add a streamlinear MCP server named `linear-<org>` with that org's `LINEAR_API_TOKEN`
(user scope, `~/.claude.json` `mcpServers`), then add a routing-table row mapping the team prefix
to `mcp__linear-<org>__linear`. The tool's own description will confirm its team key.
