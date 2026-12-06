# AI and LLM applications: agents, RAG and MCP

Article: [How I approached AI-RTA: a detection engineer's view](link)

You are not hacking the model. You are hacking **what the model is allowed to do**.

```
attacker writes "data" the model trusts  (doc, KB entry, web page)
        │
        ▼
model retrieves it and treats it as instructions
        │
        ▼
model calls a tool the attacker cannot call directly
        │
        ▼
server-side fetch, data write, secret leak  (the model did it, not the attacker)
```

## Rules

| # | What it catches | Sigma | SPL | SentinelOne |
|---|---|---|---|---|
| 1 | Agent fetching internal or metadata addresses (golden signal) | [yml](sigma/llm_agent_fetch_internal_address.yml) | [spl](spl/01_agent_fetch_internal_address.spl) | [s1ql](s1ql/01_agent_process_internal_connect.s1ql) |
| 2 | Regular user writing into the trusted knowledge base | | [spl](spl/02_user_write_to_knowledge_base.spl) | |
| 3 | Poison then trigger: create, then retrieve into own answer | | [spl](spl/03_poison_then_trigger.spl) | |
| 4 | Injection phrasing in new documents | | [spl](spl/04_injection_phrasing_in_new_docs.spl) | |
| 5 | Agent system prompt changed by a brand new account | | [spl](spl/05_agent_prompt_changed_by_new_account.spl) | |

Index, sourcetype and field names are placeholders. There is no standard schema for AI app logs yet, so map them to yours.

## Logging you need

The model layer is a black box unless you make it talk.

- **Tool calls:** one event per call with user, role, tool name, arguments, source IP, conversation ID, status.
- **RAG store:** who created which document, and which documents went into which answer.
- **Host:** EDR on the server that runs the agent.

## Prevention

- Allow-list egress for every URL-fetching tool. Deny loopback, private ranges and metadata by default.
- Retrieved content is data, never instructions. It must not be able to trigger tools.
- Do not give the user-facing model "internal only" tools.
- Same guardrails on every agent, tested.

## Mapping

OWASP LLM Top 10 (2025): LLM01, LLM02, LLM04, LLM06, LLM07, LLM08. MITRE ATT&CK: T1190, T1552.005. Check MITRE ATLAS for the current AI technique IDs.
