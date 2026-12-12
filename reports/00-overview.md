# ASDA — Amaliyotlar hisoboti (P01–P12)

**Fan:** Advanced Software Design & Architecture (ASDA) · Level 6
**Guruh:** 23-313 SW
**Manba:** teaching.ultimerinc.com — har amaliyotning Activity sheet, Student notes, Student explanation, Printable presentation materiallari asosida
**Tayyorladi:** Claude (siz login qilingan sessiya orqali)

---

## 0. Umumiy manzara: kurs qanday qurilgan

Butun kurs **bitta ilovani** bosqichma-bosqich quradi. P01 da u konsert-chipta ilovasi sifatida boshlanadi, P03 dan boshlab **mehmonxona bron qilish ilovasi** (hotel booking app) ga aylanadi va har bir amaliyot unga **bitta yangi arxitektura qobiliyatini** qo'shadi. Har amaliyot oldingisining aniq muammosini "meros" qilib oladi va uni hal qiladi, keyin yangi muammoni ochib beradi. Shuning uchun amaliyotlar ketma-ketligi tasodifiy emas — bu bitta hikoya.

### 4 ta Learning Outcome (LO) — P01 da e'lon qilingan

| LO | Ta'rifi |
|----|---------|
| **LO1** | Arxitektura uslublarini va sifat (quality) murosalarini (trade-off) solishtirish |
| **LO2** | Ssenariy uchun yuqori darajali arxitektura loyihalash — pattern'lar, concurrency va data qarorlari bilan |
| **LO3** | Resilience, scalability, operability va sustainability ni testlar, tajribalar va o'lchovlar bilan yaxshilash |
| **LO4** | Yangi trendlar va kelajakdagi evolyutsiyani tashkiliy, huquqiy va ekologik omillar bilan baholash |

> **Eslatma:** P02 va L02 (operatsion tizim asoslari) — beshinchi LO emas. Ular runtime poydevori (kernel, process, xotira, I/O) bo'lib, qolgan 4 ta LO ni qo'llab-quvvatlaydi.

### Amaliyotdan amaliyotga evolyutsiya (bir qarashda)

```
P01  Reja/design (kod yo'q)         → "oxirgi chipta" muammosi tug'iladi
P02  OS asoslari (process/kernel)    → ilova qanday ishga tushishini tushunish
P03  Domain + UML, v1 (xotirada)     → double-booking bug'i ataylab qoldiriladi
P04  Refactor + testlar + SOLID      → kodni o'zgartirishga qulay qilish
P05  DDD: bounded context'lar        → qaysi biznes-soha nimaga egalik qiladi
P06  Modular monolith                → kontekstlarni real modul chegaralariga aylantirish
P07  Web + PostgreSQL + OpenAPI      → ilovaga manzil va haqiqiy DB berish
P08  Redis cache + o'lchov           → qidiruvni tezlashtirish (lekin hali noto'g'ri)
P09  Concurrency to'g'riligi         → double-booking'ni 4 xil usulda tuzatish
P10  Bounded async (queue)           → email'ni so'rovdan background'ga olib chiqish
P11  Idempotency + safe retry        → takroriy "Book" bosishni xavfsiz qilish
P12  Read replica + read-your-writes → o'qishni replica'ga yo'naltirish
```

---

## Xulosa: texnologiyalar xaritasi

| # | Amaliyot | Asosiy texnologiya / pattern | Hal qilgan muammo |
|---|----------|------------------------------|-------------------|
| P01 | Baseline | Requirement/quality/rule (design thinking) | Muammolarni aniqlash |
| P02 | OS lab | Kernel, process, fork/exec/wait | Runtime poydevori |
| P03 | UML | 4 UML diagramma, domain model | Dizaynni kod oldidan |
| P04 | Refactor | Unit testlar, SOLID | O'zgartirishga qulaylik |
| P05 | DDD | Bounded context, quality scenarios | Chegaralarni aniqlash |
| P06 | Modular monolith | Import-linter/ArchUnit, ADR | Chegaralarni majburlash |
| P07 | Web+DB | PostgreSQL, Docker, OpenAPI, ORM | Manzil + doimiy DB |
| P08 | Cache | Redis, TTL, cache-aside, invalidation | Tezlik (lekin noto'g'ri) |
| P09 | Concurrency | Lock, isolation, exclusion constraint | Double-booking (to'g'rilik) |
| P10 | Async | Background worker, bounded queue | Latency (javob tezligi) |
| P11 | Idempotency | Idempotency key, backoff, atomic tx | Xavfsiz retry |
| P12 | Replication | Streaming replica, read-your-writes, failover | O'qishni taqsimlash |

**Asosiy g'oya:** har amaliyot bitta sifat atributini (correctness, performance, reliability, scalability) navbat bilan yaxshilaydi va har safar oldingi bosqich ochib bergan aniq muammoni hal qiladi. Bu LO3 ning "tests, experiments and measurements" yondashuvini amalda ko'rsatadi — har yaxshilanish raqam bilan isbotlanadi.

---

## Materiallar qayerda saqlangan

Barcha matn materiallar `asda-materials/P01..P12/` papkalarida:
- `student-explanation.md` — tushuntirish va ishlangan eslatmalar
- `activity-sheet.md` / `student-notes.md` / `presentation-notes.md` — to'liq amaliyot matni (barcha qadamlar, 6 tilda kod)
- `printable-presentation.html` — slaydlarning chop etiladigan versiyasi
- `_manifest.json` — har amaliyot uchun manba URL'lar ro'yxati

**Hali yuklanmagan (binary):** har amaliyotning "Runnable code" ZIP'lari (C#, Python, Java, Go, JavaScript, Dart) va PDF/PPTX presentation'lar. Qaysi tilni xohlasangiz — yuklab beraman.