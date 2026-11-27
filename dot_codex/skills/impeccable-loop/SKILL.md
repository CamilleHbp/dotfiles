---
name: impeccable-loop
description: Use when the user wants an uninterrupted cycle of Impeccable UI critique, implementation, and re-scoring until a screen or flow scores at least 38/40 or meets an explicitly requested threshold.
---

# Impeccable loop

Treat invocation as a request to choose and implement in-scope fixes and verify their effect. Replace the standalone critique's question, action-menu, and wait steps with the decisions below. Continue in the same task between rounds.

1. **Establish the baseline.** Resolve the requested screen or flow from the conversation and project. Read the installed Impeccable skill, follow its once-per-session context setup and fallback, and load its critique playbook. Keep the route, primary task, surface mode, representative states, and shipping viewport sizes consistent across rounds.
2. **Critique the current implementation.** Follow the playbook's platform-specific assessment orchestration, rubric, detector, and evidence requirements. Give each fresh design assessment the brief and current implementation without prior scores or predicted improvements. Record the earned points, applicable maximum, justified exclusions, and prioritized findings. Honor project critique-history settings.
3. **Decide from the evidence.** Require at least 38/40 by default. When heuristics genuinely do not apply, require at least 95% of the applicable maximum, rounding the required points up to a whole number (e.g. 31/32). Honor an explicitly requested threshold. Keep heuristic applicability stable unless the task genuinely changes. Finish as soon as the current assessment meets the target and the primary task has no verified in-scope P0 blocker. An already-passing baseline can finish with zero edits.
4. **Implement the next batch.** Prioritize blockers, then the findings with the greatest impact on the primary task. Choose the appropriate Impeccable refinement playbook and read its craft floor immediately before UI edits. Make the changes, preserving the user's brief, product facts, and existing behavior outside the findings. Resolve routine design choices from project evidence.
5. **Verify and repeat.** Exercise the changed interaction and inspect the updated render at the same sizes and states. Run relevant project checks. Correct regressions and return to step 2 with fresh evidence after every batch. If scores stall, inspect the remaining low-scoring interactions and try a materially different fix. Continue while an authorized change can advance the task. If progress or verification genuinely requires unavailable access, evidence, or a user decision, finish independent work and report the specific blocker and last substantiated score.

Report the baseline and final scores with denominators, the changes that mattered, how the primary task was verified, and any remaining significant findings or evidence limitations. Follow applicable project completion requirements after the final edits.
