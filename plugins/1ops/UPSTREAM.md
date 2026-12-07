# Origin of 1ops

| | |
|---|---|
| Copied from | `.` (library, copied unchanged into `library/`, `tools-for-devops-agent`) |
| Repository | https://github.com/aws/tools-for-devops-agent |
| Pinned commit | `03e7c244d683d8a0862a64dc8ba7a17cae218779` |
| Copied on | 2026-12-07 |
| Licence | Apache-2.0: the repository's one [LICENSE](../../LICENSE); AWS's notice is kept word for word in the repository's one [NOTICE](../../NOTICE) |
| Left out | `evals/functional` (22) · `LICENSE`, `NOTICE`, `CODE_OF_CONDUCT.md`, `CONTRIBUTING.md` (4, kept once at the repository root) |

Changes from the source are this team's own. To take an upstream update, compare the source at the commit above with
the new pin, and apply only what the team approves. This folder never changes by itself.

## What 1ops changed

Compared with the source at the pinned commit. Counts are in `SKILLS.md` and `CONNECTORS.md`, which the switch writes.

| | What | Check |
|---|---|---|
| Kept unchanged | Every file under `library/`: the skills, the helper instructions (`custom-agents/`), the connector definitions, the servers and the templates, in the source's own layout | `diff -r` of `library/` against the source shows only the paths under "Left out" |
| Kept once | The licence and the notice: the repository's `LICENSE` holds the same Apache-2.0 text, and its `NOTICE` holds AWS's notice in full. The source's contribution guide and code of conduct are about AWS's own repository, so they are not copied: the repository's `CONTRIBUTING.md` and `CODE_OF_CONDUCT.md` point to them | `ls ../../LICENSE ../../NOTICE ../../CONTRIBUTING.md ../../CODE_OF_CONDUCT.md` |
| Kept unchanged | The partners' terms (`library/connectors/TERMS.md`) | the file is there |
| Added | A plugin manifest: the library loads in a team's own workspace as one folder. In the source, each skill is added by hand and each helper is created in an eight-step form (`library/custom-agents/<name>/README.md`, "Creating the Agent") | strict plugin validation of `plugins/1ops` (the release check runs it) |
| Added | The switch (`switch.json`, `scripts/switch.sh`): every part on or off, by name or by group, with the approving role and the date. The source has no on/off control | `sh scripts/switch.sh status` |
| Added | `SKILLS.md` and `CONNECTORS.md`: what is on, what each part needs, what it can do, and the reason for every part that is off | written by the switch; `status` fails when one is edited by hand |
| Added | `agents/`: one file per helper, limited to reading tools, then the source's instructions word for word | each file's body equals `library/custom-agents/<name>/SYSTEM_PROMPT.md` |
| Added | `/1ops:setup`: shows what is on and changes it after a recorded yes | `skills/setup/SKILL.md` |
| Held back | Off until a named role turns it on: every partner skill, every skill that can act, every part that needs a deployed server or the source's hosted service, and every connector | the reason is in each row of `SKILLS.md` and `CONNECTORS.md` |
| Held back | The servers and templates are reference only: 1ops never deploys them | `CONNECTORS.md` |
| Held back | The recorded test outputs (`evals/functional`) are left out to keep the copy small. The test cases (`evals.json`) are kept; no score is claimed for them here | "Left out" above |
| Not provided | What only the source's hosted service has: schedules, memories, approval cards and the artifacts page. A step that needs one is skipped, and the helper says so | `README.md` |

## Review before it ships

Decide for each line: keep, remove, or keep but ask a person first. A "check by hand" line is a file the copy could
not read: open it and decide the same way. It ships only once it is listed in `marketplace.json`, and the release
check accepts only folders, never links. The list is plain text, so a name in it can never hide another line.

```text
- script: library/tests/test_validate_skill_evals.py
- script: library/tests/test_check_partner_skill_approval.py
- script: library/tests/test_docs_catalog.py
- script: library/tests/test_validate_skills.py
- script: library/tests/test_connectors_catalog.py
- script: library/tests/test_blogs_catalog.py
- script: library/tests/test_skill_checks.py
- script: library/tests/test_check_pr_checklist.py
- script: library/tests/test_connector_schema.py
- script: library/tests/test_check_partner_maintainers.py
- script: library/mcp/rds-aidba/tests/e2e_test.py
- script: library/mcp/rds-aidba/tests/test_allowlist.py
- script: library/mcp/rds-aidba/src/server.py
- script: library/mcp/rds-aidba/src/run.sh
- script: library/mcp/aws-eks-node-diagnostics-mcp/bin/app.ts
- script: library/mcp/aws-eks-node-diagnostics-mcp/tests/test_tcpdump_approval.py
- script: library/mcp/aws-eks-node-diagnostics-mcp/tests/construct-iam.property.test.ts
- script: library/mcp/aws-eks-node-diagnostics-mcp/tests/test_instance_validation.py
- script: library/mcp/aws-eks-node-diagnostics-mcp/tests/test_tool_validation_wiring.py
- script: library/mcp/aws-eks-node-diagnostics-mcp/tests/construct-kms-s3.property.test.ts
- script: library/mcp/aws-eks-node-diagnostics-mcp/tests/test_region_validation.py
- script: library/mcp/aws-eks-node-diagnostics-mcp/tests/test_collection_approval.py
- script: library/mcp/aws-eks-node-diagnostics-mcp/get-config.sh
- script: library/mcp/aws-eks-node-diagnostics-mcp/scripts/pre-commit-cfn-lint.sh
- script: library/mcp/aws-eks-node-diagnostics-mcp/deploy.sh
- script: library/mcp/aws-eks-node-diagnostics-mcp/src/lambda/ssm-automation-enhanced.py
- script: library/mcp/aws-eks-node-diagnostics-mcp/src/index.ts
- script: library/mcp/aws-eks-node-diagnostics-mcp/src/ssm-automation-gateway-stack-v2.ts
- script: library/mcp/aws-eks-node-diagnostics-mcp/src/ssm-automation-gateway-construct-v2.ts
- script: library/mcp/ecs-instance-log-mcp/bin/app.ts
- script: library/mcp/ecs-instance-log-mcp/tests/conftest.py
- script: library/mcp/ecs-instance-log-mcp/tests/test_tcpdump_approval.py
- script: library/mcp/ecs-instance-log-mcp/tests/test_instance_validation.py
- script: library/mcp/ecs-instance-log-mcp/tests/__init__.py
- script: library/mcp/ecs-instance-log-mcp/tests/test_security_parity.py
- script: library/mcp/ecs-instance-log-mcp/tests/test_tool_validation_wiring.py
- script: library/mcp/ecs-instance-log-mcp/tests/test_region_validation.py
- script: library/mcp/ecs-instance-log-mcp/tests/test_batch_approval.py
- script: library/mcp/ecs-instance-log-mcp/tests/test_tcpdump_security.py
- script: library/mcp/ecs-instance-log-mcp/tests/test_collection_approval.py
- script: library/mcp/ecs-instance-log-mcp/get-config.sh
- script: library/mcp/ecs-instance-log-mcp/deploy.sh
- script: library/mcp/ecs-instance-log-mcp/src/ecs-log-gateway-stack-v2.ts
- script: library/mcp/ecs-instance-log-mcp/src/lambda/ecs-log-automation.py
- script: library/mcp/ecs-instance-log-mcp/src/index.ts
- script: library/mcp/ecs-instance-log-mcp/src/ecs-log-gateway-construct-v2.ts
- script: library/mcp/dx-resilience-mcp/tests/test_coverage_engine.py
- script: library/mcp/dx-resilience-mcp/tests/test_topology.py
- script: library/mcp/dx-resilience-mcp/src/server.py
- script: library/mcp/dx-resilience-mcp/src/run.sh
- script: library/mcp/dx-resilience-mcp/src/coverage_engine.py
- script: library/mcp/postgresql-dba-mcp/layers/dependencies/verify_sha256.py
- script: library/mcp/postgresql-dba-mcp/tests/e2e_test.py
- script: library/mcp/postgresql-dba-mcp/tests/test_assessment_engine.py
- script: library/mcp/postgresql-dba-mcp/tests/test_allowlist.py
- script: library/mcp/postgresql-dba-mcp/tests/test_html_reports.py
- script: library/mcp/postgresql-dba-mcp/src/server.py
- script: library/mcp/postgresql-dba-mcp/src/artifact_service.py
- script: library/mcp/postgresql-dba-mcp/src/run.sh
- script: library/mcp/postgresql-dba-mcp/src/report_service.py
- script: library/mcp/postgresql-dba-mcp/src/assessment_engine.py
- script: library/mcp/postgresql-dba-mcp/src/report_renderer.py
- script: library/mcp/aws-vpc-dns-diagnostics-mcp/tests/test_simulate.py
- script: library/mcp/aws-vpc-dns-diagnostics-mcp/tests/test_security_review.py
- script: library/mcp/aws-vpc-dns-diagnostics-mcp/tests/test_allowlist.py
- script: library/mcp/aws-vpc-dns-diagnostics-mcp/tests/test_sops.py
- script: library/mcp/aws-vpc-dns-diagnostics-mcp/tests/test_live_regressions.py
- script: library/mcp/aws-vpc-dns-diagnostics-mcp/src/dns_model.py
- script: library/mcp/aws-vpc-dns-diagnostics-mcp/src/server.py
- script: library/mcp/aws-vpc-dns-diagnostics-mcp/src/run.sh
- script: library/mcp/aws-redshift-mcp-server/sam-app/src/run.sh
- script: library/mcp/aws-redshift-mcp-server/scripts/list_clusters.py
- script: library/mcp/aws-redshift-mcp-server/scripts/mcp_call.py
- script: library/mcp/aws-redshift-mcp-server/scripts/mcp_initialize_test.py
- script: library/mcp/aws-redshift-mcp-server/deploy.sh
- script: library/mcp/aws-redshift-mcp-server/build_zip.sh
- script: library/docs/hooks/mcp_catalog.py
- script: library/docs/hooks/connectors_catalog.py
- script: library/docs/hooks/skills_catalog.py
- script: library/docs/hooks/blogs_catalog.py
- script: library/docs/hooks/agents_catalog.py
- script: library/docs/javascripts/catalog.js
- script: library/docs/javascripts/blogs.js
- script: library/.github/scripts/check_pr_checklist.py
- script: library/.github/scripts/check_skill_staleness.py
- script: library/.github/scripts/skill_checks.py
- script: library/.github/scripts/check_partner_maintainers.py
- script: library/.github/scripts/scan_aws_identifiers.py
- script: library/.github/scripts/validate_skill_evals.py
- script: library/.github/scripts/validate_skills.py
- script: library/.github/scripts/check_partner_skill_approval.py
- runs a shell command when loaded: library/skills/coralogix-ai-center/SKILL.md
- runs a shell command when loaded: library/skills/network-log-analyzer/references/wireshark-analysis.md
```

## Reviewed so far

| Date | Lines | Result |
|---|---|---|
| 2026-12-07 | the three "runs a shell command when loaded" lines | Read each match. All three are an exclamation mark inside inline code in ordinary text (`CONTRIBUTING.md` lines 86 and 95, `coralogix-ai-center/SKILL.md` line 348, `wireshark-analysis.md` line 208). None runs a command. The check stays strict on purpose: it flags the two characters wherever they meet |
| 2026-12-08 | `library/CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `LICENSE`, `NOTICE` | No longer copied: kept once at the repository root (see "Left out"). The two matches of 2026-12-07 in `CONTRIBUTING.md` no longer apply |

Every other line above is still to review before 1ops is listed.
