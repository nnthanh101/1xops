# Skills and helpers

What a new session lists when 1ops is loaded, and why. One row per skill and per helper, with what it needs,
what it can do, whether it is on, and who said so.

Built from AWS's open-source Tools for AWS Ops Agent (Apache-2.0). Not an AWS product; not affiliated with or endorsed by AWS.

> [!IMPORTANT]
> **One switch, two layers.**
> **What is on** is decided here: a part that is off is not loaded, and its files are left untouched in `library/`.
> **What a part can reach** is decided by the identity it uses: the tenant's read-only sign-ins, checked by
> `1xops doctor` before the first cloud call ([CONNECTORS.md](CONNECTORS.md)).
> The identity is the boundary. The switch only decides what is offered.

---

## Contents

1. [Summary](#summary)
2. [Change the switch](#change-the-switch)
3. [Helpers](#helpers)
4. [AWS skills](#aws-skills)
5. [Partner skills](#partner-skills)

---

## Summary

| Group | Skills on | Skills off | Of those off, can change things |
|---|--:|--:|--:|
| AWS | 35 | 10 | 3 |
| AWS Support | 2 | 0 | 0 |
| Arize AX | 0 | 1 | 0 |
| Atlassian | 0 | 7 | 4 |
| Bluebox | 0 | 1 | 0 |
| Bronto | 0 | 3 | 0 |
| ClickHouse Observability | 0 | 1 | 1 |
| Coralogix | 0 | 19 | 5 |
| Cribl | 0 | 1 | 0 |
| Elastic | 0 | 6 | 2 |
| Grafana Cloud | 0 | 1 | 1 |
| Honeycomb | 0 | 7 | 3 |
| LaunchDarkly | 0 | 19 | 15 |
| Neo4j | 0 | 1 | 0 |
| Sumo Logic | 0 | 1 | 1 |
| Wiz | 0 | 1 | 0 |
| **All partners (14)** | **0** | **69** | **32** |
| **All skills** | **37** | **79** | **35** |
| **Helpers** | **7** | **5** | **2** |

**Switch** says in words whether a part is **on**, or why it is off. The symbols on [the connectors page](CONNECTORS.md) keep the meanings the project gives them and are not reused here.

**Access:** *reads* only reads · *reads; a person runs any change* may write out a change for a person to run ·
*can change things after a yes* would make the change itself once someone agrees · *changes things* makes changes as its job.

**Default rule:** on when the part comes from AWS, only reads (or leaves any change to a person), and needs nothing
but the AWS read-only role. Everything else starts off and is turned on by name, with the role that approved it.

---

## Change the switch

```sh
sh plugins/1ops/scripts/switch.sh status                                  # what is on, and whether the tables are current
sh plugins/1ops/scripts/switch.sh off aws-routing --by "Head of Platform"   # one part
sh plugins/1ops/scripts/switch.sh on Honeycomb --by "Head of Platform"      # a group: its read-only skills and its connector
sh plugins/1ops/scripts/switch.sh on skill:service-quota-check --by "Head of Platform"   # a part that can change things, by name
```

In a session, `/1ops:setup` shows the same table and asks before it changes anything. A change takes effect in the
next session. The switch never deploys anything and never edits a file in `library/`.

---

## Helpers

A helper is one of AWS's ready reviews: it runs on its own instructions, reads with the skills named for it, and
returns a report. Each is limited to reading tools; AWS's instructions are unchanged.

| Part | What it is for (the vendor's words) | Reads with | Needs | Access | Switch | Approved by |
|---|---|---|---|---|---|---|
| `aws-eks-operations-review` | This custom agent is an orchestrator for the `aws-eks-operations-review` sk… | `aws-eks-operations-review` | AWS read-only role · kubectl, read verbs | reads; a person runs any change | **on** | default rule |
| `aws-health-report` | This custom agent generates a report of AWS Health events (service issues, scheduled changes, and account notifications) during a specified time period (last 30 days b… | `aws-health-events` | AWS read-only role | reads | **on** | default rule |
| `aws-operation-review` | This custom agent performs comprehensive operational reviews of AWS services (EKS clusters, RDS instances, Aurora clusters, Bedrock workloads, Bedrock AgentCore worklo… | `agentcore-ops-review` `aws-eks-operations-review` `bedrock-operation-review` `rds-operation-review` `sagemaker-ai-ops-review` | AWS read-only role · kubectl, read verbs | reads; a person runs any change | **on** | default rule |
| `aws-systems-manager` | This custom agent reviews how an account uses AWS Systems Manager. | `aws-systems-manager` | AWS read-only role | reads; a person runs any change | **on** | default rule |
| `confluence-memory-sync` | This custom agent turns a Confluence Cloud page tree or space into memories that AWS Ops Agent (formerly AWS DevOps Agent) can recall during investigations. | — | AWS's own service | changes things | off: works only inside AWS's own service | — |
| `devops-agent-cost-dashboard` | This custom agent runs the `devops-agent-cost-insights` skill on a schedule, scoped to one IAM role, and emits a fixed dash… | `devops-agent-cost-insights` | AWS read-only role · AWS's own service | reads | off: works only inside AWS's own service | — |
| `dx-resilience-auditor` | Custom agent that audits Layer-3 failover resilience across redundant Direct Connect VIFs — on demand via chat, or on a schedule (e.g. weekly). It verifies that th… | `dx-vif-resilience` | AWS read-only role · server `dx-resilience-mcp` | reads | off: needs a server the owner deploys first | — |
| `eos-cost-analysis` | A dedicated custom agent that discovers AWS resources approaching or past End of Standard Support and calculates the Extended Support cost impact. | `eos-cost-analysis` | AWS read-only role | reads | **on** | default rule |
| `redshift-support-specialist` | This custom agent is a lean orchestrator for the `redshift-support-specialist` | `redshift-support-specialist` | AWS read-only role · server `aws-redshift-mcp-server` | reads | off: needs a server the owner deploys first | — |
| `service-quotas-monitor` | This custom agent proactively monitors AWS service quotas across all active regions, identifies quotas approaching their limits (85%+ utilization), and takes automated… | `service-quota-check` | AWS read-only role | changes things | off: changes things without asking: needs a recorded yes | — |
| `support-cases-report` | This custom agent generates a report of all AWS Support cases during a specified time period (last 60 days by default, unless otherwise requested by a user prompt). | `support-cases` | AWS read-only role | reads | **on** | default rule |
| `unified-security-cost-optimizer` | This custom agent helps customers reduce spend on AWS security and governance services — Amazon CloudTrail, AWS Config, and Amazon GuardDuty — without weakening their … | `cloudtrail-cost-optimization` `config-cost-optimization` `guardduty-cost-optimization` | AWS read-only role | reads | **on** | default rule |

---

## AWS skills

| Part | What it is for (the vendor's words) | Needs | Access | Switch | Approved by |
|---|---|---|---|---|---|
| `agentcore-observability-setup` | Validates and bootstraps Amazon Bedrock AgentCore observability so customers can trace agent reasoning, detect silent failures, and measure performance before an outage. | AWS read-only role | reads; a person runs any change | **on** | default rule |
| `agentcore-ops-review` | Comprehensive operational review procedures for Amazon Bedrock AgentCore resources aligned with the AWS Well-Architected Framework. | AWS read-only role | reads | **on** | default rule |
| `aiml-access-diagnostics` | Use this skill when diagnosing IAM and access failures for Bedrock and SageMaker. | AWS read-only role | reads | **on** | default rule |
| `aiml-gpu-training-cluster-investigation` | Use this skill for GPU training or inference clusters on SageMaker HyperPod (Slurm or EKS), ParallelCluster, or self-managed EC2/EKS GPU instances. | AWS read-only role | reads | **on** | default rule |
| `analytics-opensearch-expertise` | Amazon OpenSearch Service domain health assessment. | AWS read-only role | reads | **on** | default rule |
| `aurora-incident-business-context` | Adds business impact (dependent services, downtime cost, compliance exposure, recent changes) to Aurora/RDS incident investigations. | AWS read-only role | reads | **on** | default rule |
| `aws-backup-coverage-review` | AWS Backup coverage and data protection posture review. | AWS read-only role | reads | **on** | default rule |
| `aws-eks-healthdashboard` | Use this skill when the user wants to know whether an Amazon EKS cluster is healthy right now, or asks you to assess, triage, or report on the state of an EKS cluster,… | AWS read-only role · kubectl, read verbs | reads; a person runs any change | **on** | default rule |
| `aws-eks-operations-review` | Use this skill when someone wants an Amazon EKS cluster graded against best practices. | AWS read-only role · kubectl, read verbs | reads; a person runs any change | **on** | default rule |
| `aws-elasticache-devops` | Root-cause analysis for ElastiCache incidents from OpenTelemetry and CloudWatch metrics, events and logs, with approval-gated mitigation. | AWS read-only role | can change things after a yes | off: can change things after a yes: needs a recorded yes | — |
| `aws-fsxn-operations-review` | Read-only, automated FSx for NetApp ONTAP operational review — 46 checks across Backup, Observability, Operations, Performance, and Security via public AWS APIs. | AWS read-only role | reads | **on** | default rule |
| `aws-health-events` | ALWAYS use this skill in the beginning of any incident investigation, root cause analysis, or operational troubleshooting. | AWS read-only role | reads | **on** | default rule |
| `aws-natgw-traffic-analysis` | Traces AWS NAT Gateway traffic from flow logs to find endpoint, peering, and cross-region paths that bypass NAT. | AWS read-only role | reads; a person runs any change | **on** | default rule |
| `aws-performance-efficiency-review` | Finds where an AWS application spends its time and which resource limits it, then ranks fixes against the Well-Architected Performance Efficiency pillar. | AWS read-only role | reads | **on** | default rule |
| `aws-routing` | Explains which path AWS picks across Cloud WAN, Transit Gateway, Direct Connect and VPN, why traffic took an unexpected route, and how to steer it. | AWS read-only role | reads | **on** | default rule |
| `aws-systems-manager` | Systems Manager guidance for DevOps Agent: find, run safely, diagnose and harden Automation runbooks. | AWS read-only role | reads; a person runs any change | **on** | default rule |
| `aws-vpc-dns-investigation` | Use this skill when a name is not resolving as expected inside a VPC, or before applying a DNS control-plane change. | AWS read-only role · server `aws-vpc-dns-diagnostics-mcp` | reads | off: needs a server the owner deploys first | — |
| `bedrock-adoption-readiness` | Amazon Bedrock production readiness assessment covering IAM governance, data retention (ZDR), quota and capacity headroom, and operational observability across Standar… | AWS read-only role | reads | **on** | default rule |
| `bedrock-operation-review` | Comprehensive Amazon Bedrock review aligned with the AWS Well-Architected Framework and Bedrock best practices. | AWS read-only role | reads | **on** | default rule |
| `cloudtrail-cost-optimization` | Identify and quantify AWS CloudTrail cost optimization opportunities. | AWS read-only role | reads | **on** | default rule |
| `config-cost-optimization` | Identify and quantify AWS Config cost optimization opportunities. | AWS read-only role | reads | **on** | default rule |
| `crm-production-investigation-guidelines` | Guidelines for investigating production incidents in the CRM application. | AWS read-only role | reads | off: a sample written for AWS's demo application: adapt it before use | — |
| `database-migration-service-expertise` | AWS Database Migration Service (DMS) operational review and troubleshooting skill. | AWS read-only role | reads; a person runs any change | **on** | default rule |
| `database-rds-devops` | Database-level data-plane diagnostics for Aurora MySQL and Aurora PostgreSQL. | AWS read-only role | reads | **on** | default rule |
| `devops-agent-cost-insights` | Report what the AWS DevOps Agent itself costs to run, and where that cost comes from, per Agent Space and per role on demand in chat or on a schedule through a custom … | AWS read-only role · AWS's own service | reads | off: works only inside AWS's own service | — |
| `dx-vif-resilience` | Audit Layer-3 failover coverage across redundant Direct Connect VIFs — deterministic BGP prefix-symmetry analysis in both directions. | AWS read-only role · server `dx-resilience-mcp` | reads | off: needs a server the owner deploys first | — |
| `ecs-operation-review` | Performs a comprehensive Amazon ECS operations review across the 6 review pillars (Resiliency & HA, Observability, Security, Operations, Performance, Additional Analys… | AWS read-only role | reads | **on** | default rule |
| `eks-upgrade-readiness` | Use this skill when a user asks to assess, plan, or validate an Amazon EKS cluster upgrade. | AWS read-only role · kubectl, read verbs | reads; a person runs any change | **on** | default rule |
| `enrich-with-aws-security-agent` | Automatically load this skill when investigating application outages, service degradation, or errors that could have security-related root causes — including unexplain… | AWS read-only role | reads | **on** | default rule |
| `eos-cost-analysis` | Finds EKS, RDS/Aurora, Lambda, ElastiCache, and OpenSearch resources near or past End of Standard Support and estimates their Extended Support cost from live AWS pricing. | AWS read-only role | reads | **on** | default rule |
| `firehose-operation-review` | Comprehensive Amazon Data Firehose (formerly Kinesis Data Firehose) review aligned with the AWS Well-Architected Framework and Firehose best practices. | AWS read-only role | reads | **on** | default rule |
| `guardduty-cost-optimization` | Identify and quantify Amazon GuardDuty cost optimization opportunities. | AWS read-only role | reads | **on** | default rule |
| `investigation-cost-guardrail` | Cost guardrail for AWS DevOps Agent that covers ALL AWS services and native agent tools. | AWS read-only role · AWS's own service | reads | off: works only inside AWS's own service | — |
| `live-streaming-event-readiness-review` | Read-only readiness review that grades a streaming/OTT platform for a large-scale live event across 9 pillars and returns PASS/FAIL/N/A scorecards with prioritized rem… | AWS read-only role | reads | **on** | default rule |
| `msk-operations` | Amazon MSK Provisioned operations, troubleshooting, and health assessment for Standard and Express brokers. | AWS read-only role | reads; a person runs any change | **on** | default rule |
| `network-log-analyzer` | Troubleshoots connectivity from VPC Flow Logs and packet captures: SG vs NACL rejects, TCP handshake and retransmission analysis, MTU, idle resets. | AWS read-only role | reads | **on** | default rule |
| `rds-operation-review` | Comprehensive Amazon RDS and Aurora operational review aligned with the AWS Well-Architected Framework and RDS/Aurora best practices. | AWS read-only role | reads; a person runs any change | **on** | default rule |
| `redshift-support-specialist` | Amazon Redshift domain expertise for query optimization, operational reviews, and cost optimization on provisioned clusters and Serverless workgroups. | AWS read-only role · server `aws-redshift-mcp-server` | reads | off: needs a server the owner deploys first | — |
| `sagemaker-ai-ops-review` | Amazon SageMaker AI Operational Review. | AWS read-only role | reads | **on** | default rule |
| `service-quota-check` | Use this skill during any incident investigation, capacity planning, or operational troubleshooting when the issue may be caused by hitting AWS service limits. | AWS read-only role | can change things after a yes | off: can change things after a yes: needs a recorded yes | — |
| `skip-scheduled-maintenance` | Skip low-priority incidents during a scheduled maintenance window. | AWS read-only role · AWS's own service | reads | off: works only inside AWS's own service | — |
| `storage-ebs-operations` | Troubleshoot Amazon EBS performance, volume modifications, snapshots, encryption, quotas and cost, and review an account's EBS setup with read-only checks. | AWS read-only role | can change things after a yes | off: can change things after a yes: needs a recorded yes | — |
| `storage-fsx-windows-sla-optimizer` | Read-only SLA-readiness, availability, and cost review of Amazon FSx for Windows File Server. | AWS read-only role | reads | **on** | default rule |
| `storage-s3-resiliency-expertise` | S3 resiliency, security, and data protection review. | AWS read-only role | reads | **on** | default rule |
| `support-cases` | ALWAYS use this skill in the beginning of any incident investigation, root cause analysis, or operational troubleshooting. | AWS read-only role | reads | **on** | default rule |

### AWS Support

| Part | What it is for (the vendor's words) | Needs | Access | Switch | Approved by |
|---|---|---|---|---|---|
| `opsai-capacity-cost` | A cost and capacity review skill for Amazon Bedrock: what drives spend by model, team or IAM caller, billing that doesn't add up, quota headroom, and cheaper models an… | AWS read-only role | reads; a person runs any change | **on** | default rule |
| `opsai-incident-triage` | An incident triage skill for Bedrock, SageMaker, AgentCore and self-hosted model calls. | AWS read-only role | reads | **on** | default rule |

---

## Partner skills

Written and maintained by each partner, published in AWS's library. Each needs that partner's connector and the
partner's own terms ([CONNECTORS.md](CONNECTORS.md)). All start off.

<details>
<summary><b>Arize AX</b> (1 skills, 0 on)</summary>

| Part | What it is for (the vendor's words) | Needs | Access | Switch | Approved by |
|---|---|---|---|---|---|
| `arize-incident-investigation` | Investigate LLM and agent incidents with Arize AX traces, monitors, evals and prompt versions over MCP. | connector `arize-ax` | reads | off: partner skill: turn on with its connector | — |

</details>

<details>
<summary><b>Atlassian</b> (7 skills, 0 on)</summary>

| Part | What it is for (the vendor's words) | Needs | Access | Switch | Approved by |
|---|---|---|---|---|---|
| `atlassian-capture-tasks-from-meeting-notes` | Turn meeting action items into Jira tasks with resolved assignees. | connector `atlassian` | changes things | off: changes things without asking: needs a recorded yes | — |
| `atlassian-generate-status-report` | Summarize Jira delivery progress and publish approved Confluence reports. | connector `atlassian` | changes things | off: changes things without asking: needs a recorded yes | — |
| `atlassian-jira-sprint-dashboard` | Show sprint progress, work in progress, ownership and delivery risks. | connector `atlassian` | reads | off: partner skill: turn on with its connector | — |
| `atlassian-mcp-code-search` | Find source code, callers and API consumers through Atlassian MCP. | connector `atlassian` | reads | off: partner skill: turn on with its connector | — |
| `atlassian-search-company-knowledge` | Find runbooks, prior incidents and technical context across Jira and Confluence. | connector `atlassian` | reads | off: partner skill: turn on with its connector | — |
| `atlassian-spec-to-backlog` | Convert an approved Confluence specification into a Jira epic and child work. | connector `atlassian` | changes things | off: changes things without asking: needs a recorded yes | — |
| `atlassian-triage-issue` | Find duplicate bugs, previous fixes and regressions before creating Jira work. | connector `atlassian` | can change things after a yes | off: can change things after a yes: needs a recorded yes | — |

</details>

<details>
<summary><b>Bluebox</b> (1 skills, 0 on)</summary>

| Part | What it is for (the vendor's words) | Needs | Access | Switch | Approved by |
|---|---|---|---|---|---|
| `bluebox-observability` | Ask Bluebox, the Dynatrace observability agent, about live service health, errors, latency and dependencies during investigations, changes and releases. | connector `bluebox` | reads | off: partner skill: turn on with its connector | — |

</details>

<details>
<summary><b>Bronto</b> (3 skills, 0 on)</summary>

| Part | What it is for (the vendor's words) | Needs | Access | Switch | Approved by |
|---|---|---|---|---|---|
| `bronto-dataset-discovery` | Find the Bronto datasets, filter keys and data coverage for an affected service before searching its logs. | connector `bronto` | reads | off: partner skill: turn on with its connector | — |
| `bronto-error-investigation` | Find when an error started and what it is concentrated on - version, host, customer, endpoint or region - from Bronto logs. | connector `bronto` | reads | off: partner skill: turn on with its connector | — |
| `bronto-log-search` | Write Bronto search filters and choose between error summaries, aggregates and raw events when searching logs. | connector `bronto` | reads | off: partner skill: turn on with its connector | — |

</details>

<details>
<summary><b>ClickHouse Observability</b> (1 skills, 0 on)</summary>

| Part | What it is for (the vendor's words) | Needs | Access | Switch | Approved by |
|---|---|---|---|---|---|
| `clickstack-investigation` | Investigate incidents with ClickHouse Observability logs, traces and metrics through the ClickStack MCP server. | connector `clickhouse-observability` | can change things after a yes | off: can change things after a yes: needs a recorded yes | — |

</details>

<details>
<summary><b>Coralogix</b> (19 skills, 0 on)</summary>

| Part | What it is for (the vendor's words) | Needs | Access | Switch | Approved by |
|---|---|---|---|---|---|
| `coralogix-ai-center` | Investigate, evaluate, and manage Coralogix AI Center applications, models, and GenAI telemetry. | connector `coralogix` | can change things after a yes | off: can change things after a yes: needs a recorded yes | — |
| `coralogix-alerts` | Shared Coralogix alert and case terminology, IDs, alert types, and routing guidance. | connector `coralogix` | reads | off: partner skill: turn on with its connector | — |
| `coralogix-case-analytics` | Analyze case counts, trends, distributions, and lifecycle metrics across a Coralogix case fleet. | connector `coralogix` | reads | off: partner skill: turn on with its connector | — |
| `coralogix-case-management` | Create and manage Coralogix Cases, including assignment, acknowledgement, resolution, muting, and links. | connector `coralogix` | changes things | off: changes things without asking: needs a recorded yes | — |
| `coralogix-cases` | Inspect and manage Coralogix Cases, including events, notifications, comments, assignments, and status. | connector `coralogix` | can change things after a yes | off: can change things after a yes: needs a recorded yes | — |
| `coralogix-dashboards` | Analyze, create, and edit Coralogix dashboards, including dashboard JSON, filters, variables, and time ranges. | connector `coralogix` | changes things | off: changes things without asking: needs a recorded yes | — |
| `coralogix-data-usage` | Analyze Coralogix data usage, billing units, quotas, anomalies, and consumption trends. | connector `coralogix` | reads | off: partner skill: turn on with its connector | — |
| `coralogix-dataprime` | Write and troubleshoot DataPrime queries for Coralogix logs, spans, and custom datasets. | connector `coralogix` | reads | off: partner skill: turn on with its connector | — |
| `coralogix-datasets` | Discover Coralogix system and user-defined datasets and select sources for DataPrime queries. | connector `coralogix` | reads | off: partner skill: turn on with its connector | — |
| `coralogix-docs` | Find and read official Coralogix documentation for platform features, setup, and integrations. | connector `coralogix` | reads | off: partner skill: turn on with its connector | — |
| `coralogix-infrastructure` | Find and inspect Coralogix infrastructure resources, health history, source data, and configuration changes. | connector `coralogix` | reads | off: partner skill: turn on with its connector | — |
| `coralogix-logs` | Investigate Coralogix logs with log-specific fields, discovery guidance, and troubleshooting patterns. | connector `coralogix` | reads | off: partner skill: turn on with its connector | — |
| `coralogix-metrics-query` | Discover Coralogix metrics and write PromQL queries for custom and infrastructure investigations. | connector `coralogix` | reads | off: partner skill: turn on with its connector | — |
| `coralogix-olly` | Use Olly to investigate Coralogix observability data, incidents, alerts, errors, and performance issues. | connector `coralogix` | reads | off: partner skill: turn on with its connector | — |
| `coralogix-rum` | Query and troubleshoot Coralogix RUM telemetry, frontend performance, errors, sessions, and SDK setup. | connector `coralogix` | reads | off: partner skill: turn on with its connector | — |
| `coralogix-service-catalog` | Analyze service health, RED metrics, saturation, dependencies, and inventory through Coralogix Service Catalog. | connector `coralogix` | reads | off: partner skill: turn on with its connector | — |
| `coralogix-single-case` | Investigate one Coralogix Case in depth, including its lifecycle, comments, events, and notification deliveries. | connector `coralogix` | reads | off: partner skill: turn on with its connector | — |
| `coralogix-spans` | Investigate individual Coralogix spans and traces using span attributes, timing, and DataPrime queries. | connector `coralogix` | reads | off: partner skill: turn on with its connector | — |
| `coralogix-views` | Create, inspect, update, organize, and delete Coralogix saved log views and folders. | connector `coralogix` | changes things | off: changes things without asking: needs a recorded yes | — |

</details>

<details>
<summary><b>Cribl</b> (1 skills, 0 on)</summary>

| Part | What it is for (the vendor's words) | Needs | Access | Switch | Approved by |
|---|---|---|---|---|---|
| `cribl-investigation` | Investigate whether Cribl caused, witnessed, or is unrelated to an incident, and gather evidence from pipeline health, config, and Cribl Search data. | connector `cribl` | reads; a person runs any change | off: partner skill: turn on with its connector | — |

</details>

<details>
<summary><b>Elastic</b> (6 skills, 0 on)</summary>

| Part | What it is for (the vendor's words) | Needs | Access | Switch | Approved by |
|---|---|---|---|---|---|
| `elastic-csp-investigation` | Investigate AWS service issues (RDS, Lambda, SQS, ALB, EC2) from OpenTelemetry cloud metrics in Elastic. | connector `elastic` | reads | off: partner skill: turn on with its connector | — |
| `elastic-k8s-investigation` | Diagnose Kubernetes workload, node, and cluster issues. | connector `elastic` | reads | off: partner skill: turn on with its connector | — |
| `elastic-llm-obs` | Monitor and debug LLM applications and inference performance. | connector `elastic` | reads | off: partner skill: turn on with its connector | — |
| `elastic-onboarding` | Guide onboarding for new applications and services. | connector `elastic` | changes things | off: changes things without asking: needs a recorded yes | — |
| `elastic-service-reliability` | Define and tune SLOs, burn-rate rules, and alert thresholds. | connector `elastic` | changes things | off: changes things without asking: needs a recorded yes | — |
| `elastic-sre-triage` | Triage a degraded service in Elastic from SLOs, alerts, golden signals, dependencies and logs. | connector `elastic` | reads | off: partner skill: turn on with its connector | — |

</details>

<details>
<summary><b>Grafana Cloud</b> (1 skills, 0 on)</summary>

| Part | What it is for (the vendor's words) | Needs | Access | Switch | Approved by |
|---|---|---|---|---|---|
| `grafana-cloud-investigation` | Investigate incidents with Grafana Cloud metrics, logs, traces, dashboards, alerts and Grafana Assistant. | connector `grafana-cloud` | can change things after a yes | off: can change things after a yes: needs a recorded yes | — |

</details>

<details>
<summary><b>Honeycomb</b> (7 skills, 0 on)</summary>

| Part | What it is for (the vendor's words) | Needs | Access | Switch | Approved by |
|---|---|---|---|---|---|
| `honeycomb-create-board` | Design a Honeycomb board from SLOs and queries, and create it after the operator approves the plan. | connector `honeycomb` | changes things | off: changes things without asking: needs a recorded yes | — |
| `honeycomb-metrics-queries` | Query Honeycomb OpenTelemetry metrics datasets with the right temporal and spatial aggregation. | connector `honeycomb` | reads | off: partner skill: turn on with its connector | — |
| `honeycomb-observability-fundamentals` | Explain the first principles behind Honeycomb: wide events, high cardinality and the core analysis loop. | connector `honeycomb` | reads | off: partner skill: turn on with its connector | — |
| `honeycomb-production-investigation` | Investigate latency, errors, regressions and dependency failures with Honeycomb queries, BubbleUp and traces. | connector `honeycomb` | can change things after a yes | off: can change things after a yes: needs a recorded yes | — |
| `honeycomb-query-patterns` | Build and interpret Honeycomb queries on trace, log and event datasets. | connector `honeycomb` | reads | off: partner skill: turn on with its connector | — |
| `honeycomb-slos-and-triggers` | Interpret Honeycomb SLO compliance, budget burn and trigger status, and decide what to do. | connector `honeycomb` | can change things after a yes | off: can change things after a yes: needs a recorded yes | — |
| `honeycomb-verify-recent-trace` | Find and summarize the Honeycomb traces a recent test or deployment produced. | connector `honeycomb` | reads | off: partner skill: turn on with its connector | — |

</details>

<details>
<summary><b>LaunchDarkly</b> (19 skills, 0 on)</summary>

| Part | What it is for (the vendor's words) | Needs | Access | Switch | Approved by |
|---|---|---|---|---|---|
| `launchdarkly-agent-graphs` | Build and manage LaunchDarkly agent graphs: AgentControl configs connected by edges that hand off between agents. | connector `launchdarkly` | changes things | off: changes things without asking: needs a recorded yes | — |
| `launchdarkly-alert-investigation` | Diagnose a triggered LaunchDarkly observability alert: likely cause, scope and next steps. | connector `launchdarkly` | reads | off: partner skill: turn on with its connector | — |
| `launchdarkly-configs-create` | Create a LaunchDarkly AgentControl config in agent or completion mode, add its first variation and verify it. | connector `launchdarkly` | changes things | off: changes things without asking: needs a recorded yes | — |
| `launchdarkly-configs-targeting` | Choose which AgentControl config variation each context gets: default rule, percentage split, rules and individual targets. | connector `launchdarkly` | changes things | off: changes things without asking: needs a recorded yes | — |
| `launchdarkly-configs-update` | Change, retire or delete a LaunchDarkly AgentControl config or variation, such as its model, parameters or prompts. | connector `launchdarkly` | changes things | off: changes things without asking: needs a recorded yes | — |
| `launchdarkly-configs-variations` | Add and compare AgentControl config variations to test models, prompts and parameters side by side. | connector `launchdarkly` | changes things | off: changes things without asking: needs a recorded yes | — |
| `launchdarkly-create-graph` | Chart LaunchDarkly logs, traces, errors, sessions and metrics, preview the graphs and save them to a dashboard. | connector `launchdarkly` | changes things | off: changes things without asking: needs a recorded yes | — |
| `launchdarkly-custom-metrics` | Define custom business metrics for AgentControl configs, check that their events arrive and read the results. | connector `launchdarkly` | changes things | off: changes things without asking: needs a recorded yes | — |
| `launchdarkly-experiment-setup` | Create, start and stop LaunchDarkly experiments with metrics, treatments and flag configuration, then pick a winner. | connector `launchdarkly` | changes things | off: changes things without asking: needs a recorded yes | — |
| `launchdarkly-flag-command` | Find a LaunchDarkly flag by name or key, tell similar flags apart and summarize its state. | connector `launchdarkly` | reads | off: partner skill: turn on with its connector | — |
| `launchdarkly-flag-discovery` | Audit LaunchDarkly flags for stale, launched or unused ones and check whether each is ready to remove. | connector `launchdarkly` | reads; a person runs any change | off: partner skill: turn on with its connector | — |
| `launchdarkly-flag-release` | Record an automated, policy-aware rollout for the LaunchDarkly flag that guards a pull request's change. | connector `launchdarkly` | changes things | off: changes things without asking: needs a recorded yes | — |
| `launchdarkly-flag-targeting` | Turn LaunchDarkly flags on or off, change rollouts, rules and individual targets, or copy targeting between environments. | connector `launchdarkly` | changes things | off: changes things without asking: needs a recorded yes | — |
| `launchdarkly-guarded-rollout` | Roll out a LaunchDarkly flag in guarded stages that watch metrics and roll back automatically on a regression. | connector `launchdarkly` | changes things | off: changes things without asking: needs a recorded yes | — |
| `launchdarkly-investigate` | Find the root cause of a bug or anomaly in LaunchDarkly logs, traces, errors, sessions and metrics. | connector `launchdarkly` | reads | off: partner skill: turn on with its connector | — |
| `launchdarkly-metric-choose` | Pick the primary and guardrail metrics for a LaunchDarkly experiment, guarded rollout or release policy. | connector `launchdarkly` | can change things after a yes | off: can change things after a yes: needs a recorded yes | — |
| `launchdarkly-online-evals` | Attach LLM-as-a-judge evaluators to AgentControl config variations, set sampling rates and track quality scores. | connector `launchdarkly` | changes things | off: changes things without asking: needs a recorded yes | — |
| `launchdarkly-snippets` | Create and manage reusable prompt snippets that keep instructions and guardrails consistent across AgentControl configs. | connector `launchdarkly` | changes things | off: changes things without asking: needs a recorded yes | — |
| `launchdarkly-tools` | Define tools (function calling) for AgentControl configs and attach them to config variations. | connector `launchdarkly` | changes things | off: changes things without asking: needs a recorded yes | — |

</details>

<details>
<summary><b>Neo4j</b> (1 skills, 0 on)</summary>

| Part | What it is for (the vendor's words) | Needs | Access | Switch | Approved by |
|---|---|---|---|---|---|
| `neo4j-support-specialist` | Diagnoses self-managed Neo4j 2026.x on EKS, ECS or EC2 from container output, orchestrator state, configuration and CloudWatch, using runbooks built from common Neo4j … | connector `neo4j` | reads; a person runs any change | off: partner skill: turn on with its connector | — |

</details>

<details>
<summary><b>Sumo Logic</b> (1 skills, 0 on)</summary>

| Part | What it is for (the vendor's words) | Needs | Access | Switch | Approved by |
|---|---|---|---|---|---|
| `sumo-logic-investigator` | Query Sumo Logic logs, alerts, dashboards and SIEM insights to investigate incidents. | connector `sumo-logic` | can change things after a yes | off: can change things after a yes: needs a recorded yes | — |

</details>

<details>
<summary><b>Wiz</b> (1 skills, 0 on)</summary>

| Part | What it is for (the vendor's words) | Needs | Access | Switch | Approved by |
|---|---|---|---|---|---|
| `wiz-security-context` | Tell operational issues from security incidents with the affected resource's Wiz security context. | connector `wiz` | reads | off: partner skill: turn on with its connector | — |

</details>

