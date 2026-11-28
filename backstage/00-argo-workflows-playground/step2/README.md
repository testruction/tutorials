# Generate runs on demand

Use these commands during a demo to fill the **Argo Workflows** tabs of Backstage with new runs, successful or failed, then act on them.

The `argo` command line is installed and talks to the cluster with the kubeconfig of the terminal.

## Start runs

List the workflows that can be started.

```bash
demo-run list
```{{exec}}

Start a successful run of the code review agent.

```bash
demo-run code-review-agent success
```{{exec}}

Start a failed run of the research agent.

```bash
demo-run research-agent failure
```{{exec}}

Start three runs of the support ticket agent with a random outcome: the tools fail at random and are retried.

```bash
demo-run support-ticket-agent random 3
```{{exec}}

Start one failed run of every workflow.

```bash
demo-run all failure
```{{exec}}

Start ten runs of random workflows with random outcomes.

```bash
demo-run mix 10
```{{exec}}

`demo-run` is a wrapper of `argo submit`. The same run, without the wrapper:

```bash
argo submit -n demo --from workflowtemplate/data-analysis-agent \
  -p outcome=failure -l app=data-analysis-agent,outcome=failure
```{{exec}}

> The `app` label makes the run appear in the tab of the `data-analysis-agent` component.

## Follow the runs

List the runs, the most recent first.

```bash
argo list -n demo
```{{exec}}

> At most 8 runs are processed at a time. The others are **Pending**, with the message `Workflow processing has been postponed`, until a slot is free.

Follow the last run until it ends: its steps, their status and their duration.

```bash
argo watch -n demo @latest
```{{exec}}

> Press **CTRL+C** to stop watching.

Display the logs of the last finished run: the simulated LLM calls, tool calls and errors.

```bash
argo logs -n demo $(argo list -n demo --completed -o name | head -n 1)
```{{exec}}

## Act on the runs

Some runs wait for a human approval: their status is **Running** with a suspended step. They resume on their own after 30 seconds. Approve them now.

```bash
argo list -n demo --running -o name | xargs -r argo resume -n demo
```{{exec}}

> The command has no effect on the runs that do not wait for an approval.

Retry the failed steps of the last failed run.

```bash
argo retry -n demo $(argo list -n demo --status Failed -o name | head -n 1)
```{{exec}}

> With the `failure` outcome, the run fails again at the same step.

Stop every run that is still running. Their exit handlers run, for instance the rollback of `db-migration`.

```bash
argo list -n demo --running -o name | xargs -r argo stop -n demo
```{{exec}}

## Schedules

The scheduled runs use the `random` outcome. List the schedules.

```bash
argo cron list -n demo
```{{exec}}

Pause the schedules, so that only the runs that you start appear.

```bash
argo cron list -n demo -o name | xargs argo cron suspend -n demo
```{{exec}}

Start them again.

```bash
argo cron list -n demo -o name | xargs argo cron resume -n demo
```{{exec}}

## Clean up

Delete the finished runs, to start a demo with empty tabs.

```bash
argo delete -n demo --completed
```{{exec}}
