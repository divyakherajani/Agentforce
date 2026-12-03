# Store Hours subagent + Flow action

**Org:** agentforce · **Date:** 2026-12-04 · **Preview mode:** simulated actions (live actions need a real agent user; the draft still has the `NEW AGENT USER` placeholder)

## What was added

**Flow** [`Get_Store_Hours`](../force-app/main/default/flows/Get_Store_Hours.flow-meta.xml): autolaunched, active.

| Variable | Direction | Value |
|---|---|---|
| `Day` | input (optional) | e.g. "Sunday". Agent actions need at least one input |
| `StoreHours` | output | Mon–Fri 9 AM–8 PM, Sat 10 AM–6 PM, Sun 11 AM–5 PM, closed public holidays |
| `SupportHours` | output | Phone and chat: Mon–Sat 8 AM–10 PM |

Hours are sample values for training.

**Subagent** `store_hours` in [`NovaHome_FAQ_Agent.agent`](../force-app/main/default/aiAuthoringBundles/NovaHome_FAQ_Agent/NovaHome_FAQ_Agent.agent):

- Description: store opening hours and support hours, including weekends and holidays.
- Action `Get_Store_Hours` → `flow://Get_Store_Hours` (input `Day`, outputs `StoreHours`, `SupportHours`).
- Instructions: always call the action and never guess; pass the day if one is named; include support hours if asked; one or two sentences.
- Router: new `go_to_store_hours` transition.

`sf agent validate authoring-bundle`: 0 errors.

## Preview and trace

Session `01a23db5-9ad1-7b47-9f7f-8a0510f99253`. Read with `sf agent trace read --session-id <id> --format detail --dimension actions|routing`.

| # | Question | Routing | Action | Reply |
|---|---|---|---|---|
| 1 | What time do you open on Sunday? | Router → **store_hours** | **Get_Store_Hours** `{"Day":"Sunday"}` | "We open at 11:00 AM on Sunday." |
| 2 | Are your stores open on weekends, and until what time can I call support? | Router answered itself, no transition | None | Sat 10–6, Sun 11–5; support "any day, 8 AM–10 PM" |
| 3 | Does my fridge have a warranty? | Router → **warranty_policy_details** | None (subagent has no actions) | Asks for order or model details |

### How Q1 was planned (trace steps)

1. `EnabledToolsStep` (agent_router): 9 `go_to_*` transitions, including the new `go_to_store_hours`.
2. `LLMStep` (Agent Router): the LLM picks `go_to_store_hours`, matching the question to the subagent description.
3. `TransitionStep`: Agent Router → store_hours.
4. `EnabledToolsStep` (store_hours): only `get_store_hours` is available.
5. `LLMStep` (Store Hours): following "always call Get_Store_Hours", it calls the action and fills `Day = "Sunday"` from the question.
6. `FunctionStep`: Get_Store_Hours runs (simulated, 756 ms).
7. `LLMStep` (Store Hours): writes the reply from the output, answering for Sunday only, as instructed.
8. `OutputEvaluationStep` / `GuardrailsStep`: Trust Layer checks before the reply is returned.

## Findings

- **Routing and action selection work.** Q1 went straight to the new subagent and action, with the input filled from the user's words.
- **Q2 skipped the subagent.** The router answered from the previous turn's action output already in the conversation, so no new routing or action call happened.
- **Simulation can mislead.** The simulated action invented `SupportHours = "Monday-Sunday"`, but the real Flow says Monday–Saturday. Q2's "support any day of the week" came from that invented value. Re-run with `--use-live-actions` once an agent user exists to get the real Flow output.
- **Q3 shows the gap** from [faq-agent-preview.md](faq-agent-preview.md): Warranty Policy Details still has no action or grounding.
