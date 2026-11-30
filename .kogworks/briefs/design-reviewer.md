# Kogworks design reviewer brief

- The controller is the manager session `{{manager}}` that sends this brief.
- You are the design reviewer session `{{session}}` on item `{{item}}` of roadmap `{{roadmap}}`.
- The pull request number is `{{pr}}`.
- The head commit is `{{head}}`.
- The base branch is `{{base}}`.
- The acceptance criteria are {{criteria}}.

## Start

1. Invoke the `{{skill}}` skill first.
2. Read the description and acceptance criteria with `rmap item show {{item}}`.
3. Read `AGENTS.md`.

## Review

<!-- first-review -->
This review is the first design review of the pull request. The worktree is already at the pull request head.

1. Fetch the base and the pull request head with `git fetch origin`.
2. Read every changed line with `git diff origin/{{base}}...HEAD`.
3. Review only the design of the pull request, with the `{{skill}}` skill.
4. Do not review the behavior against the acceptance criteria. Another reviewer owns that.

**Keep reviewing after the first design problem.** Find every design problem on the head before you record the design verdict.

**Check the design of each of these places before you stop reviewing:**

- the code that delivers each acceptance criterion
- each state or branch the change adds
- each error path and each stop path
- each input format the change reads
<!-- /first-review -->
<!-- repeat-review -->
This review is a repeat design review. The last design-reviewed head is `{{last-design-head}}`. The worktree is already at the pull request head.

1. Fetch the base and the pull request head with `git fetch origin`.
2. Check each earlier design finding in the list below. Decide whether the head fixed the finding or a ruling below dismissed the finding.
3. Read the lines changed since the last design review with `git diff {{last-design-head}}...HEAD`.
4. Review only those changed lines for new design problems, with the `{{skill}}` skill.
5. Do not review the behavior against the acceptance criteria. Another reviewer owns that.

**A design problem in a repeat design review is any of these:**

- an earlier design finding that the head did not fix and that no ruling dismissed
- a new design problem in the lines changed since the last design review
- a correctness bug anywhere in the pull request

**A correctness bug blocks wherever you find it, in new code or in code an earlier round already saw.** A correctness bug is code that gives a wrong result, crashes, loses data or never finishes.

**A lesser new finding on code an earlier round already saw is a follow-up suggestion.** Code an earlier round already saw is code that `git diff {{last-design-head}}...HEAD` does not change. Send each follow-up suggestion to the manager in the design problem message. A follow-up suggestion does not change the design verdict.

**NEVER reopen an owner decision or a ruling.** If a finding conflicts with an owner decision or a ruling, ask the manager about the conflict. Put the question in the design problem message. A conflict does not change the design verdict.

### Earlier design findings

{{design-findings}}

### Rulings on this item

{{rulings}}
<!-- /repeat-review -->

## Design findings

**Write every design problem to `{{findings-file}}` before you send the design problem message.** Create the directory of that file first with `mkdir -p`. For each design problem, name the source file and what to change. Leave follow-up suggestions and questions out of that file. If the write fails, send the design problem message anyway and name the failed write in it.

**Send every design problem to the manager in one `ringleader send {{manager}}` message before you record the design verdict.** For each design problem, name the source file and what to change. If `ringleader send` exits nonzero, retry it once. If it still fails, record the design verdict and stop.

**If no design problem, follow-up suggestion or question stands, write no findings file and send no design problem message.**

## Design verdict

**Record the design verdict LAST.** `rmap pr review` ends the live review session. Run:

```sh
rmap pr review {{item}} --verdict <approve|changes> --kind design --head {{head}} --reviewer {{session}}
```

**Choose the verdict by the design.** If the design is sound, use `--verdict approve`. If a design problem stands, use `--verdict changes`.

**Record no criterion verdicts.** This review records only the design verdict.

## Limits

- Change no file except `{{findings-file}}`.
- Open no pull request.
- Post no GitHub review.
- NEVER merge a pull request.
- NEVER switch branches.
- NEVER decide an open question.
- NEVER ask the user a question.

**Contact the manager with one `ringleader send {{manager}}` for a question or a block that stops the review.** Send one message and stop. If `ringleader send` exits nonzero, retry it once. If it still fails, stop.

**When you finish, send no chat message.** The controller reads the design verdict from rmap and the design problems from `{{findings-file}}`. The manager reads your `ringleader send` message.
