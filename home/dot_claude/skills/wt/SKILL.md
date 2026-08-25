---
name: wt
description: "Start a new herdr git worktree from a Linear ticket id in any connected org (Mighty M-*, dili DILI-*). Resolves the ticket via that org's Linear MCP, builds a Linear-style branch slug, creates a herdr worktree on the branch without stealing focus, starts a background Claude Code session planning the ticket, and boots the docker stack in a second 'docker' tab. Use when the user gives a ticket id (e.g. M-745, DILI-312, 'start a worktree for M-745', '/wt DILI-312')."
---

# wt — ticket → herdr worktree

Given a Linear ticket id from any connected org, create a new herdr worktree on a Linear-style
branch, boot the docker stack in a second tab named `docker`, and leave a Claude Code session
planning the ticket. The current pane keeps focus — everything runs in the background until the
user switches to it.

Ticket id comes from the skill args (e.g. `M-745`, `DILI-312`, case-insensitive). If none given,
ask for it and stop.

## Org routing

Each org has its own streamlinear MCP server (token = one workspace). Route by the team prefix —
the text before the `-` in the ticket id, uppercased.

| Team prefix | Linear MCP tool              | Branch prefix |
| ----------- | ---------------------------- | ------------- |
| `M`         | `mcp__linear-mighty__linear` | `jeff/`       |
| `DILI`      | `mcp__linear-dili__linear`   | `jeff/`       |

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

   `--no-focus` keeps the user's current pane focused — the new workspace runs in the background.
   Parse `result.workspace.workspace_id`, `result.root_pane.pane_id`, `result.worktree.path`.

6. **Start docker containers in a second tab.** Pick the start command by inspecting the
   checkout (`result.worktree.path`):
   - `bin/wt` exists → `bin/wt up` (worktree-aware: shared infra + per-checkout app stack)
   - else `docker-compose.yml`/`compose.yml` exists → `docker compose up`
   - else skip this step and mention no docker setup was found.

   ```bash
   herdr tab create --workspace <workspace_id> --cwd <worktree-path> --label docker --no-focus
   ```

   `tab create` emits JSON by default and takes no `--json` flag. It returns `result.tab` and
   `result.root_pane` — parse `result.root_pane.pane_id`, then:

   ```bash
   herdr pane run "<docker_pane_id>" "<start command>"
   ```

   `--cwd` already put the tab in the checkout, so the command needs no `cd`. Don't wait for the
   containers to come up — they boot in the background.

7. **Start Claude Code in the worktree's root pane, in plan mode.**

   ```bash
   herdr agent start "<id-lower>" --kind claude --pane "<root_pane_id>" -- --permission-mode plan
   ```

   Plan mode, not auto: `useAutoModeDuringPlan` is on by default, so the auto-mode classifier
   reviews the session's shell and MCP calls during planning instead of prompting. The instance
   fetches the ticket and reads the repo unattended, and plan mode still structurally blocks edits
   until the user approves — auto mode would rely on the step 8 prompt asking nicely.

   The pane must be at its shell prompt, which a freshly created worktree pane is. The command
   returns only once Herdr detects Claude ready for input (30s default timeout), so no polling is
   needed. If it returns `agent_not_ready`, the name is still usable — `herdr agent wait
   "<id-lower>" --until idle` before step 8 rather than prompting into a blocked UI. If it fails
   outright, stop and report; the worktree is still usable by hand.

8. **Seed it with the ticket.**

   ```bash
   herdr agent prompt "<id-lower>" "Work on <TICKET-UPPER>: <title>. Fetch the full ticket from Linear (id <TICKET-UPPER>) for the description and acceptance criteria, explore the relevant code, and propose an implementation plan."
   ```

   No `--wait`: planning takes as long as it takes, and this skill has nothing to do with the
   answer. Pass the text as one shell argument and watch for quotes in the ticket title.

9. **Report** branch, workspace id/label, checkout path (`result.worktree.path`), that a Claude
   session is planning the ticket in the background workspace (the user can switch to it when
   ready), and which docker command is running in the `docker` tab.

## Notes

- **Worktree lands in the focused workspace's repo.** `herdr worktree create` (no `--cwd`) branches
  off whatever repo is focused — so the ticket's org should match the current repo's project. If the
  focused repo's repo name doesn't obviously match the ticket's org (e.g. a `DILI-*` ticket while
  focused on `mighty-v3`), confirm the target repo with the user before creating, and pass
  `--cwd <repo-path>` to `herdr worktree create` to point at the right repo.
- Branch exists already → `herdr worktree create` errors; surface it, offer
  `herdr worktree open --branch <branch> --no-focus --json` to attach instead (and only start the
  Claude session if the user takes that offer — `worktree open` also returns
  `result.root_pane.pane_id`).
- Do not push or run other setup commands (installs, migrations, seeds) — just the worktree,
  the docker tab, and the planning session, all in the background.
- The seed prompt is a starting point, not a spec. Don't pad it with a plan, an approach, or
  instructions cribbed from this session; the new instance reads the ticket itself.

## Adding an org

Add a streamlinear MCP server named `linear-<org>` with that org's `LINEAR_API_TOKEN`
(user scope, `~/.claude.json` `mcpServers`), then add a routing-table row mapping the team prefix
to `mcp__linear-<org>__linear`. The tool's own description will confirm its team key.
