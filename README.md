# Lanni.io 

> A C# .NET API that ensures your group always pays its debts 🦁

Lanni.io is an expense-splitting API (think Splitwise) built as a hands-on lab to learn the .NET ecosystem in depth: ASP.NET Core, Entity Framework Core, Dapper, async programming, messaging and Docker.

> 🚧 **Status:** under construction. Phases 1–6 done; messaging is optional.

---

## What it does (planned)

- Create **groups** (a trip, an apartment, a couple) and add **participants**
- Register **expenses**: who paid, how much, and who shares it (equal split)
- Handle the "lost cent" problem (R$ 100 / 3 = 33.33 + 33.33 + 33.34)
- Compute each person's **balance** within the group
- **Simplify debts**: turn many crossed payments into the minimum number of transfers
- Register **settlements** ("B paid A R$ 30")

## Tech stack

| Area | Technology |
|---|---|
| Language / Framework | C# · .NET 10 · ASP.NET Core Web API (Controllers) |
| API documentation | OpenAPI + Swagger UI |
| Writes / business rules | Entity Framework Core |
| Heavy reads / reports | Dapper |
| Database | SQL Server (Express) |
| Containers | Docker · Docker Compose |
| Messaging (optional, last phase) | RabbitMQ or Amazon SQS |
| Front end | Angular (to be decided) |

### Why EF Core *and* Dapper?

Each one is used where it is strongest. **EF Core** handles writes, transactions and migrations (creating an expense together with its splits). **Dapper** handles read-heavy queries with hand-written SQL (balances and statements).

## Roadmap

- [x] **Phase 1 – Foundation:** solution, Web API, OpenAPI + Swagger UI, Git
- [x] **Phase 2 – Modeling + EF Core:** entities, `DbContext`, migrations, SQL Server in Docker
  - [x] Domain entities (Guid v7 ids)
  - [x] Infrastructure project + `DbContext`
  - [x] Entity configuration (decimal precision, relationships)
  - [x] First migration
- [x] **Phase 3 – Business rules:** groups, participants, expenses with equal split, DTOs and validation
  - [x] Groups and participants endpoints
  - [x] Expenses with equal split (lost cent goes to the last participant)
  - [x] Settlements
- [x] **Phase 4 – Dapper:** balances and statements
  - [x] Balances per participant (`GET /api/grupos/{id}/saldos`)
  - [x] Statements (`GET /api/grupos/{id}/extrato`)
- [x] **Phase 5 – Debt simplification algorithm:** pure, testable logic (`GET /api/grupos/{id}/transferencias`)
- [x] **Phase 6 – Docker:** API Dockerfile + `docker compose` for API and SQL Server
- [ ] **Phase 7 – Messaging (optional):** `ExpenseCreated` event + consumer
- [ ] **Later:** Angular front end, authentication

## Planned domain model

```mermaid
erDiagram
    GRUPO ||--o{ PARTICIPANTE : has
    GRUPO ||--o{ DESPESA : has
    GRUPO ||--o{ ACERTO : has
    DESPESA ||--o{ DIVISAO_DESPESA : splits_into
    PARTICIPANTE ||--o{ DESPESA : pays
    PARTICIPANTE ||--o{ DIVISAO_DESPESA : owes
```

## Project structure

```
Lanni.io/
├── Lanni.slnx
└── src/
    ├── Lanni.Api/              # Controllers, Program.cs, OpenAPI/Swagger
    ├── Lanni.Domain/           # Entities (no EF dependency)
    └── Lanni.Infrastructure/   # DbContext, entity configurations, migrations
└── tests/
    └── Lanni.Domain.Tests/     # xUnit tests for domain rules
```

## Getting started

**Requirements:** [Docker Desktop](https://www.docker.com/products/docker-desktop/) (and the [.NET SDK 10](https://dotnet.microsoft.com/download) to run outside Docker)

```bash
git clone https://github.com/JGois1/Lanni.io.git
cd Lanni.io
cp .env.example .env   # then set a strong SA_PASSWORD
docker compose up -d --build
```

Then open `http://localhost:8080/swagger`. In Development the API applies EF Core migrations on startup, so the database is created automatically.

### Running the API outside Docker

```bash
docker compose up -d sqlserver
dotnet user-secrets set "ConnectionStrings:Default" "Server=localhost,1433;Database=Lanni;User Id=sa;Password=<SA_PASSWORD>;TrustServerCertificate=True" --project src/Lanni.Api
dotnet run --project src/Lanni.Api
```

Then open `http://localhost:5156/swagger`.

### Tests

```bash
dotnet test
```

## Key decisions

- **Guid v7 as primary key:** generated in C#, not sequential in URLs, and time-ordered to avoid index fragmentation in SQL Server.
- **`decimal` for money**, never `double`.
- **Splits are stored**, not recalculated, so rule changes never rewrite history.
- **Dates stored in UTC.**

## License

Personal learning project.
