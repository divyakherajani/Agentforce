# Grounding lab: NovaHome warranty policy

**Org:** agentforce (Developer Edition) · **Model:** `sfdc_ai__DefaultGPT4Omni` · **Run:** 2026-12-03

**Question:** *What is NovaHome's warranty policy?*

Two Flex prompt templates in Prompt Builder, identical except for grounding:

| Template | What the prompt contains |
|---|---|
| `NovaHome_Warranty_Ungrounded` | Role ("NovaHome support assistant") + the question |
| `NovaHome_Warranty_Grounded` | Role + the warranty policy text + "answer ONLY from the policy, otherwise say you don't know" + the question |

Source: [`force-app/main/default/genAiPromptTemplates`](../force-app/main/default/genAiPromptTemplates)

> The policy text is a sample written for this lab. Replace it with the official NovaHome policy if one is provided.

## Ungrounded response

> Thank you for reaching out. NovaHome offers a standard warranty on all its products, which typically covers manufacturing defects and malfunctions under normal use for a specified period. The warranty duration and terms may vary depending on the product. For detailed information about your specific item, please refer to the warranty card included with your purchase or visit our website. If you need further assistance, feel free to contact our support team.

## Grounded response

> NovaHome's warranty policy includes the following terms:
>
> 1. All NovaHome appliances have a 2-year limited warranty from the date of delivery.
> 2. Compressors and motors are covered for 5 years.
> 3. The warranty covers manufacturing defects in parts and workmanship, with free repairs, including labor, during the warranty period.
> 4. The warranty does not cover damage caused by misuse, accidents, power surges, unauthorized repairs, or normal wear of consumable parts such as filters, bulbs, and seals.
> 5. To make a warranty claim, you must contact NovaHome Support with your order number and a photo or video of the issue. A technician visit will be scheduled within 3 working days.
> 6. If the product cannot be repaired, NovaHome will replace it with the same or an equivalent model.
> 7. The warranty is valid only in the country of purchase and is not transferable.
>
> If you have further questions or need assistance, I can connect you with a NovaHome agent.

## What changed

| | Ungrounded | Grounded |
|---|---|---|
| Specific terms (2 years, 5 years, 3 days) | None: "a specified period", "may vary" | All stated |
| Exclusions and claim steps | Missing | Listed |
| Source of the answer | The model's general knowledge | NovaHome's own policy text |
| Risk | Vague, or invented terms if pushed | Limited to the policy; told to say "don't know" otherwise |

The model knows nothing about NovaHome, so without grounding it can only give a generic, hedged answer. Putting the policy into the prompt turns the same model into an accurate NovaHome agent. In production the policy would come from a Knowledge article or Data Cloud retriever rather than being pasted in.

## Re-run it

Prompt Builder → open either template → enter the question → **Preview**. Or run anonymous Apex with `ConnectApi.EinsteinLLM.generateMessagesForPromptTemplate('<template name>', input)`.
