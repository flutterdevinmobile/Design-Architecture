# P01 - Course introduction workshop and project baseline

**Document:** Lesson explanation and worked notes  
**Date:** 2026.10.09 (Fri)  
**Time:** 16:30-17:50 Asia/Tashkent (UTC+05:00), 80 minutes  
**Type:** Practice | **Groups:** 23-313 SW | **Room:** 229  
**Curriculum code:** P01 | **Calendar delivery:** 4 | **LMS status:** COMPLETED  
**Calendar flag:** No recorded scheduling flag.  
**Live API recheck:** 2026-10-13T03:34:19.975527+00:00

[Course index](../../README.md) | [Date index](../README.md) | [Master teaching plan](../../../Advanced-Software-Design-and-Architecture-Teaching-Plan.md) | [Teaching plan](Teaching-plan.md) | [Lesson explanation](Lesson-explanation.md)

## Student explanation and activities

Explore the course questions, investigate a fictional ticket app and work with a partner to write and review a clear project plan. No coding today.

### 1. P01 — Course introduction and our ticket-booking project

Fictional classroom project: organiser Claire currently receives concert requests through messages. She needs an app that keeps an accurate confirmed-booking list and tells each customer what happened.

- The proposed app lets a customer see availability, request one ticket and check a saved result later.
- Claire needs an accurate list; Alex and Emma need an honest answer about whether they have a ticket.
- Our first version has 20 unnumbered tickets per concert, one ticket per customer and no payment.
- Today you and a partner will write and review a small plan; no code, installation or real concert data is involved.
- Your outputs are a shared project baseline, one peer-review improvement and an individual reflection.
**Choose and explain:**

- Two people get the last ticket
- I click twice and get two bookings
- The screen shows an error, but my booking exists


**Explanation:** Alex and Emma both want the final ticket. We will use their fictional story to connect a person’s problem, the app’s visible message and the saved booking record. The examples are classroom assumptions, not a real ticket service.

#### Follow the example

Start: Friday’s fictional concert has 20 tickets; 19 are booked.

Action: Alex and Emma both click Book while their requests overlap.

Result: The app should confirm one new booking and show Sold out to the other customer. The final count is 20.

#### Remember

A click asks for a booking. The saved result tells you whether you have one.

#### What you will produce today

With a partner, create a readable fictional ticket-app baseline: people and scope, three actions, two rules, three quality concerns, a sketch and shared terms. Another pair reviews one requirement. Each person then keeps agreed answers in their own approved account and writes an individual reflection.


**Your turn:** Which result would worry you most? Choose one and explain why.


### 2. Welcome: work like a designer today

Welcome to Advanced Software Design and Architecture at PDP University.

- Start with a person, their action and the result they need.
- Separate what appears on screen from what the app saves.
- Use a partner to test whether a sentence is clear enough to retell.
- “I do not know yet” is a useful starting point when you record the question and who can answer it.

**Explanation:** You do not need to know every technical word today. A software designer makes decisions understandable before writing code: who needs the system, what it promises and how someone could check that promise.

#### Follow the example

Start: You use an app every day.

Action: Tell a partner what you depend on it to do.

Result: You have named a real need, such as remembering an order or showing a saved ticket.

#### Remember

Start with the person and the result they need. You can learn the technical words as you go.


**Your turn:** Tell a partner your name and one app you use often. What must that app get right?


### 3. Today’s subject: design and architecture choices

Software design decides how a feature behaves. Architecture decides the larger parts, their responsibilities and how they communicate.

- A design rule can say: confirmed bookings never exceed a concert’s capacity.
- A design example says what Alex sees and what is saved after one action.
- An architecture choice can separate Booking, Storage and Notification responsibilities.
- Later lessons connect those choices to operating systems, databases, distributed messages, security, operation and sustainability.
- Today we practise the first step: make the required behaviour clear enough to review.

**Explanation:** A booking app can look polished and still save 21 bookings for 20 tickets. This subject looks beyond a screen at requests, saved records, messages, failures and the evidence behind a design choice.

#### Follow the example

Start: An attractive app has 20 tickets and 19 bookings.

Action: Two overlapping requests both get Confirmed.

Result: If both bookings are saved, the total becomes 21 and the app breaks its promise.

#### Remember

Design and architecture help us explain the work behind a screen, including rules and failures.

#### Use the distinction

A design decision states the required behaviour, such as the capacity rule. An architecture decision allocates jobs, such as Booking deciding capacity while Notification reports the result. Today you state the behaviour before choosing the technical mechanism.


**Your turn:** If an app confirms 21 bookings for 20 tickets, what has gone wrong?


### 4. Why plan design when AI can generate code?

AI agents can generate and revise code; productivity still depends on the task and the checking work. They do not remove the need to agree what a system must do, inspect assumptions and check the result. Evidence checked: 11 October 2026.

- METR’s February 2026 update reports uncertain productivity evidence in specified conditions; it is not a verdict on every student, agent or project.
- METR’s May 2026 survey of 349 technical workers reports median self-estimated value gains of 1.4–2×; these are self-reports from a convenience sample, not a measured gain for everyone.
- Forum accounts used in L01 disagree: some developers report useful agent-built work; others report hard-to-understand changes and costly review.
- For today, AI may help draft wording if your lecturer permits it. You still need to name Claire’s rule, check the saved outcome and explain the choice.
- A green Confirmed button cannot create another ticket; the booking rule and saved record decide whether the promise is true.
- This is a teaching choice, not a job guarantee or a claim that AI cannot design, test or review software.
**Tiny break: snack debate**

Relax your shoulders and look away from the screen for a moment.

I opened the fridge for inspiration.

Found cheese. Close enough.

Your imaginary break snack? Pick one if you like.

- Something sweet
- Something salty
- Tea and a quiet minute

No right answer. Nothing to submit.


**Explanation:** Use evidence honestly: a survey reports views, a study has conditions and limits, and a forum post is one person’s experience. Our practical purpose is to practise specifying a result, evaluating a proposal and checking it against a concrete example.

#### Follow the example

Start: Alex sees Confirmed on his phone.

Action: He opens My bookings after restarting the app.

Result: He should find the same booking, reference and concert. A green banner alone is not the lasting record.

#### Remember

Check both the visible message and what was saved.

#### Reading AI-agent claims honestly

Evidence checked 11 October 2026: an AI agent can propose, generate or revise code, while a study, survey and forum account answer different questions about its effect. METR’s May survey reports self-estimated value from a convenience sample; its February update discusses an uncertain measured estimate in another setting. Neither predicts every student’s productivity or future role. For this workshop, use any permitted AI output as a proposal: check whether it names Claire’s rule, visible result and saved-data result.





### 5. Today, plan a simple ticket-booking app

Fictional brief: a small concert organiser wants customers to reserve tickets online instead of asking through messages.

- Work with one partner; no coding or installation today. Use paper, a shared document, or the Download project baseline ZIP.
- Before writing: download the ZIP, extract it and open Scope.md, Requirements.md and Worked-example.md in a text editor; or open Show worksheet & agenda.
- Classroom rules: 20 tickets per concert, no numbered seats, one ticket per customer and no payment in this first version.
- Write people and scope; three customer actions; two booking rules; three quality concerns; a context sketch; five business terms; questions and team roles.
- Keep one shared plan for review, but each person copies agreed answers into their own approved account and writes their own reflection.
- Later lessons implement and test software; today’s finished outputs are a readable baseline and review note.
**A finished example: sold out:**

- Start: Friday has 20 confirmed bookings for 20 tickets.
- Action: Alex selects Friday’s concert and clicks Book.
- Result: He sees “Sold out”. No new booking is saved; the total stays at 20.


**Explanation:** Use the completed sold-out example below before you write. The starter folder contains prompts, not a running application. Payment, cancellation and waiting-list features remain questions for Claire until a policy is agreed.

#### Follow the example

Start: A concert organiser receives ticket requests through messages and cannot easily keep an accurate list.

Action: You and a partner plan a small app for availability, booking and checking status.

Result: Your plan contains three actions, two rules, three quality concerns, a sketch, five terms, unanswered questions and contributions. Each person writes a reflection.

#### Remember

Use paper, a document or the online worksheet. For starter files, download and extract the project baseline ZIP. Today is writing and review; coding comes later.

#### Prepare before the first activity

Choose paper, a shared document or the worksheet. If using the ZIP, extract it and read Worked-example.md before editing Scope.md and Requirements.md. Keep a shared copy for partner review; each person copies agreed answers to their own approved account and writes their own reflection.


**Your turn:** All 20 tickets are booked. Alex clicks Book. What should happen?


### 6. Booking, saving and email have different jobs

A module is a part of an app with a clear job.

- Booking decides whether a customer can reserve a ticket.
- Storage keeps the booking so it can be found later.
- Email sends a message about the saved booking.
**Alex reserves a ticket:**

- Start: Friday has a ticket available.
- Action: Alex clicks Book.
- Result: B42 is saved and shown as Confirmed. The app then tries to email its details.

**Game: You are the app manager**

A customer wants to book a concert ticket. Help the app decide what to do.

Choose an answer, see what happens and compare with a partner. You can try again; this is practice.

1. There is one ticket left. A customer clicks Book. Which part of the app should check if they can book it?
   - Booking: checks and reserves tickets
   - Email: sends messages to customers
   - The button colour

2. Your ticket is booked and saved, but email cannot be sent right now. Which message tells you what happened?
   - “Your booking has been cancelled.”
   - “Your ticket is booked. We have not sent the email yet.”

**Compare with a partner:** Explain to a partner why a customer can have a booked ticket even if no email arrives.


**Explanation:** These modules can live in one application. They do not need separate computers. Giving each part a job helps us explain what happens if one part fails.

#### Follow the example

Start: Friday has one ticket available.

Action: Alex clicks Book; the app checks the rule, saves B42 and tries to send email.

Result: Alex can find B42 even if the email fails.

#### Remember

Booking, Storage and Notification are modules with different jobs. They can all be in one app.

**Module:** A part of an application with a clear responsibility.

**Your turn:** Which part decides whether Alex gets the last ticket?


### 7. 45 lessons: four outcomes, plus OS foundations

The course contains 15 lectures and 30 practices. The next nine pages group the existing topics by the question they help answer.

- LO1 compares architecture styles and quality trade-offs.
- LO2 designs a high-level architecture for a scenario, including patterns, concurrency and data decisions.
- LO3 improves resilience, scalability, operability and sustainability with tests, experiments and measurements.
- LO4 evaluates emerging trends and future evolution with organisational, legal and environmental factors.
- P02 and L02 provide the operating-system and runtime foundation: the kernel, processes, memory and I/O support the four outcomes; they are not a fifth Pearson outcome.
- P01 creates initial planning evidence for later project work; today’s discussion, worksheet answers and games are practice, not a Unit grade.

**Explanation:** L means lecture and P means practice. The nine topic groups are a map, not a promise about your calendar order. Use your group calendar for dates and use a topic title to find the question it can help you investigate.

#### Follow the example

Start: You want to understand the last-ticket problem.

Action: Find P11 on the course map and read its plain description.

Result: You can connect competing reservations to that question without already knowing the techniques.

#### Remember

Use the map to find questions. Use your group calendar for dates and lesson order.

#### How P01 fits

This workshop creates initial planning evidence that later practices can revise and test. A discussion answer, game choice or worksheet line today is practice, not a Unit grade. The OS foundation supports the four outcomes by helping you explain what running programs and overlapping work do.


**Your turn:** Which opening problem would you like to learn how to solve?


### 8. From a requirement to a running request

Start with the booking problem, then trace the request through the runtime and its first design decisions. This opening group includes the current L01/P01 orientation and OS foundations.

- L01: Course introduction: the subject, learning roadmap and expectations. Ticket-app link: Understand the subject, its project and the evidence you will produce.
- P01: Course introduction workshop and project baseline. Ticket-app link: Turn a booking problem into a clear project baseline.
- P02: OS introduction, kernels and process lifecycle. Ticket-app link: Observe how a program runs under an operating system.
- L02: Runtime foundations for software architects. Ticket-app link: Explain how a running application uses processes, memory, CPU time and I/O.
- P03: Requirements and measurable quality scenarios. Ticket-app link: Write requirements that make architectural choices testable.

**Explanation:** Read the five topic descriptions as questions, not as a list to memorise. For example, choose one topic and say which part of Claire’s ticket problem it could investigate. The lesson glossary explains unfamiliar words; today’s baseline does not need technical solutions.

#### Follow the example

Start: A booking request is waiting to run.

Action: The computer gives the app processing time and working memory.

Result: The app can calculate a result; saving that result is a separate step.

#### Remember

P02 and the early lessons explore how programs run. Temporary working data and saved records are different.


**Your turn:** Choose one L01–P03 topic. Which ticket-app question could it help you investigate later?


### 9. Model business responsibilities and boundaries

Make rules, relationships and module boundaries clear before choosing how the system is deployed. These five later topics connect to different parts of the fictional ticket app.

- P04: Architecture alternatives, C4 and an ATAM mini-review. Ticket-app link: Compare two architectures against the same quality goals.
- L03: Object-oriented design, UML and SOLID. Ticket-app link: Turn requirements into responsibilities, collaborations and maintainable code boundaries.
- P05: Hotel booking domain and UML workshop. Ticket-app link: Model a small hotel workflow using classes and a sequence diagram.
- P06: Refactor a reservation design. Ticket-app link: Improve one responsibility or dependency while preserving behavior.
- L04: DDD, architectural styles and the modular monolith. Ticket-app link: Give business capabilities clear boundaries and compare architectural alternatives.

**Explanation:** Read the five topic descriptions as questions, not as a list to memorise. For example, choose one topic and say which part of Claire’s ticket problem it could investigate. The lesson glossary explains unfamiliar words; today’s baseline does not need technical solutions.

#### Follow the example

Start: Alex and Emma each read 19 bookings for 20 tickets.

Action: They both try to save before noticing the other request.

Result: Without coordination, both may confirm the last ticket.

#### Remember

Later lessons explore races, threads and ways to protect shared data.


**Your turn:** Choose one P04–L04 topic. Which ticket-app question could it help you investigate later?


### 10. Design for capacity and correct overlapping work

Turn workload assumptions into APIs and keep the last-seat rule true under concurrent requests. These five later topics connect to different parts of the fictional ticket app.

- P07: Enrollment domain and context boundaries. Ticket-app link: Name business concepts and decide which boundary owns each rule.
- P08: Modular-monolith architecture review. Ticket-app link: Check whether module boundaries can be enforced.
- L05: System design: capacity, APIs, caching and scaling. Ticket-app link: Build and improve a system design using workload estimates and explicit constraints.
- P09: Capacity and API design studio. Ticket-app link: Estimate workload and describe a coherent request path.
- P10: Cache and scale experiment. Ticket-app link: Measure or simulate the benefit and correctness cost of caching.
**Thirty-second doodle break**

Take a short breather. On scrap paper, draw a cat using just five lines. Or imagine one.

My cat drawing looks like a potato.

A potato with confidence.

Show your partner if you want. No judging, no submitting, no perfect cats required.



No right answer. Nothing to submit.

**Game: The cafeteria queue challenge**

Think about a busy cafeteria. Can the kitchen keep up with the orders?

Choose an answer, see what happens and compare with a partner. You can try again; this is practice.

1. Every minute, 5 new orders arrive, but the kitchen can make only 2 meals. What happens to the number of orders still waiting?
   - There are 3 more waiting orders each minute
   - Nobody waits because the kitchen is working
   - They disappear if we rename the kitchen “cloud”

2. Cook A holds the pan and waits for the spoon. Cook B holds the spoon and waits for the pan. Neither lets go. What happens?
   - They finish if they wait long enough
   - Neither can continue until one gives up a tool

**Compare with a partner:** Explain why adding a third hungry customer does not help the two stuck cooks.


**Explanation:** Read the five topic descriptions as questions, not as a list to memorise. For example, choose one topic and say which part of Claire’s ticket problem it could investigate. The lesson glossary explains unfamiliar words; today’s baseline does not need technical solutions.

#### Follow the example

Start: Five orders arrive each minute; a fictional kitchen finishes two.

Action: The kitchen keeps accepting orders at that rate.

Result: The waiting queue grows by three orders per minute.

#### Remember

Software also needs to handle waiting work and avoid getting stuck. This kitchen is a simplified analogy.


**Your turn:** Choose one P07–P10 topic. Which ticket-app question could it help you investigate later?


### 11. Protect data and reason about distributed failure

Choose database coordination, retries and consistency promises that match the user-visible result. These five later topics connect to different parts of the fictional ticket app.

- L06: Application concurrency and database correctness. Ticket-app link: Keep business rules correct while controlling overlapping work and resource use.
- P11: Protect the last seat. Ticket-app link: Repair a conflicting database update without overselling capacity.
- P12: Bounded async processing. Ticket-app link: Prevent overload and explain cancellation and concurrency ownership.
- L07: Distributed systems: failure, replication and consistency. Ticket-app link: Reason about delayed requests, failed machines and disagreeing data copies.
- P13: Request failure and safe retry. Ticket-app link: Handle an uncertain reply without repeating the business action.

**Explanation:** Read the five topic descriptions as questions, not as a list to memorise. For example, choose one topic and say which part of Claire’s ticket problem it could investigate. The lesson glossary explains unfamiliar words; today’s baseline does not need technical solutions.

#### Follow the example

Start: Friday has 19 bookings for 20 tickets.

Action: Two requests compete to change the saved count.

Result: A correct result has one new booking and a total of 20.

#### Remember

Later database lessons compare ways to preserve rules while several requests run.


**Your turn:** Choose one L06–P13 topic. Which ticket-app question could it help you investigate later?


### 12. Set service and communication boundaries

Choose when to split services and how messages behave when delivery or a dependency fails. These five later topics connect to different parts of the fictional ticket app.

- P14: Replica consistency laboratory. Ticket-app link: Explain stale reads and choose a conflict/version policy.
- L08: Microservices architecture and service boundaries. Ticket-app link: Decide when separate services help and what their boundaries must own.
- P15: Service-boundary design studio. Ticket-app link: Decide whether independent services solve a real requirement.
- P16: Extract one service on paper or from a starter. Ticket-app link: Plan an incremental extraction with a clear contract and recovery path.
- L09: Message brokers and event-driven communication. Ticket-app link: Choose queues, publish/subscribe or retained logs for a concrete communication need.

**Explanation:** Read the five topic descriptions as questions, not as a list to memorise. For example, choose one topic and say which part of Claire’s ticket problem it could investigate. The lesson glossary explains unfamiliar words; today’s baseline does not need technical solutions.

#### Follow the example

Start: B42 is saved, but the email service is temporarily unavailable.

Action: The app records the pending email and tries delivery again later.

Result: The same booking remains confirmed; only the email needs another attempt.

#### Remember

A missing or repeated message should not create another booking.


**Your turn:** Choose one P14–L09 topic. Which ticket-app question could it help you investigate later?


### 13. Build reliable message-driven workflows

Use queues, logs, sagas and an outbox to recover a business workflow without duplicating its effect. These five later topics connect to different parts of the fictional ticket app.

- P17: Reliable queue lab. Ticket-app link: Observe acknowledgement, redelivery and poison-message recovery.
- P18: Kafka log and consumer-group lab. Ticket-app link: Explain partitions, independent consumers and replay.
- L10: Reliable workflows: sagas, outbox and resilience. Ticket-app link: Coordinate multi-step business work and recover from partial failure.
- P19: Reservation saga and transactional outbox. Ticket-app link: Record business changes and outgoing events reliably.
- P20: Resilience failure laboratory. Ticket-app link: Contain failures without amplifying load or losing workflow state.

**Explanation:** Read the five topic descriptions as questions, not as a list to memorise. For example, choose one topic and say which part of Claire’s ticket problem it could investigate. The lesson glossary explains unfamiliar words; today’s baseline does not need technical solutions.

#### Follow the example

Start: A small team is building the first version.

Action: It gives Booking, Storage and Notification clear jobs inside one app.

Result: The team can explain who makes a decision and who reports it.

#### Remember

Compare designs against a need, their benefits and their costs.


**Your turn:** Choose one P17–P20 topic. Which ticket-app question could it help you investigate later?


### 14. Evolve read models, security and releases

Specify contracts, protect trust boundaries and change live systems without breaking older users. These five later topics connect to different parts of the fictional ticket app.

- L11: Event-driven architecture, CQRS, event sourcing and data ownership. Ticket-app link: Choose read/write models, event history and storage with explicit consistency contracts.
- P21: CQRS projection and versioned messages. Ticket-app link: Observe projection lag and evolve a message compatibly.
- P22: Event store and data-product comparison. Ticket-app link: Rebuild state and justify data choices for bounded contexts.
- L12: High-level specification, security, deployment and migration. Ticket-app link: Describe a secure, implementable system and a compatible way to change it.
- P23: Architecture specification and threat-model review. Ticket-app link: Join the design into a reviewable specification with demonstrated mitigations.

**Explanation:** Read the five topic descriptions as questions, not as a list to memorise. For example, choose one topic and say which part of Claire’s ticket problem it could investigate. The lesson glossary explains unfamiliar words; today’s baseline does not need technical solutions.

#### Follow the example

Start: The booking app has just confirmed B42.

Action: It tells another part of the app that the booking was confirmed.

Result: That part can prepare a confirmation message without making a new booking.

#### Remember

Later lessons compare ways to announce changes, read data and keep history.


**Your turn:** Choose one L11–P23 topic. Which ticket-app question could it help you investigate later?


### 15. Measure and improve a live architecture

Use telemetry, controlled tests and environmental evidence to make responsible operating decisions. These five later topics connect to different parts of the fictional ticket app.

- P24: Compatible release and migration rehearsal. Ticket-app link: Change a contract while old clients and data still work.
- L13: Observability, performance, chaos and sustainability. Ticket-app link: Use measurements to improve reliability, performance and environmental impact.
- P25: Telemetry, load and controlled failure. Ticket-app link: Use telemetry and bounded failure to assess the design.
- P26: Carbon, capacity and optimization report. Ticket-app link: Compare performance and environmental cost with reproducible assumptions.
- L14: Evolutionary architecture, emerging trends and responsibility. Ticket-app link: Evaluate future changes against evidence, organizational needs and responsibility.
**Pause: too many tabs**

Rest your eyes. Look at something across the room, then take one slow breath.

I had one browser tab open.

Then I blinked. Now there are twelve.

Tell a partner: are you a one-tab person or an “I might need this later” person?

- One tab. Peace.
- I might need all twelve.

No right answer. Nothing to submit.


**Explanation:** Read the five topic descriptions as questions, not as a list to memorise. For example, choose one topic and say which part of Claire’s ticket problem it could investigate. The lesson glossary explains unfamiliar words; today’s baseline does not need technical solutions.

#### Follow the example

Start: Alex’s B42 booking exists before an update.

Action: A new app version starts handling requests.

Result: Alex should still find the correct B42 details.

#### Remember

Changing a running app needs checks for existing users and data.





### 16. Govern change and defend the design

Connect architecture decisions to evidence, ownership, critique and a conditional roadmap. These five later topics connect to different parts of the fictional ticket app.

- P27: Fitness functions and team-boundary review. Ticket-app link: Keep architectural goals visible as the system evolves.
- P28: Emerging-trend investigation and responsibility clinic. Ticket-app link: Recommend a trend using evidence about benefits and consequences.
- L15: Integrated evaluation, strategic roadmap and final defense. Ticket-app link: Defend a complete architecture using evidence and a realistic evolution plan.
- P29: Portfolio completion and peer architecture review. Ticket-app link: Connect every major design claim to evidence and resolve critique.
- P30: Demonstration, individual defense and roadmap submission. Ticket-app link: Explain your own design decisions and defend the next steps.
**Game: Buzzword or useful reason?**

A team tells you about its app. Which reasons make sense, and which need more evidence?

Choose an answer, see what happens and compare with a partner. You can try again; this is practice.

1. A team wants to run booking and email as separate programs. Which reason is worth looking into?
   - “Our diagram will need more arrows.”
   - “We need to update email without updating booking. Let’s check how much extra work that creates.”
   - “Everyone on the internet does it.”

2. A team says, “Our new version is faster.” How could they show that?
   - A bigger font on the word FAST
   - Time both versions doing the same work

**Compare with a partner:** Choose a course topic that could help the team answer one of these questions.


**Explanation:** Read the five topic descriptions as questions, not as a list to memorise. For example, choose one topic and say which part of Claire’s ticket problem it could investigate. The lesson glossary explains unfamiliar words; today’s baseline does not need technical solutions.

#### Follow the example

Start: A team says its new version is faster.

Action: It times both versions doing the same work and records the conditions.

Result: It has evidence for that comparison and can explain what it has not checked.

#### Remember

A reasoned choice is stronger when someone else can examine its evidence.


**Your turn:** Choose one P27–P30 topic. Which ticket-app question could it help you investigate later?


### 17. What does a confirmed ticket promise?

Alex wants to attend Friday’s concert. A confirmation should mean he has a place.

- Save the customer, concert, booking reference and status.
- Alex can reopen My bookings and find the same booking.
- The organiser can see an accurate confirmed list.
**A booking you can find again:**

- Start: Alex has no booking for Friday.
- Action: He books, closes the app and opens My bookings.
- Result: B42 is still Confirmed for Friday. Reopening the app creates no extra booking.


**Explanation:** The booking record is the lasting result. Email and a green banner are messages about it. Confirmed means a saved booking giving one person entry to that concert.

#### Follow the example

Start: Alex has no booking for Friday.

Action: He clicks Book and later reopens My bookings.

Result: B42 is saved as Confirmed for Friday. Reopening the list creates no booking.

#### Remember

For our brief, Confirmed means a saved booking giving entry. It does not mean an email arrived.


**Your turn:** What should Alex find if he closes the app and comes back?


### 18. What happens after you click Book?

A request is a message asking a program to do something.

- The browser sends “Book a ticket for Friday” over the network.
- The server checks the request and saves the booking in a database.
- The server sends a response, and the browser shows the result.

**Explanation:** The server handles the request. The network carries messages. The database stores records. Closing the browser should not erase a saved booking.

#### Follow the example

Start: Alex selects Friday in his browser.

Action: The browser sends a request; the server checks and saves it, then sends a response.

Result: The browser can display the result while the database keeps the lasting record.

#### Remember

Follow the request, decision, saved record and response as separate steps.

**Request:** A message asking a program to do work.

**Server:** A program that handles requests; the computer running it is also often called a server.

**Network:** Connections that let devices exchange messages.

**Database:** An organised store of data that programs can read and change.

**Your turn:** Where should Alex’s booking be remembered after he closes the browser?


### 19. Two customers want the last ticket

Friday has 20 tickets and 19 confirmed bookings.

- Alex clicks Book.
- Emma clicks Book before Alex’s request finishes.
- Only one new booking can fit.
**Choose and explain:**

- Both
- One
- Neither, because they overlap


**Explanation:** The requests overlap: one starts while the other is still being handled. Both people can make a valid request, but only one can be confirmed.

#### Follow the example

Start: Friday has 20 tickets and 19 confirmed bookings.

Action: Alex clicks Book; Emma clicks before his request finishes.

Result: One can be confirmed. The other needs Sold out. The saved total cannot exceed 20.

#### Remember

Requests can overlap without both succeeding or both failing.


**Your turn:** How many requests can be confirmed?


### 20. An earlier check can become out of date

Predict the result, then follow a deliberately broken booking app.

- Alex sees 19 bookings.
- Emma also sees 19 before Alex saves.
- Both try to save using that earlier count.
**Game: The last-ticket showdown**

There are 20 tickets and 19 bookings. Alex and Emma both want the last ticket. Predict what the broken app will do, then watch the requests.

Choose an answer, see what happens and compare with a partner. You can try again; this is practice.

**One ticket. Two requests.**

Both requests see 19 bookings before either saves. Choose your prediction, then use Next step to follow the example. Compare it with the version that checks and reserves the ticket together.



On paper, mark your choice or prediction. Use the interactive presentation to run the experiment.

**Optional follow-up questions:**

1. Emma checked before Alex saved his booking. What must the app prevent?
   - Emma using the old count to accept another booking
   - Emma seeing a clear sold-out message

**Compare with a partner:** Point to the step where the broken app goes wrong. Explain how the other version keeps the total at 20.


**Explanation:** Choose a prediction, then use Next step in the game. This is a simplified classroom model, not a live database test. Compare it with a model that coordinates checking and reserving.

#### Follow the example

Start: Alex and Emma each see the old count of 19.

Action: Alex saves number 20; Emma still saves using her earlier check.

Result: The broken classroom model reaches 21 bookings.

#### Remember

An earlier check is not a reservation. This simulation is not a test of a real database.


**Your turn:** After Alex saves booking number 20, what happens if Emma still saves?

### Last-ticket sequence

Initial state: 19 confirmed bookings for 20 tickets.

1. Alex and Emma both click Book. Their requests arrive before either saves.
2. Alex reads 19 confirmed bookings. He sees one available ticket.
3. Before Alex saves, Emma also reads 19. She sees the same available ticket.
4. Alex saves his booking. There are now 20 confirmed bookings. Predict the next count.
5. Emma saves based on her earlier check. There are now 21 bookings for 20 tickets.

This simplified model checks availability and saves later. Nothing stops both customers from booking the same last ticket. It does not describe every database.

### Required coordinated behavior

1. Alex and Emma both click Book. Each needs a clear result.
2. Alex’s check and confirmation are coordinated. Emma cannot confirm using the same available ticket.
3. Alex’s booking is confirmed and saved. There are now 20 bookings.
4. Emma checks the current count of 20. She receives “Sold out”; no new booking is saved.

This model coordinates checking and confirmation so only one customer gets the last ticket. Later lessons compare ways to do this; adding threads or a transaction alone does not guarantee the rule.

### 21. Keep the ticket limit true after every booking

An invariant is a rule that must stay true when data changes.

- Confirm one request and save its booking.
- Show Sold out to the other customer.
- Keep confirmed bookings at or below the concert’s capacity.

**Explanation:** Capacity means the maximum tickets for one concert. If another concert has 30 tickets, the rule still applies: bookings must not exceed capacity.

#### Follow the example

Start: Friday has one ticket left.

Action: The app coordinates two competing booking requests.

Result: One gets Confirmed, one gets Sold out and the total is 20.

#### Remember

The capacity invariant applies to saved data as well as the screen.

**Invariant:** A rule that must remain true when the system accepts a change.

**Your turn:** What is wrong with showing 20 bookings but saving 21?


### 22. Two clicks should still mean one booking

Alex clicks Book twice because the app is slow.

- Our classroom rule is one ticket per customer per concert.
- The second request should return the existing booking.
- Disabling the button helps, but repeated requests can still reach the server.
**Choose and explain:**

- Two bookings
- One booking


**Explanation:** A repeat can come from another tab, a refresh or a retry. The rule must protect saved data. A real service may allow several tickets per customer; we use a simpler policy today.

#### Follow the example

Start: Alex has no booking for Friday; tickets are available.

Action: He clicks Book twice for that concert.

Result: The app should save B42 once and return it for the repeated request.

#### Remember

Our one-ticket policy is a classroom assumption. A future multi-ticket feature would need different rules.


**Your turn:** What should Alex find after two clicks?


### 23. No reply does not mean no booking

The app saves B42, but its reply never reaches Alex’s phone.

- Alex sees “We could not get a result”.
- The booking may still exist.
- My bookings should let him check before making another booking.
**Choose and explain:**

- Assume it failed and book again
- Check My bookings
- Assume he has a ticket


**Explanation:** A timeout means the caller stopped waiting for a reply. It does not tell us whether the server finished. An honest message gives Alex a next step instead of guessing.

#### Follow the example

Start: Alex sends a booking request.

Action: The server saves B42, but the reply does not reach his phone before it stops waiting.

Result: The phone shows a timeout while B42 still exists. My bookings can resolve the uncertainty.

#### Remember

A timeout tells you that no reply arrived in time. It does not prove success or failure.


**Your turn:** What should Alex do next?


### 24. A missing email does not erase a ticket

B42 is confirmed, but the email could not be sent.

- Keep the confirmed booking.
- Show “Booking confirmed. Email pending”.
- Try sending the email again for B42.
**One booking, delayed email:**

- Start: B42 is Confirmed; the email service is unavailable.
- Action: Alex opens My bookings.
- Result: He sees B42 and “Email pending”. The booking stays saved; only email delivery is retried.

**Game: The impatient clicker**

The reply is slow. Alex clicks Book again. Try the same repeated clicks in two fictional apps, then help Alex find his booking.

Choose an answer, see what happens and compare with a partner. You can try again; this is practice.

**How many bookings can one finger make?**

You are Alex, booking the same concert each time. Tap Book at least twice. Predict how many bookings Alex should have, then reveal what each app saved. This classroom example starts with no bookings for Alex and enough available tickets.



On paper, write a number from 2 to 8 to represent your clicks and predict how many bookings each app saves. Use the interactive presentation to run the experiment.

**Optional follow-up questions:**

1. Alex clicks Book, but the app stops waiting for a reply. You do not know if his booking was saved. What should you tell him?
   - “It definitely failed. Make another booking.”
   - “Let’s check whether your booking was saved.”
   - “It definitely succeeded.”

2. You find Alex’s saved booking, B42. His ticket is confirmed, but the email was not sent. What should the app try again?
   - Send the email for booking B42
   - Make another booking to send a new email

3. Alex asks, “I have no email. Does that mean I have no ticket?” What should you say?
   - “Yes. No email means no ticket.”
   - “Your booking is saved, so you have a ticket. The email is just a message about it.”

**Compare with a partner:** Explain why five clicks should still leave Alex with one booking. How could he check his place if the email never arrives?


**Explanation:** For this exercise, email delivery is not required for confirmation. Booking and email have separate statuses. Trying email again should not create a second ticket.

#### Follow the example

Start: B42 is saved as Confirmed.

Action: Email delivery fails and Alex opens his booking.

Result: He sees Confirmed and Email pending. Retrying email keeps B42 unchanged.

#### Remember

In our brief, a failed email does not cancel a ticket.


**Your turn:** Which step needs another attempt?


### 25. Start with what you already know

Work alone first. Write in the Diagnostic worksheet fields or your own notes; “not sure yet” is a useful answer when it names what you will learn.

- Write in Programming: one function you know and its job, for example “checkCapacity returns whether Friday has space”.
- Write in SQL: how you would look for Alex’s saved booking, even if you do not know SQL syntax yet.
- Write in Computer: what could happen to unsaved working data when a program closes.
- Write in Learning goal: one specific question to bring to P02 or a later practice.
- Check: every answer says what you know now or what evidence/help you need; this is not a graded coding test.
**Completed diagnostic model:**

- Programming: I can explain checkCapacity; it decides whether Friday has space. Object/class: not sure yet.
- SQL: I want to find Alex’s saved Friday booking by customer and concert; SQL syntax not sure yet.
- Computer: unsaved working data can disappear when the program closes.
- Learning goal: ask in P02 how a running program keeps temporary data before saving it.


**Explanation:** A function is a named piece of code with a job. A query asks stored data for an answer. Working data is used while a program runs; saved data can be found later. This page records a starting point so you can notice progress.

#### Follow the example

Start: You know how to write a function but have not used SQL.

Action: Record one function’s job and “I need help finding a saved booking”.

Result: Your notes show a starting point and a concrete learning question.

#### Remember

This check is for your learning. “Not sure yet” is a useful answer.

#### Where to write and check

Use the four Diagnostic fields or your notes. A complete answer names one known skill or unknown question; it does not need correct code or SQL syntax. Keep the question so you can revisit it after P02.


**Your turn:** Write one thing you can explain and one question you have.


### 26. Who needs this app, and what do they need?

A stakeholder is someone affected by the system. With your partner, write in People, needs and first-version scope (or Scope.md).

- Write Customer Alex/Emma → asks for a ticket → needs an honest confirmed or Sold out result.
- Write Organiser Claire → opens Friday’s list → needs an accurate saved confirmed-booking list.
- Write Support worker Daniel → looks up B42 → needs enough information to explain an unclear result without creating another booking.
- Add the first-version boundary: availability, reserve one ticket and check status are included; payment, cancellation and waiting list are not yet agreed.
- Check: each line names a person, an action and a result; do not write a vague label such as “users need reliability”.
**Completed people, needs and scope model:**

- Person and need: Claire opens Friday’s confirmed-booking list and needs the saved entries to be accurate.
- Included version-one actions: see availability, reserve one ticket, check saved status.
- Excluded today: payment, cancellation and waitlist; Claire has not yet agreed those policies.
- Check: Daniel can look up B42 without creating another booking.


**Explanation:** These people are fictional. A person, action and needed result makes a requirement testable. Claire’s list is not merely a screen: it must describe the saved bookings that the app accepted.

#### Follow the example

Start: Alex cannot tell whether his first request succeeded.

Action: Support worker Daniel looks up his booking.

Result: Daniel finds B42 and tells Alex it is confirmed without creating another one.

#### Remember

Describe a stakeholder with an action and the result they need.

#### Where to write and check

Use People, needs and first-version scope or Scope.md. For each person, check that the sentence contains a named person, their action and a result. Add the version boundary so a reader knows that payment and cancellation are not silently included.

**Stakeholder:** A person affected by the system or able to influence what it needs to do.

**Your turn:** With your partner, write the three people, their needs and the first-version boundary in People, needs and first-version scope or Scope.md.


### 27. Some rules need an answer from the organiser

A policy is an agreed rule about how the service behaves. Record questions in Unresolved policies (or Scope.md); do not invent Claire’s answer.

- Write one question about a waiting list: who, if anyone, gets first choice when a ticket becomes free?
- Write one cancellation question: can a customer cancel and when does capacity change?
- Write one future-ticket question: is one ticket per customer always the policy or only this first version?
- Name the decision owner: Claire, the organiser, answers the fictional service policy; your pair records the answer when it is known.
- Check: label each item unresolved rather than describing it as an implemented app feature.
**Completed unresolved-policy model:**

- Question: If a customer cancels, should a person on a waiting list receive first choice?
- Owner: Claire, the fictional organiser, decides this business policy.
- Status: unresolved for version one; no waiting-list or cancellation feature is promised today.
- Why it matters: the capacity rule needs an agreed result before a cancelled ticket can become available.


**Explanation:** A technical tool cannot choose a business policy for the organiser. Recording an unanswered question prevents a future team from silently making incompatible assumptions.

#### Follow the example

Start: You are considering a waiting list for sold-out concerts.

Action: Ask organiser Claire who should get first choice if a ticket becomes available.

Result: Until she answers, record the question as unresolved.

#### Remember

Tools cannot decide an organiser’s business policy for them.

#### Where to write and check

Use Unresolved policies or Scope.md. Record the question, why it affects the service and “Claire” as the person who can decide. Do not turn an unanswered question into a promised feature.


**Your turn:** With your partner, record one unanswered question, why it matters and “Claire” as the person who can answer it.


### 28. Choose a first version you can explain

Scope means the work included in this version. Add it to People, needs and first-version scope or Scope.md.

- Include: customers can see a concert and its stated availability.
- Include: customers can request one ticket and receive a clear booking result.
- Include: customers can reopen My bookings and find a saved booking.
- Exclude for now: payment, cancellation, waitlist, numbered seats and multiple tickets for one customer.
- Check: another pair can say what the first version does without assuming the excluded policies.
**Game: The client wants everything**

Your first version has room for three features. Help a customer find a concert, reserve a ticket, and check the booking afterwards.

Choose an answer, see what happens and compare with a partner. You can try again; this is practice.

**Choose your first three features**

Choose exactly three features below, then open your launch report. For this exercise, cancellation can wait until the next version. Compare which customer needs your choices cover; there is no coding task.

- See concerts and available tickets
- Order pizza for the concert
- Book one available ticket
- Celebrate clicks with confetti
- Check my saved booking
- Cancel a booking

On paper, mark your choice or prediction. Use the interactive presentation to run the experiment.

**Optional follow-up questions:**

1. A customer clicks Book but gets no reply. Which feature would help them most?
   - A way to check whether their booking was saved
   - Animated confetti on every click
   - A cryptocurrency payment page

2. A teammate suggests a waiting list for sold-out concerts. Nobody knows who should get the next available ticket. What should you do?
   - Make up the rule while writing the code
   - Write down the question and ask the organiser

**Compare with a partner:** Name one feature that can wait until later. What would you build first?


**Explanation:** A reservation is the first part of our fictional ticket service. We are not taking money today. A small first version lets us study bookings before adding payment rules or policies that need Claire’s approval.

#### Follow the example

Start: The first version has three customer needs.

Action: Choose seeing availability, booking one ticket and checking saved status.

Result: You can explain a useful reservation service without adding payment or waiting-list rules.

#### Remember

Record later ideas separately so the first version remains clear.

#### Where to write and check

Use People, needs and first-version scope or Scope.md. Check that each included item appears in the three functional needs and every excluded policy is labelled later or unresolved.


**Your turn:** Choose three features in the game. Which customer needs do they cover?


### 29. Write what happens, not just what the app has

A requirement says what the system must do or what condition it must meet.

- Start: Friday has 19 confirmed bookings for 20 tickets.
- Action: Alex clicks Book for Friday.
- Result: save B42 as Confirmed, show its details and leave 20 bookings.

**Explanation:** A starting situation, action and result make the sentence checkable. “The app handles tickets” does not tell us when to confirm or what to save.

#### Follow the example

Start: Friday has 19 bookings and capacity 20.

Action: Alex requests a ticket.

Result: Save one confirmed booking, show its concert and reference, and leave a total of 20.

#### Remember

A starting situation, action and visible or saved result make a requirement checkable.

**Requirement:** A statement of what the system must do or a condition it must meet.

**Your turn:** What changes if Friday already has 20 confirmed bookings?


### 30. Write three actions your app will offer

Work with your partner in Three functional needs (or Requirements.md). For every action, write a starting situation, customer action, visible result and saved-data result.

- Need 1 — availability: start with Friday listed; customer selects Friday; show the current stated availability without promising a later booking.
- Need 2 — book: start with capacity available; customer requests Friday; show Confirmed and save a booking reference such as B42.
- Need 3 — check status: start with B42 saved; customer opens My bookings; show B42 and create no new booking.
- Use the completed example below as the sentence pattern; do not write only feature names such as “booking page”.
- Check: each need says what changes in saved data, or explicitly says that no saved data changes.
**Check an existing booking:**

- Start: Alex’s B42 is saved for Friday.
- Action: Alex opens My bookings.
- Result: B42 appears as Confirmed. No new booking is saved.


**Explanation:** Functional needs are actions the app provides. “1 ticket left” is information at that moment, not a promise that a later request will succeed. A completed behaviour example gives a reviewer an observable way to check the sentence.

#### Follow the example

Start: Alex has B42 saved for Friday.

Action: He opens My bookings.

Result: B42 appears as Confirmed; no new booking is saved.

#### Remember

Write a completed behaviour example for each of the three actions, using your notes or worksheet.

#### Where to write and check

Use Three functional needs or Requirements.md. Each need needs start, action, visible result and saved-data result. For a read-only status check, explicitly say that no new booking is saved.


**Your turn:** For the saved B42 example, what visible result and saved-data change should the status check report?


### 31. Write two rules every booking must follow

Work with your partner in Booking rules (or Requirements.md). A rule is a condition that must stay true whenever a booking changes.

- Write capacity: confirmed bookings never exceed the capacity for that specific concert.
- Write duplicates: one customer has at most one confirmed booking for that specific concert in this first version.
- Write meaning: Confirmed refers to a saved booking, not only an email or green banner.
- Use the last-ticket example to check capacity and the repeat-click example to check duplicates.
- Check: name the customer, concert and saved count so another pair could decide whether your rule was broken.
**Completed rule check: repeat booking:**

- Start: Alex already has confirmed booking B42 for Friday.
- Action: Alex sends the same Friday booking request again.
- Result: Return B42; save no second Friday booking for Alex. The duplicate rule stays true.


**Explanation:** These invariants apply when requests overlap or repeat. A rule tells a future implementation what it must preserve; it does not choose a database or locking mechanism yet.

#### Follow the example

Start: Alex already has B42 for Friday.

Action: He sends the same booking request again.

Result: He receives B42 rather than another saved booking.

#### Remember

A functional need describes an action. An invariant describes what must remain true when it runs.

#### Where to write and check

Use Booking rules or Requirements.md. Check the capacity rule against the last-ticket example and the duplicate rule against the repeat-click example. The rule should name what remains true, not merely say “use a lock”.

**Invariant:** A rule that must remain true when the system accepts a change.

**Your turn:** Alex has B42 for Friday and clicks Book again. Which rule matters?


### 32. Quality needs: accessibility, recovery and response time

A quality concern describes how well the app should work. Write three in Three quality concerns (or Requirements.md), each with a situation and observable result.

- Accessibility example: using only a keyboard, Alex can select Friday, request a ticket and read the result.
- Recovery example: after a missing reply, Alex can find B42’s saved status before making another request.
- Clarity example: the app distinguishes Booking confirmed from Email pending so a customer can tell what happened.
- Performance is a proposed concern today: record workload and target as “to agree”; do not claim an unbuilt app is fast.
- Check: replace vague words such as “easy” or “fast” with an action, condition and result someone could inspect.
**Quick break: your tiny superpower**

Stretch your hands gently if that feels comfortable. Sitting still is fine too.

My alarm and I have a daily argument.

It says “Get up.” I say “Five more minutes.”

Which small superpower would you choose? No need to explain.

- Always find my keys
- Never lose a sock
- Wake up feeling rested

No right answer. Nothing to submit.

**Completed proposed quality check:**

- Start: Proposed check; 20 synthetic booking requests in one stated test environment.
- Action: Measure the time from request arrival to the visible booking result.
- Result: Record the measured times and compare them with a target labelled “to agree”; do not claim the target passed before the test.


**Explanation:** “Fast” needs conditions. “Easy to use” needs an action someone can try. We have not measured an app today; label unknown targets as proposed or to agree rather than presenting a hope as evidence.

#### Follow the example

Start: Alex uses a keyboard without a mouse.

Action: He selects Friday, books and moves to the result.

Result: He can complete the action and read its outcome.

#### Remember

Name conditions and a result. Agree performance targets before measuring them.

#### Where to write and check

Use Three quality concerns or Requirements.md. A checkable line states a condition, action and outcome. Label response-time targets proposed or to agree until an actual test supplies evidence.





### 33. Try your rule against the last-ticket story

An acceptance example describes a result that would satisfy a requirement.

- Start: 20 tickets, 19 confirmed bookings.
- Action: Alex and Emma request Friday while their requests overlap.
- Expected: one new confirmation, one Sold out result, final saved count 20.
**Choose and explain:**

- Yes
- No


**Explanation:** This is a planned check. Later, run it against an app and compare the actual result. A successful reply alone does not prove the count is correct.

#### Follow the example

Start: There are 20 tickets and 19 bookings.

Action: Alex and Emma send overlapping requests.

Result: A passing result has one new confirmation, one Sold out result and a saved count of 20.

#### Remember

This is a proposed acceptance example. Later tests record an actual result to compare with it.


**Your turn:** Would two successful network replies prove that the ticket limit held?


### 34. Your turn: write the sold-out requirement

Work with your partner. Use Booking rules or your document.

- Read the finished example below, then play the requirement detective game.
- Write your own starting count, customer action and visible message.
- Include what happens to saved bookings. Ask your partner to retell your answer.
**A complete sold-out requirement:**

- Start: Friday has 20 confirmed bookings for 20 tickets.
- Action: Alex clicks Book.
- Result: Show Sold out. Save no new booking; the count stays at 20.

**Game: The requirement detective**

Read each rule and look for a missing detail. Then compare your answer with a partner.

Choose an answer, see what happens and compare with a partner. You can try again; this is practice.

1. The rule says, “If the concert is sold out, show Sold out.” What else should it say?
   - The exact shade of red
   - Do not save another booking for that sold-out concert

2. Someone writes, “The app must be fast.” Which version explains how to check that?
   - “Extremely fast, with extra enthusiasm.”
   - “Time how long a booking takes. First agree how many users to test and how long is acceptable.”
   - “All requests finish instantly, forever.”

**Compare with a partner:** Write your own rule for a sold-out concert. Ask a partner: what should the customer see, and should the app save a booking?


**Explanation:** Use “given / when / then” or ordinary sentences. Two people checking the result should agree on whether it passed.

#### Follow the example

Start: Friday already has 20 bookings.

Action: Alex clicks Book.

Result: Show Sold out, save no new booking and keep the count at 20.

#### Remember

Ask your partner to retell all three steps. Add the saved result if it is missing.


**Your turn:** Write one sold-out requirement and check it with your partner.


### 35. Draw who talks to the booking app

A context sketch shows the system and its outside conversations. Work with your partner in Context sketch (or Context.md).

- Draw one central box labelled Ticket app; this box is the system you are planning.
- Place Customer, Organiser Claire, Support Daniel and Email provider outside the box.
- Add Customer → Ticket app: booking request; Ticket app → Customer: booking result.
- Add Ticket app → Email provider: send confirmation for B42; Email provider → Ticket app: sent or failed.
- Check: every arrow has a direction and a message; keep internal Booking/Storage modules out of this first outside-conversation sketch.
**A completed starting sketch:**

- Customer → Ticket app: booking request
- Ticket app → Customer: booking result
- Organiser Claire → Ticket app: request confirmed-booking list
- Ticket app → Organiser Claire: confirmed-booking list
- Support Daniel → Ticket app: lookup B42
- Ticket app → Support Daniel: B42 booking status
- Ticket app → Email provider: send confirmation for B42
- Email provider → Ticket app: sent or failed


**Explanation:** The box marks our system. People and the email provider are outside. Internal modules can be drawn later; today show who sends or receives a message and what that message means.

#### Follow the example

Start: You have named Customer, Organiser, Support and Email provider.

Action: Draw those outside a Ticket app box and label the request and result arrows.

Result: A reader can tell who talks to the system and why.

#### Remember

A context sketch shows outside conversations. A module diagram would show internal jobs.

#### Where to write and check

Use Context sketch or Context.md. Check every arrow for direction and a message label. The visible eight-arrow model covers Customer, Claire, Daniel and the Email provider; copy it first, then adjust labels only when you can say what each person asks for or receives.


**Your turn:** What messages go between Alex and the ticket app?


### 36. Give each part one clear responsibility

The outside sketch shows who uses the app. Modules explain jobs inside it.

- Booking decides whether to confirm the request.
- Storage remembers the booking and status.
- Notification tries to deliver the email.

**Explanation:** These can be parts of one app. The email module should not decide who gets the final ticket. Clear jobs help you change the right part.

#### Follow the example

Start: B42 is saved, but the email cannot be delivered.

Action: Notification tries delivery again.

Result: Booking and Storage retain the same confirmed record.

#### Remember

Giving a part one clear responsibility makes failure behaviour easier to explain.

**Module:** A part of an application with a clear responsibility.

**Your turn:** Should notification decide whether Alex gets the last ticket?


### 37. Agree what your five business words mean

A glossary is a list of shared meanings. Write these five terms with your partner in Five business terms (or Glossary.md).

- Capacity — the maximum confirmed bookings for one concert; use it in the capacity rule.
- Concert — the event/date customers request; capacity belongs to this concert, not to the whole app.
- Confirmed booking — a saved record giving one customer entry; it does not mean an email was delivered.
- Sold out — confirmed bookings have reached capacity, so the app saves no new booking.
- Cancellation — releasing a booking only under a policy Claire has not yet agreed; mark it unresolved rather than inventing a rule.
**Completed glossary use:**

- Definition: Confirmed booking means a saved record giving one customer entry to one concert.
- Scenario: B42 is saved for Alex and Friday; email delivery is pending.
- Use in a requirement: show B42 as Confirmed; retry the email without saving a second booking.
- Check: “Confirmed” has the same saved-booking meaning in Scope, Requirements and the sketch discussion.


**Explanation:** Your wording must agree with requirements. The lesson glossary explains technical terms; your project glossary defines business words used by this ticket plan.

#### Follow the example

Start: One file says confirmed means saved; another says it means email sent.

Action: Your pair agrees to use the brief’s definition everywhere.

Result: The requirements and examples now describe the same booking outcome.

#### Remember

Use one meaning per business word. Label cancellation rules as unresolved until agreed.

#### Where to write and check

Use Five business terms or Glossary.md. Check each term against the visible completed example: Confirmed means B42 is saved, while Email pending describes delivery. If cancellation policy is undecided, record that uncertainty instead of defining it.


**Your turn:** If “confirmed” means “email sent” in one file and “booking saved” in another, what should change?


### 38. Explain why you chose that design

A decision record explains a choice, its reason and cost. Discuss it with your partner; an optional note may go in decisions/Decision-template.md, but it is not a new required worksheet output.

- Choice: begin with one app containing Booking, Storage and Notification modules.
- Reason: a small fictional team can run one application while keeping the three jobs clear.
- Cost: modules are released together; a change to email ships with the same application.
- Alternative to examine later: separate services might help independent releases, but add communication, recovery and operating work.
- Check: a decision says what problem it addresses, one benefit, one cost and when new evidence could make you reconsider.
**Pause: your ten-minute holiday**

Let your hands rest and take a slow breath.

I made a to-do list for my holiday.

Item one: ignore the to-do list.

Where would you spend a ten-minute break if you could choose anywhere?

- Somewhere by the sea
- A quiet garden
- My favourite café

No right answer. Nothing to submit.

**Game: Choose a design for your team**

Think about what the team needs today. What would help, and what would add extra work?

Choose an answer, see what happens and compare with a partner. You can try again; this is practice.

1. Three students are building a small booking app. They can update all its parts together. Which is a sensible way to start?
   - One app, with separate code for bookings, storage and email
   - Twenty services because there are twenty concert tickets

2. Later, another team needs to update email without updating booking. What should you do?
   - Keep the old design forever, whatever changes
   - Compare running email separately with the extra work it would take

**Compare with a partner:** Finish: “I would choose … because … . It would make … harder.”


**Explanation:** This is a possible starting choice, not a universal architecture rule. AI can propose diagrams or options; your plan still needs the stated need, trade-off and evidence that would change the decision.

#### Follow the example

Start: A small team can release all parts together.

Action: It chooses one app with separate modules and records its reason.

Result: The team has a simple starting arrangement but knows that independent releases might change the choice later.

#### Remember

A decision record includes options, reasons, costs and when to reconsider.

#### Optional note and check

Discuss the choice with your partner. You may add a note to decisions/Decision-template.md, but it is not an extra required output today. Check that the decision connects a concrete problem to one benefit, one cost and a later review condition.

**Decision record:** A short record of a choice, options, reasons, costs and when to reconsider it.

**Your turn:** What is missing from “we chose separate services because they are modern”?


### 39. Keep your plan in one place

Choose paper, the online worksheet or the downloadable starter folder. Put your shared plan where both partners can read it, then copy agreed answers to each person’s approved account.

- Select Download project baseline, extract the ZIP and open Worked-example.md, Scope.md and Requirements.md in a text editor.
- Scope.md holds people, needs, scope and unresolved questions; Requirements.md holds actions, rules and quality concerns.
- Glossary.md holds meanings; Context.md holds your sketch; Team.md records who drafts and checks.
- Use reflections/ for each person’s separate reflection; do not let a partner type answers in your account.
- Check: the folder contains prompts and model writing, not a running app or proof that you tested one.

**Explanation:** You can do the same work on paper or in the worksheet. Choose one main shared copy for peer review and keep a personal copy of your agreed answers and individual reflection.

#### Follow the example

Start: Your pair wants starter files.

Action: Download project baseline, extract the ZIP and open the Markdown files in a text editor.

Result: Requirements.md has space for rules, while Context.md holds message arrows.

#### Remember

Use one main copy for writing and review. Paper and the online worksheet are also valid places to work.

#### Prepare the files

Read Worked-example.md first, then fill Scope.md, Requirements.md, Glossary.md, Context.md, Team.md and the personal reflection template as needed. The ZIP is a writing scaffold, not a project to compile. Keep a shared copy for review and a personal copy of your own answers.


**Your turn:** Where would you write the last-ticket rule?


### 40. Write what you have actually checked

No installation is required today. Record facts in Tool-access checklist (or Tool-access.md), then name the next action or help needed.

- Editor: record available only after you can open, edit and save a document.
- Git: record available, not checked or help needed; do not claim a repository works if you only heard about it.
- Operating-system tools: record what you can access now and one question for P02.
- Database tools: record available, not checked or help needed; a downloaded installer is not a tested connection.
- Check: each row has a status, what you actually observed, an owner and a next action.
**Completed tool-access model:**

- Database: status Not checked; actual observation: no connection attempted today.
- Owner: Alex; next action: ask for the class database instructions before installing anything.
- Editor: status Available; actual check: opened, edited and saved Scope.md.
- Check: a downloaded installer is not recorded as a tested database connection.

**Choose and explain:**

- Yes
- No


**Explanation:** C#/.NET and PostgreSQL are possible later tools; confirm the class choice before installing. A download, installation and successful connection are different observations.

#### Follow the example

Start: You have downloaded a database installer.

Action: Record “installer downloaded; connection not checked”.

Result: Your checklist describes what happened and what still needs help.

#### Remember

A download, an installation and a successful connection are different observations.

#### Where to write and check

Use Tool-access checklist or Tool-access.md. Each row needs available/not checked/help needed, what was actually observed, an owner and a next action. Do not install anything merely to complete this workshop.


**Your turn:** Can “installer downloaded” mean “database connection tested”?


### 41. Share the writing and the checking

Work as a pair and give each person a named contribution they can explain. Record it in Team responsibilities (or Team.md).

- Assign a drafter for people/scope and requirements, and a drafter for the sketch and glossary.
- Assign a checker for each part; swap documents or read aloud before calling it clear.
- Record one named contribution and one next action for each person.
- Copy agreed shared answers to each person’s approved account if the class uses the online worksheet.
- Check: both people can explain the capacity rule and each writes a separate personal reflection.
**Completed team-role model:**

- Alex drafts the sold-out requirement in Requirements.md.
- Emma drafts the context sketch and five business terms.
- Alex checks whether the sketch has a booking-result arrow; Emma checks the saved-data result in the requirement.
- Each person writes their own reflection and next learning question.


**Explanation:** Sharing a plan does not mean sharing one person’s account or reflection. A reviewer can check a sentence without taking ownership of the author’s learning explanation.

#### Follow the example

Start: Two people share a plan.

Action: One drafts requirements; the other drafts the sketch and glossary. Then swap work for checking.

Result: Both can name their contribution and explain one rule.

#### Remember

Write each person’s reflection separately even when the plan is shared.

#### Where to write and check

Use Team responsibilities or Team.md. Give every shared part a drafter and checker. Each person then copies the agreed plan to their own approved account if required and writes a reflection in their own words.


**Your turn:** What will you write or review?


### 42. Put your ticket-app plan together

Work with your partner in the place you chose for your main copy.

- Complete people, needs and first-version scope, including what stays unresolved.
- Write three actions with start, action, visible result and saved-data result.
- Write capacity and duplicate rules plus three checkable quality concerns.
- Add the context sketch, five business terms, tool status, contributions and unanswered questions.
- Compare with Worked-example.md or the visible example below, then check that Confirmed means the same thing everywhere.
**One connected part of a plan:**

- Start: Capacity means 20 tickets for Friday; 20 bookings are confirmed.
- Action: Customer Alex clicks Book.
- Result: The requirement says Sold out, no new booking and final count 20. The sketch labels the request and result.


**Explanation:** Use your earlier answers. Aim for a plan another pair can follow. Label unanswered questions and say Claire can answer policy questions; do not silently add features.

#### Follow the example

Start: Your earlier notes contain actions, rules and a sketch.

Action: Combine them and check the meaning of Confirmed in every part.

Result: Another pair can follow a customer’s request and tell what is saved.

#### Remember

Keep unresolved questions visible. A consistent first draft can still have questions.


**Your turn:** Which part is ready for another pair to check? Which part needs an organiser’s answer?


### 43. Let another pair try to understand your plan

Exchange one requirement and its completed example with a nearby pair. Record the review in Peer feedback and limits (or your document).

- Ask the other pair to retell the starting situation, customer action, visible message and saved-data result.
- Ask them to point to the capacity or duplicate rule that applies.
- Record one exact unclear phrase and one specific suggestion; avoid “looks good” as the whole review.
- Revise one sentence and record both the old idea and new wording.
- Check: the revised requirement lets a new reader tell whether another booking was saved.
**A little break before you finish**

Relax your shoulders. Think of one small thing that went well today.

I finally finished my to-do list.

Writing it, I mean.

Give yourself a quiet “nice work”. Share your small win if you feel like it.



No right answer. Nothing to submit.

**Completed peer-review model:**

- Before: “When Friday is full, show Sold out.”
- Feedback: say whether the app saves another booking and what the final count is.
- After: “When Friday has 20 confirmed bookings, show Sold out, save no new booking and keep the count at 20.”
- Limit: this is a reviewed plan and simulated classroom reasoning, not a test of a running app.


**Explanation:** A helpful review points to a detail: “Your Sold out message is clear, but say whether another booking is saved.” Make one improvement before finishing and keep the note as evidence of the change.

#### Follow the example

Start: Another pair’s rule only says “Show Sold out”.

Action: Suggest adding the saved result.

Result: They revise it to “Show Sold out; save no new booking; keep the count at 20”.

#### Remember

Record a before-and-after sentence so the improvement is clear.

#### Where to write and check

Use Peer feedback and limits or your document. A complete note says what was unclear, the reviewer’s concrete suggestion and the revised sentence. Retell the revised start, action, visible result and saved-data result before moving on.





### 44. Say what you planned and what you saw

Evidence is something you can point to when explaining a claim.

- Proposed: we plan to try two requests for the final ticket.
- Simulated: our classroom model saved 21 bookings.
- Observed: we ran a particular app and recorded its result.
**Game: Find the mistake**

Another pair has written a small project plan. Review it before they start coding. Then check what they can honestly claim to have tested.

Choose an answer, see what happens and compare with a partner. You can try again; this is practice.

**Review this tiny booking plan**

This fictional concert has 20 tickets. Read the three statements and select the one that breaks the ticket limit. Click Check this line to see the problem and a corrected version.

- A customer can choose a concert.
- If all 20 tickets are booked, show “Full” but still save the new booking.
- A customer can check whether their booking was saved.

On paper, mark your choice or prediction. Use the interactive presentation to run the experiment.

**Optional follow-up questions:**

1. A team says, “Next week we will test two customers booking the last ticket.” What have they done so far?
   - Planned a test
   - Run a classroom demo
   - Tested their app

2. You watched our classroom demo accept 21 bookings for 20 tickets. What can you say?
   - Our database is broken
   - The demo showed how too many bookings can happen
   - We have only planned to watch the demo

3. Your team ran its app with two customers booking at the same time and recorded what happened. What can you say?
   - We know what happened in that test
   - Guaranteed correct for every future user

**Compare with a partner:** Explain the corrected sold-out rule. Have you reviewed a plan here, or tested a real booking app?


**Explanation:** The model shows a possible problem. It does not test your future app. Keep inputs, app version, expected result, actual result and limits when you run a real check later.

#### Follow the example

Start: You watched the classroom model save 21 bookings.

Action: Label that result Simulated.

Result: Your notes explain what the model showed without claiming your future app was tested.

#### Remember

Proposed, simulated and observed describe different kinds of evidence.


**Your turn:** Which label fits watching the broken classroom model?


### 45. Can a new reader follow your plan?

Check your work with your partner before saving.

- People and scope; three actions; two booking rules; three quality concerns.
- A labelled sketch; five business terms; unanswered questions.
- Contributions, tool-support needs, one review change and your reflection.

**Explanation:** Follow one customer through the plan. Do the words, sketch and saved result agree? Improve anything still unclear.

#### Follow the example

Start: Your plan says Alex gets a booking result, but the sketch has no arrow back to him.

Action: Add Ticket app → Customer: booking result.

Result: The sketch and requirement now tell the same story.

#### Remember

Check that people, terms and outcomes agree across the plan.


**Your turn:** Name one final change you need to make.


### 46. Save your plan and your own reflection

Keep a copy you can use in the next practice. Write your personal reflection in Individual reflection (or reflections/Individual-template.md), even when the plan was created with a partner.

- Write: “I contributed …” and name the page or sentence you drafted or checked.
- Write one booking rule in your own words, for example why Sold out saves no new booking.
- Write one next question, such as how two overlapping requests avoid selling the final ticket twice.
- In the online worksheet, check Saved for your own answers; download notes before closing.
- For paper or a document, use the class submission channel and keep the shared-plan review note with your personal reflection.
**Completed individual reflection model:**

- Contribution: I drafted the sold-out requirement and checked the saved-data sentence.
- Rule I can explain: confirmed bookings must not exceed Friday’s capacity; Sold out saves no new booking.
- Uncertainty: I do not yet know how overlapping requests coordinate the final ticket.
- Next goal: in P02, ask how a running program holds temporary work before a booking is saved.


**Explanation:** Online answers save to your account. Show worksheet & agenda opens the worksheet link and Download my notes. If saving fails, download before closing. A shared plan supports collaboration; the reflection shows your own understanding.

#### Follow the example

Start: Your plan is ready for review.

Action: Check Saved in the worksheet and download a copy.

Result: You retain your work and a personal reflection for the next practice.

#### Remember

If saving fails, download your answers before closing the page.

#### Personal reflection

Use Individual reflection or reflections/Individual-template.md. Name your contribution, explain one rule in your own words and state one next question. The shared baseline is reviewed together; the reflection belongs to each person.


**Your turn:** Finish: “I helped with … . One rule I can explain is … . My next question is … .”


### 47. Next, look inside a running program

P02 explores how an operating system runs a program.

- A process is a running instance of a program.
- The operating system manages processing time and memory.
- Bring your computer question and any tool-support needs.

**Explanation:** A request uses temporary working data while it runs. P02 distinguishes that work from a saved record. Your group’s calendar gives the date and time.

#### Follow the example

Start: The server is checking Alex’s request.

Action: Its running program uses temporary working data.

Result: That working data is different from the record it saves.

#### Remember

Bring a question about running programs to P02.


**Your turn:** What would you like to understand inside the computer?


### 48. Can you now protect the last ticket?

Return to the three problems from the start.

- Last ticket: one new confirmation; the other customer sees Sold out.
- Repeated clicks: one customer, one concert, one saved booking.
- Missing reply: check saved status before deciding what to do next.
**Game: Final mission: protect the booking**

Three decisions, one last ticket. Use today’s rules before leaving the workshop.

Choose an answer, see what happens and compare with a partner. You can try again; this is practice.

1. A concert has 20 tickets and 19 are booked. Alex and Emma both click Book at the same time. What should happen?
   - Accept both and ask the room to stretch
   - Book one ticket and tell the other customer Sold out

2. Alex already booked a ticket, but clicks Book again for the same concert. How many bookings should he have?
   - One booking for that concert
   - A fresh booking for every click

3. Alex clicks Book but gets no reply. What should the app let him check?
   - Guess from the loading spinner
   - Whether his booking was saved

**Compare with a partner:** Explain one decision in your own words. Download your notes and bring one unanswered question to P02.


**Explanation:** You have turned a confusing click into needs, rules and a plan someone else can check. Later lessons explore code and tools that keep those promises.

#### Follow the example

Start: There is one ticket left, Alex repeats a request and Emma loses a reply.

Action: State a rule and next action for each problem.

Result: Keep capacity correct, return the existing booking for repeats and check saved status after a missing reply.

#### Remember

You can explain what the app should do before choosing how to build it.


**Your turn:** Explain one problem, its rule and a topic you want to explore.


## Keep your notes useful

Keep your example, rule and questions for the next lesson. Use the same meanings when you explain them. Label planned checks, classroom models and actual app results clearly.

## Shared P01 pack

[Student and instructor materials](../../Lesson%20materials/P01%20-%20Project%20baseline/README.md).

## Related sessions and preparation order

- [2026-10-06 18:00 L01 - 23-313 SW + 23-314 SW](../../2026.10.06/18.00-19.20_23-313_23-314_L01_Course%20introduction%20the%20subject%2C%20learning%20roadmap%20and%20expectations/Teaching-plan.md)
- [2026-10-11 09:30 P02 - 23-313 SW](../../2026.10.11/09.30-10.50_23-313_P02_OS%20introduction%2C%20kernels%20and%20process%20lifecycle/Teaching-plan.md)
