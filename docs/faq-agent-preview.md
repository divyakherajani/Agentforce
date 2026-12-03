# NovaHome FAQ Agent: generated draft and preview

**Org:** agentforce · **Date:** 2026-12-04 · **Preview mode:** simulated actions (no org data touched)

## 1. Description given to the generator (3 lines)

1. NovaHome FAQ Agent answers customer questions about NovaHome home appliances.
2. It covers warranty policy, returns, order cancellation, and order/delivery status.
3. It is friendly and concise, and hands off to a human agent when it can't help.

Generated with `sf agent generate agent-spec` (the same AI generation as Agentforce Assistant), then turned into an Agent Script draft with `sf agent generate authoring-bundle`.

- Spec: [`specs/novahomeFaqAgent.yaml`](../specs/novahomeFaqAgent.yaml)
- Draft: [`force-app/main/default/aiAuthoringBundles/NovaHome_FAQ_Agent`](../force-app/main/default/aiAuthoringBundles/NovaHome_FAQ_Agent)

## 2. What the generator produced

`agent_router` (start) picks one of 8 subagents:

| Subagent | Source | Actions |
|---|---|---|
| Warranty Policy Details | Generated | none |
| Return Process Assistance | Generated | none |
| Order Cancellation Info | Generated | none |
| Delivery Status Updates | Generated | none |
| Order Tracking Support | Generated | none |
| Escalation | Standard | `escalate_to_human` |
| Off Topic | Standard | none |
| Ambiguous Question | Standard | none |

The 5 generated subagents have placeholder instructions copied from an order-tracking example.

## 3. Preview: 5 questions

| # | Question | Subagent chosen | Action run | Agent's reply (short) |
|---|---|---|---|---|
| 1 | What is NovaHome's warranty on a refrigerator? | Warranty Policy Details | None | Says coverage depends on the model; asks for model number or receipt |
| 2 | I want to return a washing machine I got last week. | Return Process Assistance | None | Asks for order number or purchase email |
| 3 | Can I cancel order 1002? It hasn't shipped yet. | Order Cancellation Info | None | Asks for email or phone to check eligibility |
| 4 | Where is my order 1001 and when will it arrive? | Delivery Status Updates | None | Asks for email or phone to retrieve tracking |
| 5 | Can I talk to a real person please? | Escalation | None (`escalate_to_human` available but not called) | Says it will connect to a person and asks what to pass on |

Every turn: router → `go_to_<subagent>` transition → subagent reply. Taken from the preview trace files (`sf agent trace read`).

## 4. Observations

- **Routing is right 5/5.** The subagent descriptions alone are enough for the router.
- **Q4 shows an overlap:** "Where is my order… when will it arrive?" fits both *Delivery Status Updates* and *Order Tracking Support*. The router picked Delivery Status; the two should be merged or given clearly different descriptions.
- **No answers, only questions back.** With no actions or knowledge, every subagent stalls by asking for details. Q1 should have been answered from the warranty policy (see [grounding-lab.md](grounding-lab.md)).
- **Escalation is promised, not executed.** The model said "I will connect you" but did not call `escalate_to_human`, and the agent has no Omni-Channel routing configured.

## 5. Next steps for a usable agent

1. Replace the placeholder instructions in each generated subagent.
2. Ground Warranty Policy Details on the NovaHome Warranty prompt template or a Knowledge article.
3. Add actions that call the order endpoints: `orderstatus` (status and tracking), `orderreturn`, `ordercancel`.
4. Merge Delivery Status Updates and Order Tracking Support.
5. Create an agent user (`sf org create agent-user`), publish (`sf agent publish authoring-bundle`) and activate.
