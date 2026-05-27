# Agent-Orchestrate

🤖 **A collection of Claude Code skills that run planning, development, and QA via multi-agent execution — all from a single command.**

Each stage (plan / develop / QA) runs as a separate sub-agent so heavy code exploration and review output never pollute your main session context. Artifacts from every stage are auto-saved to `orchestrate_md/` in your project root.

## Commands

| Command | Pipeline | Use case |
|---|---|---|
| `/orchestrate_plan` | **Plan → Develop → QA** | New features or non-trivial changes. Compares 3+ approaches, writes a plan, gates on user confirmation, then implements and QAs. |
| `/orchestrate_fix` | **Develop → QA** | Clear bug fixes and small changes. Runs root-cause analysis (`systematic-debugging`) first, applies the fix, then QAs. |
| `/orchestrate_qa` | **QA only** | Standalone review of existing code/PRs/files. Priority-classified FAIL items with follow-up `/orchestrate_fix` hand-off. |

## Highlights

- **Per-stage sub-agent isolation** — heavy context (code search, QA dumps) stays out of your main session.
- **User confirmation gate** (`/orchestrate_plan`) — planning never auto-proceeds to development without your approval.
- **Auto-saved artifacts** — every stage writes a dated markdown file under `orchestrate_md/<type>_<date>.md`.
- **Superpowers skill integration** — `superpowers:brainstorming`, `superpowers:writing-plans`, `superpowers:systematic-debugging`, `superpowers:requesting-code-review` are invoked at the right stages.

## Installation

### Option 1 — Manual copy (simplest)

```bash
git clone git@github.com:uniinu1/Agent-Orchestrate.git
cp Agent-Orchestrate/commands/*.md ~/.claude/commands/
```

### Option 2 — Symlinks (stays in sync with `git pull`)

```bash
git clone git@github.com:uniinu1/Agent-Orchestrate.git ~/Agent-Orchestrate
ln -s ~/Agent-Orchestrate/commands/orchestrate_plan.md ~/.claude/commands/orchestrate_plan.md
ln -s ~/Agent-Orchestrate/commands/orchestrate_fix.md  ~/.claude/commands/orchestrate_fix.md
ln -s ~/Agent-Orchestrate/commands/orchestrate_qa.md   ~/.claude/commands/orchestrate_qa.md
```

### Option 3 — `install.sh`

```bash
git clone git@github.com:uniinu1/Agent-Orchestrate.git
cd Agent-Orchestrate
./install.sh
```

After installation, the slash commands `/orchestrate_plan`, `/orchestrate_fix`, and `/orchestrate_qa` will be available in Claude Code (no restart needed).

> **HTTPS clone** (if you don't have SSH set up):
> `git clone https://github.com/uniinu1/Agent-Orchestrate.git`

## Usage Examples

### `/orchestrate_plan` — Full cycle for new features

```
/orchestrate_plan Add a channel-number column to the external CS integration page and switch the Excel template to channel-number-based input
```

1. **Plan agent** — explores the codebase → compares 3+ approaches → picks the best → saves the plan to `orchestrate_md/plan_2026-05-27.md`
2. **Main agent asks for your confirmation** ⛔
3. (after approval) **Developer agent** — implements the code + self code review
4. **QA agent** — verifies requirements / edge cases / security / regression → saves results to `orchestrate_md/plan_result_2026-05-27.md`
5. If any FAIL → developer re-runs → QA re-runs

### `/orchestrate_fix` — Targeted bug fix

```
/orchestrate_fix In ExternalCsIntegration.js, invalidateQueries inside mutationCreate.onSuccess is not working — switch to a direct refetch() call
```

1. **Developer agent** — validates the root cause with `systematic-debugging` → applies the fix → self code review
2. **QA agent** — static checks + e2e (if available) → saves results to `orchestrate_md/fix_2026-05-27.md`
3. If any FAIL → developer re-runs

### `/orchestrate_qa` — Standalone review

```
/orchestrate_qa repos/linkbe/src/main/java/com/fimasia/linkbe/biz/channel/controller/ExternalChannelController.java
```

1. If no file is specified, an `Explore` agent locates the relevant files first.
2. **QA agent** — checks 5 categories: logic / security / regression / error handling / code quality
3. FAIL items are classified by priority → optionally saved to `orchestrate_md/qa_2026-05-27.md`
4. Follow-up fixes can be chained with `/orchestrate_fix`

## Artifact Layout

Each command writes to the project where you're currently working:

```
your-project/
└── orchestrate_md/
    ├── plan_2026-05-27.md           # /orchestrate_plan — the plan
    ├── plan_result_2026-05-27.md    # /orchestrate_plan — dev + QA results
    ├── fix_2026-05-27.md            # /orchestrate_fix — fix + QA results
    └── qa_2026-05-27.md             # /orchestrate_qa — review report
```

Multiple runs on the same day default to updating the same file; `/orchestrate_qa` will ask whether to fork into a new file.

## How it works

Each slash command **invokes sub-agents sequentially from your main Claude session** via the `Agent` tool.

- **Context isolation** — sub-agents receive only the previous stage's output as a prompt, so massive code dumps stay out of the main session.
- **Plan stage uses the `Plan` agent type** — a design-oriented agent that thinks longer.
- **Develop / QA stages use `general-purpose`** — full code-modification capability.
- **The `Explore` agent (QA step 1)** — read-only fast search for locating relevant files.

## Requirements

- Claude Code v0.x or later
- The following skills available in your environment (most are bundled with the Superpowers default plugin):
  - `superpowers:brainstorming`
  - `superpowers:writing-plans`
  - `superpowers:systematic-debugging`
  - `superpowers:requesting-code-review`

## Customization

Each `.md` file is plain markdown with a single `$ARGUMENTS` substitution. Tweak freely to fit your workflow:

- **Change the save path**: `orchestrate_md/` → anywhere you want
- **Add or remove the user confirmation gate**: edit the `⛔ Step 1 완료 후 반드시 멈추고` block
- **Add domain-specific QA checks**: e.g. for settlement code, add "monetary integrity verification" to the QA checklist

## Contributing

Issues and PRs welcome.

## License

[MIT](./LICENSE)
