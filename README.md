# Limitwise

> AI copilot for credit card limit-increase reviews: a LangChain agent with custom guardrails, three MCP servers, an in-house probability-of-default model, RAG over the credit policy, and end-to-end observability in MLflow.

**Status:** 🚧 work in progress. The design is in [`docs/master-guide.md`](docs/master-guide.md) (Spanish).

## What it does

A risk analyst asks *"Review application SOL-0042"* in Open WebUI. The agent gathers evidence through MCP tools: application data, a 6-month credit profile, a calibrated probability of default from its own ML model, and a deterministic policy evaluation. It then searches the credit policy and returns a structured, validated memo with a proposed decision, cited rules and charts. **The analyst decides**; the LLM never decides or computes figures.

## Architecture

```
Open WebUI (pipe) ──SSE──> agent-api (LangChain v1 + middleware guardrails)
                               ├── bank-mcp   applications & clients (only service with PII)
                               ├── fin-mcp    credit profile · PD model · policy rules engine
                               ├── rag-mcp    policy & model-card retrieval (pgvector)
                               └── LiteLLM    LLM gateway
MLflow: training runs · model registry · agent traces · evals      Postgres + pgvector
```

## Stack

Python 3.12 · uv · LangChain v1 · Pydantic v2 · MCP Python SDK · FastAPI · scikit-learn · LightGBM · PyTorch · MLflow · LiteLLM · Postgres + pgvector · Open WebUI · Docker Compose

## Repository layout

| Folder | Contents |
|---|---|
| `packages/contracts` | Pydantic models shared across services |
| `services/` | Long-running services: agent, three MCP servers, Open WebUI pipe |
| `jobs/` | One-off jobs: model training, synthetic data seed, RAG ingestion |
| `knowledge/` | RAG source documents (credit policy) |
| `evals/` | Golden sets and evaluation scripts for the agent and the RAG |
| `infra/` | LiteLLM, MLflow and Postgres configuration |
| `docs/` | Master guide, architecture decision records, phase notes |

## Data

The PD model is trained on the *Default of Credit Card Clients* dataset (Yeh, I. C., 2009), UCI Machine Learning Repository, [doi:10.24432/C55S3H](https://doi.org/10.24432/C55S3H), licensed under CC BY 4.0. All customer identities in the application are synthetic.

## Disclaimer

Educational and demonstration project. It is not a credit decision system and does not provide financial advice.

## License

[MIT](LICENSE)
