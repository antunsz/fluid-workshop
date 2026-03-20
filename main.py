from agno.agent import Agent
from agno.db.sqlite import SqliteDb
from agno.models.azure import AzureOpenAI
from agno.knowledge.embedder.azure_openai import AzureOpenAIEmbedder
from agno.os import AgentOS
from agno.tools.mcp import MCPTools
from agno.knowledge.knowledge import Knowledge
from agno.vectordb.chroma import ChromaDb

import os

knowledge = Knowledge(
    vector_db=ChromaDb(
        collection="vectors",
        path="data/chromadb",
        persistent_client=True,
        embedder=AzureOpenAIEmbedder(
            azure_endpoint=os.getenv("AZURE_OPENAI_ENDPOINT"),
            api_key=os.getenv("AZURE_OPENAI_API_KEY"),
            azure_deployment=os.getenv("AZURE_OPENAI_EMBEDDING_DEPLOYMENT"),
            api_version=os.getenv("AZURE_OPENAI_API_VERSION")
        ),
    ),
)

# Add documents from any source
knowledge.insert(path="/app/pdfs/")

# Create a simple Agno agent with Azure OpenAI
agno_assist = Agent(
    name="Agno Assist",
    model=AzureOpenAI(
        azure_endpoint=os.getenv("AZURE_OPENAI_ENDPOINT"),
        api_key=os.getenv("AZURE_OPENAI_API_KEY"),
        azure_deployment=os.getenv("AZURE_OPENAI_DEPLOYMENT"),
        api_version=os.getenv("AZURE_OPENAI_API_VERSION")
    ),
    db=SqliteDb(db_file="agno.db"),  # session storage
    tools=[MCPTools(url="https://docs.agno.com/mcp")],  # Agno docs via MCP
    add_datetime_to_context=True,
    add_history_to_context=True,  # include past runs
    num_history_runs=3,  # last 3 conversations
    markdown=True,
    enable_agentic_memory=True,
    knowledge=knowledge,
    debug_mode=True,
)

# Serve via AgentOS → streaming, auth, session isolation, API endpoints
agent_os = AgentOS(agents=[agno_assist], tracing=True)
app = agent_os.get_app()

# Add CORS middleware
from fastapi.middleware.cors import CORSMiddleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["https://os.agno.com", "http://localhost:3000", "http://localhost:8000"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
