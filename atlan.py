"""
Atlan MCP server + LangChain/LangGraph
---------------------------------------
Prereqs:
  pip install langchain langgraph langchain-mcp-adapters langchain-anthropic
  # (swap langchain-anthropic for langchain-openai etc. if you use a different model)
  # Docker must be installed and running, OR use the `uvx` variant below instead.

Env vars you need:
  ATLAN_API_KEY   - generate in Atlan: Admin Center -> API Keys
  ATLAN_BASE_URL  - e.g. https://your-instance.atlan.com
  ATLAN_AGENT_ID  - optional, identifies the agent in Atlan's UI
"""

import asyncio
import os

from langchain_mcp_adapters.client import MultiServerMCPClient
from langgraph.prebuilt import create_react_agent
from langchain.chat_models import init_chat_model

ATLAN_API_KEY = os.environ.get("ATLAN_API_KEY", "your_api_key")
ATLAN_BASE_URL = os.environ.get("ATLAN_BASE_URL", "https://your-instance.atlan.com")
ATLAN_AGENT_ID = os.environ.get("ATLAN_AGENT_ID", "")

# --- Option A: Docker-hosted Atlan MCP server (stdio transport) ---
client = MultiServerMCPClient(
    {
        "atlan": {
            "command": "docker",
            "args": [
                "run", "-i", "--rm",
                "-e", "ATLAN_API_KEY",
                "-e", "ATLAN_BASE_URL",
                "-e", "ATLAN_AGENT_ID",
                "ghcr.io/atlanhq/atlan-mcp-server:latest",
            ],
            "env": {
                "ATLAN_API_KEY": ATLAN_API_KEY,
                "ATLAN_BASE_URL": ATLAN_BASE_URL,
                "ATLAN_AGENT_ID": ATLAN_AGENT_ID,
            },
            "transport": "stdio",
        }
    }
)

# --- Option B: no Docker, use uv/uvx instead (uncomment to use) ---
# client = MultiServerMCPClient(
#     {
#         "atlan": {
#             "command": "uvx",
#             "args": ["atlan-mcp-server"],
#             "env": {
#                 "ATLAN_API_KEY": ATLAN_API_KEY,
#                 "ATLAN_BASE_URL": ATLAN_BASE_URL,
#                 "ATLAN_AGENT_ID": ATLAN_AGENT_ID,
#             },
#             "transport": "stdio",
#         }
#     }
# )


async def main():
    # Pulls in Atlan's tools: search_assets_tool, get_assets_by_dsl_tool,
    # traverse_lineage_tool, update_assets_tool, create_glossaries, etc.
    tools = await client.get_tools()

    model = init_chat_model("anthropic:claude-sonnet-4-6")  # or "openai:gpt-4.1", etc.
    agent = create_react_agent(model, tools)

    result = await agent.ainvoke(
        {
            "messages": [
                {
                    "role": "user",
                    "content": (
                        "Find tables in the Snowflake connection with 'revenue' "
                        "in the name that are uncertified, and list their owners."
                    ),
                }
            ]
        }
    )
    print(result["messages"][-1].content)


if __name__ == "__main__":
    asyncio.run(main())


# ---------------------------------------------------------------------------
# Want explicit control over the graph instead of create_react_agent?
# Wire it manually with StateGraph:
# ---------------------------------------------------------------------------
"""
from langgraph.graph import StateGraph, MessagesState, START
from langgraph.prebuilt import ToolNode, tools_condition

def call_model(state: MessagesState):
    response = model.bind_tools(tools).invoke(state["messages"])
    return {"messages": response}

builder = StateGraph(MessagesState)
builder.add_node(call_model)
builder.add_node(ToolNode(tools))
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", tools_condition)
builder.add_edge("tools", "call_model")
graph = builder.compile()
"""