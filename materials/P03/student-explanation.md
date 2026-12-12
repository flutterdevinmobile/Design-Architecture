# P03 - Hotel booking domain and UML workshop

**Document:** Lesson explanation and worked notes  
**Date:** 2026.10.19 (Mon)  
**Time:** 19:30-20:50 Asia/Tashkent (UTC+05:00), 80 minutes  
**Type:** Practice | **Groups:** 23-313 SW | **Room:** 232  
**Curriculum code:** P03 | **Calendar delivery:** 43 | **LMS status:** COMPLETED
**Calendar flag:** No recorded scheduling flag.  
**Live API recheck:** 2026-11-22T11:24:22.975566+00:00

[Course index](../../README.md) | [Date index](../../2026.10.19/README.md) | [Master teaching plan](../../../Advanced-Software-Design-and-Architecture-Teaching-Plan.md) | [Teaching plan](Teaching-plan.md) | [Lesson explanation](Lesson-explanation.md)
















<!-- curriculum-revision:start -->
## Current curriculum plan — 18 October 2026

**Readiness:** current planning brief. Consult the current topic guide; newly designed slides, worksheets and starters require preparation. The previous-syllabus material below is reference only.

**Today:** Model a small hotel workflow using classes and a sequence diagram.

**Coding:** No coding required; reason with diagrams, calculations and labelled paper simulations.

**Preparation:** Attend L02 before this practice. Work from the teacher-supplied case and completed example; the first practice in the pair precedes the second in each group's calendar. Keep outputs under the current lesson code.

**Project:** fictional university lab-seat booking. Students request a place; the system must show a clear result and never accept more bookings than capacity. P03/P04 use a separately introduced fictional hotel example.

**Work:** pairs use paper or a document editor; save the named output in their portfolio under this lesson code. Read the completed example before starting.

**80 minutes:** 10 prerequisite briefing; 15 worked example; 40 paired task; 10 review; 5 next steps.

1. Read an original fictional brief: guests search dated room availability, request a reservation and receive its status; payment is simulated.
2. Assign responsibilities to Room, DateRange, Reservation and Notification; draw multiplicities and justify composition versus inheritance.
3. Trace success and no-availability paths; map each relationship to a stated requirement.

**Produce:** A small class diagram, booking sequence and invariant.

**Completed example:** Starting situation: Fictional hotel room R7 is available for 12–14 November; each stay uses a half-open date range. Action: A guest requests that room for the range. Visible result: The reservation is confirmed; an overlapping second request is rejected. Saved data/evidence: Save one accepted reservation; do not derive hotel-specific behavior from a hidden source diagram.

**Check:** show assumptions, a justified decision and its limitation; distinguish simulated results from executed measurements.

[Current master syllabus](../../../Advanced-Software-Design-and-Architecture-Teaching-Plan.md) · [Revision and source review](../../../docs/Curriculum-revision-2026-10.md)

## Previous-syllabus reference — not the current lesson instructions

The text below was authored for the earlier topic allocation. Do not assign its old activities or prerequisites under the revised title.
<!-- curriculum-revision:end -->

## What this lesson covers

Implement or repair a supplied counter/queue; compare coarse-grained and sharded locking, then inspect a linked-list/hash-table design. Test a compound reservation invariant under simultaneous workers. **Submit:** lock-boundary diagram, invariant tests and a small throughput table. **Extension:** approximate counter or lock striping. **Success:** no operation observes a partially updated structure, and measured speed is not used to excuse incorrect results.

Use these notes to understand the mechanism before the class and revise it afterward. Numerical workloads/targets are illustrative unless the student records an actual measurement. The shared case is a university enrollment system that must not accept more seats than capacity.

## T09 - Locked data structures and scalability

A concurrent data structure must preserve its representation invariants across every observable operation. A queue's head, tail, links and size cannot become mutually inconsistent. Coarse-grained locking protects a whole operation with one lock; fine-grained locks may allow overlap but introduce more ordering and lifetime obligations. Sharding works when operations can be separated by ownership or key, with an explicit protocol for cross-shard operations.

Linearizability asks whether each operation can be viewed as taking effect at one point between invocation and response, consistently with real-time order. Thread-safe individual methods do not ensure that check-then-act sequences are atomic. Approximate counters batch local updates to reduce contention but require an error bound and cannot replace a strict seat-capacity invariant without additional coordination. Readers/writers optimize some workloads but fairness and mutation rules matter. Benchmark only correct alternatives, then report throughput, contention and workload assumptions.

### Worked example

Two callers execute Count()<10 followed by Enqueue(). Each method is thread-safe, but both can see 9 and enqueue, reaching 11. Offer TryEnqueueWithinCapacity as one protected operation. Its linearization point is the accepted enqueue under the lock. A sharded statistics counter may be acceptable for dashboards; the exact reservation limit remains a different requirement.

### Full teaching vocabulary and breadth

Protect counters, linked lists, queues and hash tables; reason about invariant scope, coarse/fine-grained locking, sharding, approximate counters and reader/writer synchronization. Demonstrate that a thread-safe collection does not automatically make a multi-step business operation atomic. **Keywords:** lock granularity; compound operation; striping; contention; throughput; false sharing; invariant; linearizability; lock-free versus wait-free (survey).

**Self-check:** Can a thread-safe dictionary alone enforce a multi-key balance transfer?

**Answer and reasoning:** No. The relationship across keys needs its own transaction/lock/ownership protocol; individual safe lookups and writes do not protect the combined invariant.

## Applying the concepts in this practice

At size 9 and capacity 10, two safe Count calls can both return 9 before either safe Enqueue call. The result can be 11. Combining the predicate and insertion gives one accepted operation, then the next sees full. A fine-grained linked-list design also needs consistent lock order and node lifetime; smaller locks are not automatically safer or faster.

| Task | Reasoning and action | Expected result/evidence |
|---|---|---|
| State the invariants | Write queue head/tail/size relationships and 0<=size<=capacity. Identify the complete accepted-enqueue operation. | Explicit invariants and a linearization point, not just a list of methods. |
| Repair compound behavior | Replace Count-then-Enqueue with a single TryEnqueueWithinCapacity operation protected by one protocol. Test two simultaneous callers when one slot remains. | Exactly one accepted insertion and a valid representation at observable boundaries. |
| Compare boundaries | Inspect coarse and per-bucket/hash sharding diagrams; explain how cross-bucket operations and node lifetime would work. Measure only correct provided variants. | Boundary diagram and throughput table with workload/key distribution. |
| Choose exact versus approximate | Compare a sharded/approximate statistics counter with strict reservation capacity. Write a locking ADR and describe failure cleanup. | Approximation allowed only for a stated tolerant metric; exact business admission remains protected. |

## Review answers and misconceptions

**What does linearization point mean here?**

The protected acceptance/insertion can be treated as the instant the operation takes effect.

**Why not benchmark the broken queue?**

Fast invalid behavior is not a viable alternative to a correctness requirement.

## Guided breadth and independent continuation

Complete concurrent counter/list/queue/hash-table design cards and a lock-striping or reader/writer comparison. Survey lock-free/wait-free progress without claiming implementation mastery.

## Connecting this lesson to the architecture portfolio

LO2 concurrency model/invariant evidence, later integrated into P3 architecture specification.

Write a short rationale using: requirement/invariant -> mechanism and boundary -> normal/failure example -> evidence -> limitation -> design consequence. Keep actual observations separate from expectations and future test plans. The technical mechanism supports the complete architecture argument in the master syllabus.

## Related sessions and preparation order

- [2026-10-25 15:00 L03 - 23-313 SW + 23-314 SW](../../2026.10.20/18.00-19.20_23-313_23-314_L03_Threads%2C%20atomicity%2C%20locks%20and%20concurrent%20data%20structures/Teaching-plan.md)
- [2026-10-23 19:30 P04 - 23-313 SW](../../2026.10.23/16.30-17.50_23-313_P05_Reproduce%20and%20repair%20a%20race/Teaching-plan.md)
