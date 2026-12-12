# Advanced Software Design & Architecture (ASDA) — P01–P12

Bu repo **ASDA** fanining **P01–P12** amaliyotlari bo'yicha ishni saqlaydi: har amaliyot uchun hisobot, kurs materiallari va runnable kod (Dart).

> Manba: teaching.ultimerinc.com (guruh 23-313 SW). Materiallar kurs kontentidan olingan — repo **private** saqlangani ma'qul.

## Tuzilma

```
reports/      00-overview.md + P01..P12.md   ← har amaliyot hisoboti (o'zbekcha)
materials/    P01..P12/                       ← kurs materiallari (.md / .html)
practices/    P01..P12/code/                  ← runnable kod (Dart; P01 baseline, P02 Python lab)
```

## 4 ta Learning Outcome (LO)

- **LO1** — Arxitektura uslublari va sifat trade-off'larini solishtirish
- **LO2** — Ssenariy uchun arxitektura loyihalash (pattern, concurrency, data)
- **LO3** — Resilience / scalability / operability / sustainability ni test va o'lchov bilan yaxshilash
- **LO4** — Yangi trendlar va kelajak evolyutsiyasini baholash

## Amaliyotlar indeksi

| # | Mavzu | Asosiy texnologiya / pattern | Hisobot |
|---|-------|------------------------------|---------|
| P01 | Course intro + baseline | Design thinking (requirements, quality, rules) | [reports/P01.md](reports/P01.md) |
| P02 | OS lab | Kernel, process, fork/exec/wait | [reports/P02.md](reports/P02.md) |
| P03 | Hotel domain + UML | 4 UML diagramma, domain model | [reports/P03.md](reports/P03.md) |
| P04 | Refactor | Unit testlar, SOLID | [reports/P04.md](reports/P04.md) |
| P05 | DDD contexts | Bounded context, quality scenarios | [reports/P05.md](reports/P05.md) |
| P06 | Modular monolith | Import-linter / ArchUnit, ADR | [reports/P06.md](reports/P06.md) |
| P07 | Web + DB | PostgreSQL, Docker, OpenAPI, ORM | [reports/P07.md](reports/P07.md) |
| P08 | Cache | Redis, TTL, cache-aside, invalidation | [reports/P08.md](reports/P08.md) |
| P09 | Concurrency | Lock, isolation, exclusion constraint | [reports/P09.md](reports/P09.md) |
| P10 | Async | Background worker, bounded queue | [reports/P10.md](reports/P10.md) |
| P11 | Idempotency | Idempotency key, backoff, atomic tx | [reports/P11.md](reports/P11.md) |
| P12 | Replication | Read replica, read-your-writes, failover | [reports/P12.md](reports/P12.md) |
| P12b | Two-phase commit | 2PC, PREPARE TRANSACTION, blocking window | [reports/P12b.md](reports/P12b.md) |
| P12c | Outbox + Saga | Transactional outbox, relay, saga, broker | [reports/P12c.md](reports/P12c.md) |
| P13 | Service boundaries | Call vs event, modular monolith vs microservice | [reports/P13.md](reports/P13.md) |

To'liq umumiy manzara: [reports/00-overview.md](reports/00-overview.md)

## Asosiy g'oya

Butun kurs **bitta ilovani** (chipta → mehmonxona bron qilish) bosqichma-bosqich quradi. Har amaliyot bitta sifat atributini yaxshilaydi va keyingi muammoni ochadi: P03 da double-booking bug'i ataylab qoldiriladi → P07/P08 DB va kesh qo'shadi → **P09 o'sha bug'ni 4 usulda tuzatadi** → P10 async → P11 idempotency → P12 read replica.
