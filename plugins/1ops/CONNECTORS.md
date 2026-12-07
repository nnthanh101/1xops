# Connectors

How 1ops reaches the tools its skills read. It follows the project's [CONNECTORS.md](../../CONNECTORS.md): every value
is a variable, and no account ID, address of a tenant or key is written here.

Built from AWS's open-source Tools for AWS Ops Agent (Apache-2.0). Not an AWS product; not affiliated with or endorsed by AWS.

> [!IMPORTANT]
> **Two layers, as everywhere in this project.**
> **People** sign in through the tenant's identity provider.
> **The assistant** uses only the **read-only identities** the tenant created for it, and `1xops doctor` checks each
> one before the first cloud call. A row that says `can change things` means stop.
> A connector below is **off** until someone turns it on by name and the role that approved it is recorded.

**Legend**, with the meanings the project's page gives each symbol:
- ✅ checked by `1xops doctor`
- 🔑 the partner's own sign-in and terms; `1xops doctor` does not check it
- 🛠️ the owner deploys it first
- ➖ no supported server: reference only

Every category and `~~placeholder` below is a row of the project's catalogue. The **Switch** column says in words
whether the part is on, or why it is off.

---

## The cloud identity

| Category | Placeholder | Tool | People sign-in | Assistant identity | 1ops |
|---|---|---|---|---|:-:|
| Cloud: AWS | — | AWS | as the tenant's status page says | ReadOnlyAccess role per account, named by `AWS_OPERATIONS_PROFILE` and `AWS_BILLING_PROFILE` | ✅ · 37 skills on |

---

## Partner connectors (19)

Each is the partner's own hosted service, described by the partner in `library/connectors/<name>/`. The partner's
terms apply to each customer ([library/connectors/TERMS.md](library/connectors/TERMS.md)). Turning one on writes only its
address into `.mcp.json`; a key is always a `${ONEOPS_…}` variable, never a value.

| Category | Placeholder | Connector | Vendor | Skills (on / all) | Sign-in | Addresses offered | Switch | Approved by |
|---|---|---|---|:-:|---|:-:|---|---|
| Monitoring | `~~monitoring` | 🔑 `arize-ax` | Arize AI, Inc. | 0 / 1 | a key held in a variable | 3 | off: turn on after the vendor's terms are accepted | — |
| Project tracker · knowledge base | `~~project tracker` `~~knowledge base` | 🔑 `atlassian` | Atlassian | 0 / 7 | a key held in a variable or the person signs in inside the host | 1 | off: turn on after the vendor's terms are accepted | — |
| Monitoring | `~~monitoring` | 🔑 `bluebox` | Dynatrace | 0 / 1 | a key held in a variable or the person signs in inside the host | 1 | off: turn on after the vendor's terms are accepted | — |
| Monitoring | `~~monitoring` | 🔑 `bronto` | Bronto | 0 / 3 | a key held in a variable or the person signs in inside the host | 2 | off: turn on after the vendor's terms are accepted | — |
| Operations tooling | — | 🔑 `celonis` | Celonis SE | 0 / 0 | the person signs in inside the host | 18 | off: turn on after the vendor's terms are accepted | — |
| Monitoring | `~~monitoring` | 🔑 `checkly` | Checkly | 0 / 0 | a key held in a variable | 1 | off: turn on after the vendor's terms are accepted | — |
| Monitoring | `~~monitoring` | 🔑 `clickhouse-observability` | ClickHouse, Inc. | 0 / 1 | the person signs in inside the host | 1 | off: turn on after the vendor's terms are accepted | — |
| Operations tooling | — | 🔑 `cloudaware` | Cloudaware | 0 / 0 | a key held in a variable | 1 | off: turn on after the vendor's terms are accepted | — |
| Monitoring | `~~monitoring` | 🔑 `coralogix` | Coralogix | 0 / 19 | a key held in a variable or the person signs in inside the host | 8 | off: turn on after the vendor's terms are accepted | — |
| Monitoring | `~~monitoring` | 🔑 `cribl` | Cribl | 0 / 1 | a key held in a variable | 2 | off: turn on after the vendor's terms are accepted | — |
| Monitoring | `~~monitoring` | 🔑 `elastic` | Elastic | 0 / 6 | a key held in a variable | 10 | off: turn on after the vendor's terms are accepted | — |
| Monitoring | `~~monitoring` | 🔑 `grafana-cloud` | Grafana Labs | 0 / 1 | the person signs in inside the host | 1 | off: turn on after the vendor's terms are accepted | — |
| ITSM | `~~ITSM` | 🔑 `halo` | Halo Service Solutions | 0 / 0 | the person signs in inside the host | 1 | off: turn on after the vendor's terms are accepted | — |
| Monitoring | `~~monitoring` | 🔑 `honeycomb` | Honeycomb.io | 0 / 7 | a key held in a variable or the person signs in inside the host | 2 | off: turn on after the vendor's terms are accepted | — |
| Operations tooling | — | 🔑 `launchdarkly` | LaunchDarkly | 0 / 19 | the person signs in inside the host | 1 | off: turn on after the vendor's terms are accepted | — |
| Operations tooling | — | 🔑 `neo4j` | Neo4j, Inc. | 0 / 1 | a key held in a variable | 1 | off: turn on after the vendor's terms are accepted | — |
| Monitoring | `~~monitoring` | 🔑 `sumo-logic` | Sumo Logic, Inc. | 0 / 1 | the person signs in inside the host | 9 | off: turn on after the vendor's terms are accepted | — |
| Operations tooling | — | 🔑 `terraform` | HashiCorp | 0 / 0 | a key held in a variable | 1 | off: turn on after the vendor's terms are accepted | — |
| Security posture | — | 🔑 `wiz` | Wiz, Inc. | 0 / 1 | a key held in a variable or the person signs in inside the host | 1 | off: turn on after the vendor's terms are accepted | — |

---

## Servers the owner deploys (8)

Each creates resources in an AWS account (roles, functions, and for some a network path). 1ops never deploys one:
the owner reads the folder, deploys it, and gives its address to the switch.

| Server | What it adds (the vendor's words) | Deploy files | Read by | Switch |
|---|---|---|---|---|
| 🛠️ [`aws-eks-node-diagnostics-mcp`](library/mcp/aws-eks-node-diagnostics-mcp/) | MCP Server for AWS Ops Agent (formerly AWS DevOps Agent) to collect and analyze diagnostic logs from EKS worker nodes using SSM Automation. | `cdk.json` `deploy.sh` | — | off: the owner deploys it, then gives its address |
| 🛠️ [`aws-redshift-mcp-server`](library/mcp/aws-redshift-mcp-server/) | Reference material for deploying the Redshift MCP server. | `deploy.sh` `sam-app/samconfig.toml` `sam-app/template.yaml` | `redshift-support-specialist` | off: the owner deploys it, then gives its address |
| 🛠️ [`aws-vpc-dns-diagnostics-mcp`](library/mcp/aws-vpc-dns-diagnostics-mcp/) | MCP server for AWS Ops Agent that diagnoses VPC DNS resolution two ways no describe API can: by observing what a name actually resolves to from inside a subnet, an… | `scoped-roles.yaml` `ssm-document/dns-diagnostic-probe.yaml` `template.yaml` `test-infra/01-base-network.yaml` `test-infra/02-mode-a-scenarios.yaml` `test-infra/03-mode-b-config.yaml` | `aws-vpc-dns-investigation` | off: the owner deploys it, then gives its address |
| 🛠️ [`dx-resilience-mcp`](library/mcp/dx-resilience-mcp/) | MCP server for AWS Ops Agent that answers a question no describe API answers on its own: if one of your redundant Direct Connect VIFs fails, which prefixes stop bein… | `network-account-role.yaml` `template.yaml` | `dx-resilience-auditor` `dx-vif-resilience` | off: the owner deploys it, then gives its address |
| 🛠️ [`ecs-instance-log-mcp`](library/mcp/ecs-instance-log-mcp/) | MCP Server for AWS Ops Agent (formerly AWS DevOps Agent) to collect and analyze diagnostic logs from ECS container instances using SSM Automation. | `cdk.json` `deploy.sh` | — | off: the owner deploys it, then gives its address |
| 🛠️ [`emr-spark-troubleshooting-mcp-connect`](library/mcp/emr-spark-troubleshooting-mcp-connect/) | One-click CloudFormation deploy that registers the AWS-managed Apache Spark Troubleshooting Agent for Amazon EMR (a SageMaker Unified Studio MCP server) with AWS… | `cloudformation/integration.yaml` | — | off: the owner deploys it, then gives its address |
| 🛠️ [`postgresql-dba-mcp`](library/mcp/postgresql-dba-mcp/) | A Model Context Protocol (MCP) server for read-only diagnostics of Amazon RDS for PostgreSQL and Aurora PostgreSQL. | `template.yaml` | — | off: the owner deploys it, then gives its address |
| 🛠️ [`rds-aidba`](library/mcp/rds-aidba/) | Custom MCP server for AWS Ops Agent (formerly AWS DevOps Agent) providing safe, query-allowlisted diagnostic access to Aurora MySQL and Aurora PostgreSQL clusters (RDS… | `template.yaml` | — | off: the owner deploys it, then gives its address |

---

## Templates (2)

| Template | What it creates (the vendor's words) | Files | Switch |
|---|---|---|---|
| ➖ [`devops-agent-alarm-investigations`](library/cloudformation/devops-agent-alarm-investigations/) | Forwards Amazon CloudWatch alarms to an AWS Ops Agent (formerly AWS DevOps Agent) generic webhook, so each alarm opens an investigation. | `devops-agent-alarm-investigations.yaml` | off: reference only: the owner deploys it |
| ➖ [`devops-agent-skill-policies`](library/cloudformation/devops-agent-skill-policies/) | Adds the extra IAM permissions individual skills need to an AWS Ops Agent (formerly AWS DevOps Agent) role, on top of the AWS managed policy [`AIDevOpsAgentAccessPolic… | `devops-agent-skill-policies.yaml` | off: reference only: the owner deploys it |

