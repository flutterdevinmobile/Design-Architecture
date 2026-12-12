# P04 - Refactor a reservation design

**Document:** Lesson explanation and worked notes  
**Date:** 2026.10.23 (Fri)  
**Time:** 19:30-20:50 Asia/Tashkent (UTC+05:00), 80 minutes  
**Type:** Practice | **Groups:** 23-313 SW | **Room:** 232  
**Curriculum code:** P04 | **Calendar delivery:** 36 | **LMS status:** COMPLETED
**Calendar flag:** No recorded scheduling flag.  
**Live API recheck:** 2026-11-22T11:24:22.975566+00:00

[Course index](../../README.md) | [Date index](../README.md) | [Master teaching plan](../../../Advanced-Software-Design-and-Architecture-Teaching-Plan.md) | [Teaching plan](Teaching-plan.md) | [Lesson explanation](Lesson-explanation.md)
















<!-- curriculum-revision:start -->
## Current curriculum plan — 18 October 2026

**Readiness:** current planning brief. Consult the current topic guide; newly designed slides, worksheets and starters require preparation. The previous-syllabus material below is reference only.

**Today:** Improve one responsibility or dependency while preserving behavior.

**Coding:** Code refactoring uses a teacher-supplied small starter; a pseudocode refactor is the planned fallback.

**Preparation:** Attend L02 before this practice. Work from the teacher-supplied case and completed example; the first practice in the pair precedes the second in each group's calendar. Keep outputs under the current lesson code.

**Project:** fictional university lab-seat booking. Students request a place; the system must show a clear result and never accept more bookings than capacity. P03/P04 use a separately introduced fictional hotel example.

**Work:** pairs use paper or a document editor; save the named output in their portfolio under this lesson code. Read the completed example before starting.

**80 minutes:** 10 prerequisite briefing; 15 worked example; 40 paired task; 10 review; 5 next steps.

1. Inspect a self-contained before-example mixing booking policy, SQL access and email.
2. Introduce a focused interface or extracted responsibility and explain the SOLID principle it serves.
3. Compare accepted/full/error behavior before and after; write checks and a limitation.

**Produce:** Before/after dependency sketch and behavior checks.

**Completed example:** Starting situation: Reservation code directly calls one email vendor. Action: Replace the vendor dependency with a NotificationPort implemented by an adapter. Visible result: The booking rule remains unchanged when the provider changes. Saved data/evidence: Accepted booking records stay the same; record a test or labelled paper proof.

**Check:** show assumptions, a justified decision and its limitation; distinguish simulated results from executed measurements.

[Current master syllabus](../../../Advanced-Software-Design-and-Architecture-Teaching-Plan.md) · [Revision and source review](../../../docs/Curriculum-revision-2026-10.md)

## Previous-syllabus reference — not the current lesson instructions

The text below was authored for the earlier topic allocation. Do not assign its old activities or prerequisites under the revised title.
<!-- curriculum-revision:end -->

## What this lesson covers

Use barriers/latches or a prepared simulator to make a lost-update schedule reproducible; compare unsynchronized, mutex and atomic-increment variants. Explain what the chosen API guarantees about visibility. **Submit:** failing schedule, repaired code and an invariant explanation. **Extension:** thread-local aggregation. **Success:** correctness is justified independently of a stress run; 'it passed 1,000 times' is supporting evidence, not proof.

Use these notes to understand the mechanism before the class and revise it afterward. Numerical workloads/targets are illustrative unless the student records an actual measurement. The shared case is a university enrollment system that must not accept more seats than capacity.

## T07 - Threads and thread APIs

A process owns resources such as an address space and handles. Threads within it share much of that state but have their own execution contexts, including registers and stacks. Concurrency means work overlaps in time; parallelism means work executes simultaneously. Even one core can interleave threads and expose races. A managed task or future represents work/completion and may run on a pool or wait without owning a dedicated thread.

Thread creation establishes a lifetime and an ownership obligation. Pass arguments whose storage remains valid, define which thread owns shared objects, and join or otherwise arrange completion before destroying needed resources. Thread-local storage isolates per-thread data but does not isolate pointed-to shared objects. Cancellation is cooperative in the course examples: signal a request, unblock waits where supported, finish cleanup and observe completion. Explicit lifetime relationships make errors easier to propagate and prevent background work from silently outliving its owner.

### Worked example

Give worker A and B their own loop variables and a pointer to the same reservation counter. Their stacks differ, but the pointed-to counter is shared. Draw create -> work -> join -> release. If the parent frees the argument before joining, lifetime is wrong even if the counter uses a lock. Compare this with an async request waiting for I/O without continuously occupying a worker thread.

### Full teaching vocabulary and breadth

Contrast concurrency with parallelism and processes with threads; show shared address space and separate stacks/register contexts. Cover create/join, lifetime, return values, argument ownership, thread-local state and controlled task completion. Relate POSIX APIs to Windows threads and managed tasks without treating a task as a dedicated OS thread. **Keywords:** `pthread_create`; `pthread_join`; stack; shared heap; CPU/I/O workload; interleaving; happens-before; cancellation; structured lifetime.

**Self-check:** Will placing a pointer on a thread's stack make the pointed-to object private?

**Answer and reasoning:** No. Pointer storage and referenced-object ownership differ. Both threads can still reference the same shared object.

## T08 - Races, atomicity and building locks

An increment is usually a read, arithmetic operation and write, not a single indivisible action. A critical section groups operations whose interleaving would violate an invariant. A mutex provides exclusive entry and synchronization guarantees defined by its API; all accesses participating in the protocol must obey the same boundary. A data race in C/C++ is undefined behavior, so use an explicit interleaving simulator to teach lost updates rather than treating an unsafe native program's output as a complete model.

Atomic instructions include exchange/test-and-set, compare-and-swap and fetch-and-add. They can implement locks or single-variable protocols, but a single atomic field does not automatically protect a compound invariant. Spin locks consume CPU while waiting; sleeping locks avoid prolonged spinning but involve scheduling/wakeup costs. Ticket locks illustrate ordered admission; LL/SC is another hardware approach. Futex-style mechanisms combine a fast uncontended path with kernel-assisted waiting. Lock-free and wait-free concern progress guarantees, not simply the absence of a mutex keyword.

### Worked example

Counter starts at 0: A reads 0; B reads 0; A writes 1; B writes 1. Expected total is 2, observed model total is 1. Protect the read/change/write as one mutex section, or use an atomic increment for this single counter. If the operation also checks capacity and records an enrollment, enlarge the boundary or redesign the ownership/transaction; fixing only the counter is insufficient.

### Full teaching vocabulary and breadth

Decompose `counter++`; trace a lost update. Explain critical sections, mutex ownership, lock/unlock, correctness/fairness/performance criteria and why unsynchronized loads/stores fail. Survey test-and-set, CAS, LL/SC, fetch-and-add, ticket/spin locks, yield, sleeping queues, Linux futex concepts and Windows wait primitives; explain two-phase spin-then-sleep behavior. Disabling interrupts is a restricted kernel technique, not a normal application lock. **Keywords:** atomic read-modify-write; mutual exclusion; memory visibility; acquire/release; contention; linearization point.

**Self-check:** Why is volatile not a general repair for a compound increment?

**Answer and reasoning:** Visibility and atomic read-modify-write are different guarantees, and language meanings differ. Use the appropriate synchronization operation and specify its memory-order/lifetime contract.

## Applying the concepts in this practice

A reads 0; B reads 0; A writes 1; B writes 1 is an explicit model of a lost update. A correct mutex variant places read, increment and write inside one region. The barrier used to make the broken schedule must be removed or repositioned for the locked variant; otherwise A may wait inside the lock for B, which cannot enter. Atomic increment repairs this counter but not check-capacity-plus-enrollment across two objects.

| Task | Reasoning and action | Expected result/evidence |
|---|---|---|
| Construct a failing history | Start at zero and schedule two reads before either write in the simulator. Predict the final value before running it. | A trace ending at 1 instead of 2, with each read/write labeled. |
| Repair the boundary | Protect the complete increment with one mutex using exception-safe release. Explain which participating reads/writes follow the protocol. | Correct critical-section scope and cleanup; no barrier that requires a blocked peer while holding the lock. |
| Compare a single-variable atomic | Use the runtime atomic-increment API for the counter and record its documented scope. Add a second related field and explain why the single atomic is insufficient. | A distinction between atomic counter updates and a compound reservation invariant. |
| Check lifetime and evidence | Join/observe all workers before inspecting results or releasing shared arguments. Repeat controlled trials and write the correctness argument independently of the runs. | Lifecycle diagram, traces and invariant rationale, with stress results labeled supporting evidence. |

## Review answers and misconceptions

**Do 1,000 successful trials prove no race exists?**

No. They sample schedules; the invariant and synchronization reasoning establish the intended guarantee.

**What does join contribute?**

It establishes completion/lifetime and the synchronization guarantees of the API before the result is used.

## Guided breadth and independent continuation

Compare test-and-set, CAS, LL/SC, ticket locks, spin/yield/sleep, two-phase locks and futex concepts using diagrams. Add a thread-local aggregation example.

## Connecting this lesson to the architecture portfolio

LO2 concurrency model/invariant evidence, later integrated into P3 architecture specification.

Write a short rationale using: requirement/invariant -> mechanism and boundary -> normal/failure example -> evidence -> limitation -> design consequence. Keep actual observations separate from expectations and future test plans. The technical mechanism supports the complete architecture argument in the master syllabus.

## Related sessions and preparation order

- [2026-10-25 15:00 L03 - 23-313 SW + 23-314 SW](../../2026.10.20/18.00-19.20_23-313_23-314_L03_Threads%2C%20atomicity%2C%20locks%20and%20concurrent%20data%20structures/Teaching-plan.md)
- [2026-10-19 19:30 P03 - 23-313 SW](../../2026.10.25/09.30-10.50_23-313_P06_Concurrent%20queue%20and%20locking%20boundaries/Teaching-plan.md)
