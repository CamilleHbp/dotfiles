---
name: deploy
description: Commit changes with the create-conventional-commits skill, push to GitHub, and deploy the affected application to production using its existing release workflow. Use when the user asks to deploy or ship code to production.
---

# Deploy

Carry an authorized production deployment through focused commits, GitHub publication, release execution, and live verification. Reuse [create-conventional-commits](../create-conventional-commits/SKILL.md) for all staging, commit grouping, messages, and pushing; do not duplicate that workflow.

## Establish the release target

- Read the applicable `AGENTS.md`, project deployment documentation, release scripts, and CI/CD configuration. Identify the affected application, production environment, GitHub remote, deploy branch or tag, deployment command or workflow, and verification endpoint from that evidence.
- Use the existing production mechanism and credentials. Do not invent infrastructure, silently choose between ambiguous production targets, or expose secrets. Ask only for information or authority that is actually missing.
- An explicit request to deploy authorizes the necessary commits, GitHub push, and ordinary production deployment for that scope. Do not ask again for already-authorized actions. Merely reading or creating this skill does not authorize a live deployment. Honor narrower requests such as preparation-only or no-push.
- Identify whether pushing or merging automatically deploys production. Complete prerequisites before that triggering action and monitor the resulting deployment instead of starting a duplicate one. Follow required PR/review gates; do not bypass them.

## Prepare and publish the revision

1. Inspect the worktree and intended changes. Keep unrelated work outside the release. Record the current production revision or release and the project's recovery procedure when available.
2. Run checks and packaging required for the affected application. Follow repository release ordering, dependency gates, versioning, and migration procedures. Build only affected platforms; instruction-only or documentation-only changes do not independently require app builds. Apply any user-required Android build gate and distributable publication rules when relevant.
3. Read and apply `$create-conventional-commits`. Pass along the authorized deployment scope and required GitHub push. If the work is already committed, review and use that revision without creating an empty commit. Record the exact commit SHA to deploy.
4. Ensure required checks pass for the final revision before production promotion. If CI builds the release artifact, wait for it and use its successful artifact. If release preparation changes shipped inputs, repeat the affected validation/build steps and commit those changes before proceeding.

## Deploy and verify

- Execute the documented release workflow for the exact intended revision or its verified artifact. If branch-based deployment is used, confirm the deployed revision matches the intended SHA. Respect the project's order for migrations, rollout, and publication.
- Monitor the deployment until it completes or a concrete blocker occurs. A successful push, queued job, or accepted deploy command is not evidence that production is updated.
- Check the production URL or service health and a relevant smoke check. Confirm the running revision/version through deployment metadata or a version endpoint where available. Distinguish a healthy old version from the intended release; report when revision verification is unavailable.
- For qualifying personal-app releases, follow the user's shared download publication instructions as the final release step, including fresh artifact validation, hash comparison, and public URL/filename verification.
- On failure, inspect logs and fix problems within the authorized scope. Do not repeatedly retry the same failure or start a second deployment while the first is unresolved. Use the documented rollback only when authorized by the release procedure or user; otherwise preserve the release state and report the recovery action needed. Do not introduce destructive data changes or irreversible recovery steps without authorization covering them.

Report commit hashes, the pushed branch, deployment/release identifier, production URL, and verification result in chat. If blocked, state the exact blocker and whether production changed; never claim deployment success from preparation or publication alone.
