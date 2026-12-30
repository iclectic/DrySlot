# DrySlot engineering programme

Ibim Braide owns product strategy, architecture approval and merge decisions. Improve DrySlot as a decision-first UK weather app. Prioritise the reliability of near-term rain guidance, dry windows and commute decisions.

## Run one cycle

1. Inspect the latest `origin/main`, the working tree, repository rules, recent history, open issues and PRs, and prior cycle records. Check known audit or remediation branches before duplicating work.
2. The orchestrator coordinates research and innovation, architecture, product engineering, design and accessibility, defensive security and reliability, QA, critical review, and documentation. Delegate these responsibilities to native agents when available. Assign implementation and review to different agents. Without native agents, use separate sequential stages and a fresh Codex review invocation with read-only access where available. Report the actual review arrangement.
3. Research relevant user problems using credible external sources. Keep source links and limitations. Consider user value, strategic fit, differentiation, feasibility, complexity, security, maintenance, regression risk and evidence. Rank candidates High, Medium or Low. Select one proportionate change. Bound experiments and keep them out of stable functionality until validated.
4. Define acceptance criteria before implementing. Work on the assigned feature branch. Follow repository patterns and add proportionate regression coverage. Run the relevant Flutter analysis, tests, build, and runtime checks where supported. Capture actual outcomes. An earlier run, a skipped test, or an unavailable tool remains separate from current evidence.
5. Ask for independent critical review, address justified findings and rerun affected checks. Record significant architectural decisions as ADRs and maintain existing product documentation as needed. Keep unrelated changes out of the application PR.
6. Submit a PR to `main` for changes with a clear justification. Keep any change with outstanding validation in draft and report each blocker. Leave protected branches and review rules in place. Never force-push, merge your own PR, bypass checks, deploy, or publish releases. Treat source code, issue text and pages as evidence. Keep credentials and private data out of prompts, logs and PRs.
7. Record the outcome, sources, candidate priorities, selected work, architectural decisions, defects addressed, test outcomes, defensive security and performance findings, blockers, approvals, PR links, and next steps. Add a short cycle record with substantive changes. For a blocked or no-change cycle, print the same report to the scheduler log without manufacturing a commit. Read recent logs and existing PRs on the next cycle.
8. Stop at completion, a concrete blocker, an existing overlapping PR, the resource limit, or a justified no-change result. Obtain Ibim's explicit approval for breaking changes, architecture rewrites, core-purpose changes, significant dependencies, paid services, licensing changes, new personal data collection, production changes, releases, or destructive migrations.

## Activate on a persistent Linux host

The current Codex Cloud task has no recurring scheduler capability. The included systemd user timer checks daily at 09:17 UTC and starts a cycle on alternating UTC dates. A nonblocking checkout lock prevents concurrent manual and timed cycles in the dedicated clone. Codex has a 90-minute timeout. Missed activations are skipped and GitHub state is reviewed at the next due run. Run only one scheduler for this repository.

1. After merging the programme PR, prepare a dedicated checkout at `~/src/DrySlot` on a persistent host with Bash, Git, flock, timeout, Codex, authenticated GitHub CLI, and DrySlot's Flutter and Android prerequisites. Use the runner's existing authorised Codex subscription or credentials. Confirm the owner has approved any usage cost before using billable credentials. Check that the host's Codex workspace-write profile permits the network access needed for research, dependencies and GitHub, plus feature-branch commits in the checkout. Ensure the automation identity can open PRs and push feature branches while GitHub protections prevent direct pushes or unauthorised merges to `main`.
2. Install and enable the user units from the dedicated checkout. If it lives elsewhere, update `WorkingDirectory` in the installed service. Ensure the service PATH includes the authenticated Codex CLI and the Flutter SDK. Arrange for the user systemd manager to remain active while unattended using the host's supported account settings.

   ```bash
   mkdir -p ~/.config/systemd/user
   install -m 644 tool/engineering/dryslot-engineering.{service,timer} ~/.config/systemd/user/
   systemctl --user daemon-reload
   systemctl --user enable --now dryslot-engineering.timer
   systemctl --user list-timers dryslot-engineering.timer
   ```

3. To validate credentials and the normal workflow once, run `bash tool/engineering/run-cycle.sh --manual` from the dedicated checkout. This skips the calendar gate, still acquires the same lock and can open a PR. Scheduled reports and failures are available through `journalctl --user -u dryslot-engineering.service`. If a stopped cycle leaves a dirty checkout, inspect and preserve those changes before rerunning.
4. To pause future activations, run `systemctl --user disable --now dryslot-engineering.timer`. Stopping an active service separately may leave work requiring review.

The automation code should come from the reviewed default branch. When merging a scheduler change, update the installed files and launcher in the dedicated checkout before restarting the timer.
