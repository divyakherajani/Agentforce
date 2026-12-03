# NovaHome on the Agentforce 4-layer stack

```mermaid
flowchart TB
    subgraph L4["4 · Agents & apps — what users talk to"]
        A1["Agentforce Agents<br/>(NovaHome service agent)"]
        A2["Prompt Builder<br/>(NovaHome Warranty templates)"]
        A3["Channels<br/>(Intercom Fin, Experience Site)"]
    end
    subgraph L3["3 · Einstein Trust Layer — what keeps it safe"]
        T1["Secure data retrieval & grounding"]
        T2["Data masking"]
        T3["Zero data retention"]
        T4["Toxicity detection"]
        T5["Audit trail & feedback"]
    end
    subgraph L2["2 · AI models — what generates the text"]
        M1["Salesforce-managed LLMs<br/>(DefaultGPT4Omni)"]
        M2["Bring your own model<br/>(Model Builder)"]
    end
    subgraph L1["1 · Data — what the answers are grounded in"]
        D1["Data Cloud<br/>(unified profiles, retrievers)"]
        D2["CRM data<br/>(Contact, Order_Detail__c)"]
        D3["Knowledge<br/>(warranty, return, cancel articles)"]
        D4["Actions / APIs<br/>(orderstatus, orderreturn, ordercancel)"]
    end

    L4 -->|"prompt + grounding request"| L3
    L3 -->|"masked, grounded prompt"| L2
    L2 -->|"response"| L3
    L3 -->|"checked response"| L4
    L1 -->|"facts for grounding"| L3
```

| Layer | Role | NovaHome in this org |
|---|---|---|
| **4. Agents & apps** | Where users ask questions and agents take actions | Agentforce service agent; the two warranty Flex templates; Intercom Fin calling the order REST endpoints |
| **3. Einstein Trust Layer** | Sits between apps and models: grounds, masks PII, filters toxicity, logs everything, and the LLM provider keeps no data | Applied automatically to every Prompt Builder and agent call |
| **2. AI models** | The LLM that writes the answer | `sfdc_ai__DefaultGPT4Omni` (Salesforce-managed); other models via Model Builder |
| **1. Data** | The trusted facts the answer must come from | `Order_Detail__c`, Contacts, Knowledge articles, the warranty policy text, Data Cloud |

The grounding lab ([grounding-lab.md](grounding-lab.md)) shows why layer 1 matters: the same model gives a vague answer without NovaHome data and a precise one with it.
