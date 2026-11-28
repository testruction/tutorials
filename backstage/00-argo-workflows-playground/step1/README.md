# Environment

The initialization ends with the startup statistics and the status of the playground. Display them again at any time.

```bash
playground-status
```{{exec}}

Backstage runs in the `backstage` namespace.

```bash
kubectl -n backstage get pods,services
```{{exec}}

Application | URL
--- | ---
Backstage | [Click here]({{TRAFFIC_HOST1_7007}}) (sign in as **guest**)
Argo Workflows | [Click here]({{TRAFFIC_HOST1_2746}})

## The catalog

The catalog holds two systems, each owned by a team:

System | Owner | Components
--- | --- | ---
`storefront` | `platform-team` | `demo-pipeline` (delivery), `nightly-backup` and `db-migration` (operations)
`agent-platform` | `ai-team` | seven agents, the `llm-gateway` service and its API

Open a component, then its **Argo Workflows** tab: the runs of the workflows labeled `app=<component>` are listed. Click on a row to display its DAG.

## The simulated workflows

Nothing calls a real model or system: each step prints what it would do and sleeps a few seconds. The shared steps (`llm`, `tool`, `check`, `approval`, `notify`) are in the `toolkit` workflow template.

Agent | Pattern | Failure
--- | --- | ---
`code-review-agent` | parallel checks, then a draft / critique loop | the security scan finds a CVE
`incident-triage-agent` | context gathering, then a branch on the confidence of the diagnosis | the logs cannot be read
`docs-writer-agent` | fan-out over a dynamic list of modules, then fan-in | the docs storage is full
`support-ticket-agent` | retrieval from a knowledge base, guardrail | the guardrail blocks the reply
`data-analysis-agent` | self-correction loop: write SQL, check it, correct it | no valid query after 3 attempts
`dependency-upgrade-agent` | plan, upgrade each package, human approval | the tests fail after the upgrade
`research-agent` | parallel searches, citation check | some claims have no source

Each workflow takes an `outcome` parameter:

* `random` (scheduled runs): the tools fail randomly, and are retried up to 3 times.
* `success`: nothing fails.
* `failure`: the workflow fails at the step of the table above, after its retries.

One `success` and one `failure` run of each workflow was started during the initialization. List them.

```bash
kubectl -n demo get workflows -l outcome -L app,outcome
```{{exec}}

Start another run, for instance a failed run of the data analysis agent.

```bash
kubectl create -f - <<EOF
apiVersion: argoproj.io/v1alpha1
kind: Workflow
metadata:
  generateName: data-analysis-agent-failure-
  namespace: demo
  labels:
    app: data-analysis-agent
    outcome: failure
spec:
  workflowTemplateRef:
    name: data-analysis-agent
  arguments:
    parameters:
      - name: outcome
        value: failure
EOF
```{{exec}}

Watch the workflows in a second terminal tab.

```bash
kubectl -n demo get workflows --watch
```{{exec}}

> Some agents wait for a human approval (a suspended step). They resume on their own after 30 seconds, or earlier with the **Resume** button of the Argo Workflows console.

> **Notice**:
> The plugin needs the `argoworkflows.argoproj.io/workflow-selector` and `backstage.io/kubernetes-namespace` annotations on the entity (see `~/deploy/backstage/catalog-info.yaml`), and an `argoWorkflows` instance in the configuration of Backstage. The image reads the URL and the service account token of the `backstage` account (created in the `argo` namespace) from the `ARGO_WORKFLOWS_URL` and `ARGO_WORKFLOWS_TOKEN` variables.
