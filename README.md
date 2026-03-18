# Agno Agent Docker Setup

Este projeto configura um agente Agno simples usando Docker e docker-compose.

## Arquivos Criados

- `main.py` - Agente Agno simples com Claude
- `Dockerfile` - Configuração do container Python 3.14
- `docker-compose.yml` - Orquestração dos serviços
- `requirements.txt` - Dependências Python
- `.env.example` - Variáveis de ambiente exemplo

## Setup Rápido

1. **Copiar arquivo de ambiente:**
   ```bash
   cp .env.example .env
   ```

2. **Editar `.env`** com suas credenciais Azure OpenAI:
   ```
   AZURE_OPENAI_ENDPOINT=https://seu-resource.openai.azure.com/
   AZURE_OPENAI_API_KEY=sua-api-key-aqui
   AZURE_OPENAI_DEPLOYMENT=gpt-4o-mini
   AZURE_OPENAI_API_VERSION=2025-01-01-preview
   ```

3. **Construir e rodar:**
   ```bash
   docker-compose up --build
   ```

## Acesso

- **API Docs:** http://localhost:8000/docs
- **Health Check:** http://localhost:8000/health
- **AgentOS UI:** Conecte em https://os.agno.com apontando para http://localhost:8000

## Comandos Úteis

```bash
# Rodar em background
docker-compose up -d

# Ver logs
docker-compose logs -f

# Parar serviços
docker-compose down

# Reconstruir imagem
docker-compose build --no-cache
```

## Estrutura

```
.
├── main.py              # Código do agente
├── Dockerfile           # Configuração Docker
├── docker-compose.yml   # Orquestração
├── requirements.txt     # Dependências
├── .env.example         # Variáveis de ambiente
└── data/               # Diretório de dados (criado automaticamente)
```

## Variáveis de Ambiente

- `AZURE_OPENAI_ENDPOINT` - Obrigatório: Endpoint do Azure OpenAI
- `AZURE_OPENAI_API_KEY` - Obrigatório: API key do Azure OpenAI
- `AZURE_OPENAI_DEPLOYMENT` - Obrigatório: Nome do deployment (ex: gpt-4o-mini)
- `AZURE_OPENAI_API_VERSION` - Obrigatório: Versão da API (default: 2025-01-01-preview)
- `AGNO_TELEMETRY` - Opcional: Desabilita telemetria (default: false)
- `DB_FILE` - Opcional: Caminho do banco SQLite (default: agno.db)
