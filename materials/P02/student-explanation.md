# P02 - OS introduction, kernels and process lifecycle

**Document:** Lesson explanation and worked notes  
**Date:** 2026.10.11 (Sun)  
**Time:** 09:30-10:50 Asia/Tashkent (UTC+05:00), 80 minutes  
**Type:** Practice | **Groups:** 23-313 SW | **Room:** 229  
**Curriculum code:** P02 | **Calendar delivery:** 12 | **LMS status:** COMPLETED  
**Calendar flag:** No recorded scheduling flag.  
**Live API recheck:** 2026-10-13T03:34:19.975527+00:00

[Course dashboard](/#/) | [Lesson explanation](Lesson-explanation.md)

## Shared P02 materials

[Classroom lab guide](../../Lesson%20materials/P02%20-%20OS%20introduction%2C%20kernels%20and%20process%20lifecycle/Student-lab-guide.md) | [Worksheet](../../Lesson%20materials/P02%20-%20OS%20introduction%2C%20kernels%20and%20process%20lifecycle/Worksheet.md).


Follow the explanations and worked examples, then use the lab guide to run the programs and complete your own worksheet.

[Classroom lab guide](../../Lesson%20materials/P02%20-%20OS%20introduction%2C%20kernels%20and%20process%20lifecycle/Student-lab-guide.md) | [Blank worksheet](../../Lesson%20materials/P02%20-%20OS%20introduction%2C%20kernels%20and%20process%20lifecycle/Worksheet.md) | [Supplied sample observations](../../Lesson%20materials/P02%20-%20OS%20introduction%2C%20kernels%20and%20process%20lifecycle/Captured-output.md)

Understand what an operating system does by tracing and inspecting one small process. Run supplied Python code, make one small change, and record evidence. This is an 80-minute lab, not a complete enrollment application.

## 1. What happens after you start a program?

A file on your laptop becomes a process that needs CPU time, memory and help from the operating system.

- Fictional course project: students need to reserve lab seats; the registrar needs bookings to stay within capacity. The proposed enrollment system stores bookings and reports “accepted” or “full.”
- Today we inspect a small Python helper process and follow it until it ends. It saves synthetic lab values; the enrollment app will be built in later lessons.
- Use a Windows, Linux or macOS laptop. Work in pairs; each student keeps an individual worksheet.
- If code cannot run on your device, use the supplied example and browser simulator and label your work as simulated.

**Explanation:** This lesson does not assume you have already attended L02. The operating system is the software that manages the computer and provides services to applications. We start with everyday actions, introduce each term, then run a small example. You will not install a database, build the enrollment application or change operating-system settings today.

**Your turn:** When you double-click an app, what might it need from the computer?


## 2. What you will do and hand in

Follow these steps as you learn about the OS. You will run supplied Python code and change one value; no extra packages are needed.

- Prepare: download and extract the lab ZIP, open the classroom lab guide, and check Python 3.10 or newer. The guide gives the terminal commands for your OS.
- Work in pairs: the operator runs the commands; the observer follows the guide and records evidence. Swap roles after inspection. Each person completes their own worksheet.
- Follow the worked examples, then run parent.py. Leave the child waiting for Enter, find its process ID, and record what your inspection tool shows.
- Press Enter, open output/child-result.txt, and describe what happened in order. Compare Windows process creation with the supplied Linux/macOS fork, exec and wait example.
- Predict what will happen when you change EXIT_CODE from 7 to 0. Make that one change, run again, and record the actual result.
- Open Subjects in the side menu, then Advanced Software Design & Architecture, and choose My worksheet on the P02 card. Complete your own worksheet there and check it with your partner. Keep the generated output file on your computer.

### What you will finish with

- Your own completed P02 worksheet: environment, file-request path, process observations, parent/child timeline, Windows/POSIX comparison, changed-code result, runtime decision and reflection.
- Keep output/child-result.txt from your run on your computer. The online worksheet stores your written answers; it does not upload this file.
- Check your work: include your actual process IDs, label measurements with units, and mark every supplied or simulated example honestly.

**Explanation:** Use the worked examples before collecting your own evidence. Record answers in the worksheet or in this presentation’s response boxes. Signed-in answers save to your account; open your online worksheet to check Saved. If Python cannot run on your device, use the supplied observations and simulator and label your answers as supplied or simulated. Keep an extra downloaded copy of your worksheet.

**Your turn:** Which parts of your worksheet come from observing the program, and which explain what happened?

**Record in your worksheet:** My environment.


## 3. A computer follows instructions

The processor executes instructions. Working memory holds the information those instructions use.

- CPU means central processing unit: it performs calculations and follows instructions.
- RAM is working memory: a process uses it for values it needs now.
- A storage device holds files. A keyboard, display and network adapter are devices for input or output.

**Explanation:** For example, calculating a total uses the CPU and working values in RAM. Reading a saved file requests input from storage. Showing the total produces output. Input/output, shortened to I/O, means moving information between a process and something outside its working calculations. Registers are tiny storage locations used directly by a CPU; caches keep frequently used data close to the CPU. We will identify their roles rather than calculate cache behavior today.

**Your turn:** Which resources are involved when you open a saved text file?


## 4. Several applications share the computer

Your editor, browser and music player may all need resources at the same time.

- A CPU core is a unit that can execute an instruction stream. A computer can have several cores.
- Applications compete for CPU time and physical memory. Devices also have limited capacity.
- The OS decides who can run and checks which resources each process may access.

**Explanation:** On one core, execution can alternate between applications so quickly that they appear to run together. Across several cores, work can execute in parallel. Concurrent means work progresses over overlapping periods; parallel means work executes at the same time. A real OS usually schedules threads, which are execution paths inside processes. Today our examples use a simple process-level model; detailed threads and scheduling come later.

**Your turn:** Does seeing three open apps prove all three execute at the same instant?


## 5. The OS manages resources and provides services

An operating system helps applications use hardware while keeping their access controlled.

- It manages execution, memory, files, devices and communication.
- It provides interfaces an application can ask for, such as opening a file or creating a process.
- Windows, a Linux distribution and macOS each include a kernel plus other system software.

**Explanation:** The OS is more than a desktop. System libraries, background services and user tools work alongside the kernel. A driver is software that helps the OS work with a device. A filesystem organizes stored files and directories. An application normally asks through documented interfaces rather than directly controlling a disk or deciding which other application must stop.

**Your turn:** Why should an app not decide by itself that it owns all the RAM?


## 6. The kernel is the privileged core

The kernel can perform protected operations that ordinary application code cannot.

- It manages execution and protected memory and coordinates access to devices.
- It checks a request and returns a result or an error.
- A normal application runs with restricted privileges; it requests kernel help when needed.

**Explanation:** Privilege describes permission to perform sensitive machine operations. The hardware and kernel enforce boundaries around operations such as changing protected memory mappings or controlling devices. An application cannot gain unrestricted hardware access merely by calling a function called save. The kernel also does not understand our booking policy: deciding whether a student may reserve the final seat belongs to the application and database design.

**Your turn:** Does the kernel know our rule “no more than 20 accepted bookings”?


## 7. A shell, a runtime and a kernel do different jobs

The tool where you type a command is not the kernel.

- A shell interprets commands: PowerShell on Windows or a shell in Terminal on Linux/macOS.
- A language runtime executes language code. Our Python interpreter is a runtime running in a process.
- The kernel supplies protected OS services used by the shell, runtime and other applications.

**Explanation:** When you enter python3 parent.py, the shell finds an interpreter and asks the OS to start it. The interpreter loads the script and runs it. That process may request a new child process through a library API. A terminal is the window or interface carrying the shell’s input and output. A background service, also called a daemon on some systems, is generally another process, not another name for the kernel.

**Your turn:** Where does the supplied Python script run?


## 8. A program is stored code; a process is an instance

You can start the same program twice and get two processes.

- A program is instructions stored in a file. Our child.py is a script interpreted by Python.
- A process is an executing instance with an identity, memory and resources.
- Two processes can use the same program while having different working values and lifetimes.

**Explanation:** An executable contains instructions the OS can load; a Python script is loaded by an interpreter. In this lab we still call child.py the supplied program, but process inspection may show python.exe or Python rather than child.py. The process includes the interpreter and script’s execution. Starting two instances creates two identities; changing a variable in one does not automatically change the other’s private memory.

**Your turn:** There is one child.py file and two started copies. How many program files and processes?

- Two files and one process
- One file and two processes
- One file and always one process


## 9. Use a PID to identify the process you observed

PID means process identifier. PPID means the identifier of its parent.

- Record the PID printed by the lab, then find that exact process in your inspection tool.
- A parent starts a child. The relationship can be represented as a process tree.
- A PID is useful during this run. It can be reused after a process exits.

**Explanation:** A process tree might show shell → parent Python → child Python. Process names alone can be ambiguous because several Python processes may exist. A timestamp and command line help connect an observation to a run. Do not copy the example PID into an inspection command without replacing it with your own number. Parent information can be unavailable or change after a parent exits, so inspect while the parent is alive.

**Your turn:** Why is “I saw Python” incomplete evidence?


## 10. Private memory is a boundary, not a booking rule

The OS gives processes managed memory spaces and scheduled CPU access.

- An address space is the collection of memory addresses a process can use.
- Memory protection helps prevent an ordinary process from freely overwriting another’s private memory.
- CPU virtualization gives processes the abstraction of execution while the OS shares CPU time.

**Explanation:** Virtualization here means presenting managed resources to applications. It does not necessarily mean a whole virtual machine. A virtual machine runs a guest OS on virtualized hardware. WSL2 provides a Linux kernel in a virtualized environment on Windows: its Linux /proc entries are not Windows NT internals. Process isolation does not coordinate two bookings in shared storage; that needs later application and database mechanisms.

**Your turn:** Does separate memory alone stop two processes saving bookings for the same final seat?


## 11. A system call asks the kernel for a service

Application code uses an interface to request a protected operation.

- A library/API is a set of callable operations exposed to programs.
- Some operations reach a system call, a controlled entry into the kernel.
- The kernel checks the request, performs or arranges work, and returns a result.

### Worked example: save a lab result

- Starting situation: child.py has a synthetic result in memory; the lab output file has not yet been written in this run.
- Action: the program requests a file write through Python’s file interface.
- Path: Python/runtime → OS file interface → kernel/filesystem; storage work may be buffered or deferred.
- Visible result: the program reports the file location or an error. Saved data: after a successful lab write, the file can be reopened; this does not prove power-loss durability.

**Explanation:** API means application programming interface. Python’s file functions call lower-level interfaces that eventually request OS file services. A library can also do work entirely in user mode, such as adding numbers already held in memory. Therefore not every function call is a system call. The exact syscall names and implementation depend on the platform, runtime and operation.

**Your turn:** Does calculating 2 + 3 necessarily require a system call?


## 12. User mode and kernel mode are privilege levels

The same process can request kernel services without becoming a different process.

- User mode restricts sensitive instructions and access. Normal app code runs here.
- Kernel mode permits privileged kernel operations. A controlled entry handles a request.
- Returning from a system call resumes user code, sometimes after a wait.

**Explanation:** A mode transition is a change in privilege level. A context switch changes which execution context is running. They are different: a system call can enter the kernel and return for the same process without switching to another. If the operation must wait, the OS can block that execution and schedule another. Libraries do not grant privilege by themselves.

**Your turn:** Does entering the kernel always mean a different process is scheduled?


## 13. The kernel can regain control

Applications do not decide alone when the CPU must stop executing their code.

- A timer interrupt lets the OS regain control and consider another runnable task.
- A device can signal that input or other work is available.
- After an event, waiting work can become ready; it still needs CPU time.

**Explanation:** An interrupt is a hardware-triggered event that transfers control to a handler. A system call is initiated by software requesting a service; it is not a timer interrupt. A device driver helps manage hardware and completion. DMA, direct memory access, lets suitable devices transfer data without the CPU copying every byte. These mechanisms are a brief map of how control and I/O work, not a requirement to program a driver today.

**Your turn:** A key arrives while a process waits for input. Must that process instantly run?


## 14. Kernel designs arrange services differently

The OS names you recognize do not all use the same internal design.

- A monolithic design places many core services in kernel space; Linux supports loadable kernel modules.
- A microkernel design keeps a smaller privileged core and moves more services into separate processes.
- Windows NT and macOS XNU are commonly described as hybrid designs.

**Explanation:** These names are broad design descriptions, not performance rankings. A loadable module adds kernel functionality dynamically; it does not automatically make that service a user process. More separation can help contain some failures but also requires communication across boundaries. Kernel design and application architecture are different levels of design. We compare responsibilities today rather than choose an OS winner.

**Your turn:** Does “hybrid” mean the OS is half Windows and half Linux?


## 15. Alive does not mean running

Our simplified model asks whether a process can use the CPU right now.

- Ready: it could execute, but is waiting to be scheduled.
- Running: its execution is currently using a CPU.
- Blocked: it cannot continue until an event, such as input or I/O completion.

**Explanation:** New and terminated are additional lifecycle labels. Real systems expose different state names and usually schedule threads; a multithreaded process can have threads in different states. Our model represents one execution path. Linux ps commonly reports R for running or runnable together, and S for interruptible sleep. Task Manager status does not directly prove every ready/running/blocked transition.

**Your turn:** A child has asked for keyboard input and no input is available. Which state fits?

- Running, because the window is open
- Ready, because the process exists
- Blocked, because input has not arrived


## 16. Name the event that changes the state

State changes need a reason. Draw the reason on the arrow.

- New → ready: creation and admission complete. Ready → running: scheduler dispatches execution.
- Running → ready: execution is preempted. Running → blocked: it must wait.
- Blocked → ready: the required event arrives. Running → terminated: it exits.

Lifecycle: new → ready → running → terminated; running → ready on preemption; running → blocked on missing input; blocked → ready when input arrives. Ready still needs dispatch.

**Explanation:** A scheduler is the OS mechanism that selects runnable execution. Preemption means the OS takes CPU execution away without waiting for the application to finish voluntarily. A process may move through ready very quickly after being unblocked; that does not erase the conceptual step. A wait on child completion blocks the waiting parent while the child can still execute.

**Your turn:** After an I/O event completes, why draw blocked → ready before running?


## 17. A context switch saves one execution and resumes another

The OS preserves enough state for interrupted work to continue later.

- An execution context includes values such as CPU registers and the next instruction location.
- The OS saves the outgoing context and restores an incoming one.
- Switching costs work; an open application does not own a core permanently.

**Explanation:** The OS tracks execution and resources in internal structures, often introduced as a process control block (PCB). Exact structure names differ. A switch can occur between threads of the same process or between different processes. Saving context is not saving the application’s working variables as a durable document on disk. Scheduling algorithms and their metrics belong to P03/L02.

**Your turn:** Does a context switch automatically save an unsaved document to disk?


## 18. Follow one child from start to exit

This completed example gives you a model for your own timeline.

- The parent starts child.py and waits. The child prints its identity and does a short calculation.
- The child asks you to press Enter. It waits while you inspect its PID in another terminal.
- Enter arrives; the child writes synthetic lab values and exits. The parent reports the child’s exit code.

### Completed timeline

- Start: no lab child exists and this run has not saved its output.
- Action: start parent.py; a child with its own PID appears and the parent begins waiting.
- Observation: the child shows an input prompt. The parent has not yet reported completion.
- Action: press Enter. Result: the child reports output/child-result.txt, ends with demonstration code 7, and the parent reports 7.
- Saved data: synthetic PID/platform/iteration values remain after the process ends; no student booking is created.

**Explanation:** This is a fictional teaching example, not a real enrollment transaction. The waiting parent and waiting child can both be blocked for different reasons. The file write is a demonstration of OS file services. Exact tool snapshots and message interleaving can vary. Record state inferences separately from printed output and sampled inspection.

**Your turn:** At the input prompt, what is each process waiting for?


## 19. Try the lifecycle before the real lab

This browser model lets you choose events and check which transitions are possible.

- Work individually first. Create a process, dispatch it, request input, deliver input, dispatch again, then exit.
- Try “deliver input” while the process is ready. Read why that transition is rejected.
- Record the event sequence in your lifecycle response. The model does not observe your laptop’s OS.

**Explanation:** The simulator represents one execution path on one conceptual CPU. Only a running process can request input in this model. Input arriving changes a blocked process to ready; it does not allocate a CPU automatically. A terminated process cannot resume. The simulator keeps its history while navigating this presentation, and saves with your signed-in lesson work. Real OS tools and states are more detailed.

**Your turn:** Which extra event is needed after input arrives?

**Record in your worksheet:** My parent/child timeline.


## 20. Task 1: draw a file request through the OS

In pairs, trace how our child program saves synthetic text. Record your own copy in the worksheet.

- Open the Classroom lab guide and Worksheet.md from the lab ZIP. Use the worked file example as your model.
- Draw program → Python/library → OS interface → kernel/filesystem → result. Label user mode and the kernel boundary.
- Add one calculation that stays in user mode. Mark CPU, working RAM and stored file; explain what changes when the process ends.

### Completed path

- Starting data: a string is in the Python process’s working memory.
- Action: request a write using a Python file operation.
- Execution: app/runtime in user mode → controlled OS entry → kernel filesystem service → return.
- Result: a file can be read after the process exits. Storage buffering means a successful write is not a claim of guaranteed survival after power loss.

**Explanation:** The project used across this course is a fictional university enrollment system. Students need to reserve lab places; the registrar needs an accurate count. The proposed system stores bookings and reports whether a place was accepted or the session is full. Today’s small process is only an OS experiment supporting that future system: it saves synthetic lab text, not bookings. Do not claim this lab proves the seat-capacity rule. Check your path against the completed example before comparing with your partner.

**Your turn:** Where does “reject the 21st accepted booking” belong on this path?

**Record in your worksheet:** My execution path.


## 21. Working memory and a saved file have different lifetimes

Ending a process releases its private working memory. It does not normally erase files it already saved.

- Virtual memory size describes address-space mappings or reservations, depending on the tool.
- Resident memory describes pages currently in physical memory; names and units differ across tools.
- A saved file is separate from the process’s working values. Do not compare incompatible memory labels as if they were the same measure.

**Explanation:** Virtual memory does not mean every byte is backed by RAM at that instant. Some pages may be shared, unresident or backed by files. Windows working set, Linux RSS, and macOS memory displays have different definitions and accounting. Record the exact column name, units and platform; do not rank operating systems from one sample. Detailed page translation, locality and virtual-memory mechanisms come in P04/L02.

**Your turn:** A tool shows a large virtual size and a smaller resident figure. Is the tool necessarily wrong?


## 22. Files and other OS resources have identifiers

A process needs a way to refer to an open resource.

- POSIX systems use file descriptors for open files and streams: small process-local integers.
- Windows uses handles for many resources, with its own contracts and APIs.
- Close a resource when finished. Process exit closes process-owned open resources, but saved file contents are separate.

**Explanation:** A resource identifier is not the file itself and is not globally interchangeable with another process’s identifier. A POSIX file descriptor refers to an open file description; descriptors can be inherited or duplicated. Standard input, output and error are the usual streams used by this lab. Other processes can still own resources referencing the same underlying object after this process exits. High-level Python file code closes a file when leaving a with block.

**Your turn:** Can we treat Windows handle 12 and Linux file descriptor 12 as equivalent objects?


## 23. Task 2: launch the supplied process

Use two terminals: one runs the lab, the other inspects it while it waits for input.

- Download and extract the lab ZIP. Open the lab guide’s setup section for your OS; verify Python 3 first.
- From the extracted p02-lab folder run starter/parent.py using the command below: Windows uses py -3; Linux/macOS use python3.
- Leave the child at its input prompt. Record its PID and the PPID it prints (the parent’s PID) in your worksheet; switch pair roles after inspection.

### Run from the extracted p02-lab folder

```text
# Windows PowerShell
py -3 -u .\starter\parent.py

# Linux or macOS Terminal
python3 -u ./starter/parent.py
```

**Explanation:** The complete runnable code is in the starter folder and printed in the lab guide. You are not expected to invent a program. The guide gives exact folder navigation and commands, including what to do if py is unavailable. Check that you opened a system terminal rather than typing commands inside the Python >>> prompt. If setup is not ready, use Captured-output.md and the simulator now; identify that route in every observation.

**Your turn:** Why should you keep the child at its prompt during inspection?

**Record in your worksheet:** My environment.


## 24. Find your exact child process

Follow your OS section in the lab guide and record what your tool actually exposes.

- Windows: inspect the printed child PID with Task Manager and the supplied PowerShell commands.
- Linux: use ps and, where available, /proc. macOS: use ps and Activity Monitor; macOS does not have Linux /proc.
- Record PID, PPID, name, threads and labelled memory/resource information. Use “unavailable” for fields your tool does not expose.

**Explanation:** The observation table should include platform, tool, time and whether the sample is observed or supplied. PID and PPID should agree with the live lab while its parent is alive. CPU values are sampled and may miss the short calculation; an idle snapshot does not prove the process never computed. Linux R combines runnable/running. A terminal input prompt supports a blocked-state explanation, but desktop status labels alone do not give a full state trace.

**Your turn:** What should you write if your memory tool exposes no virtual-size column?

**Record in your worksheet:** My process observation.


## 25. Compare environments without confusing them

Different commands can describe the same concepts without returning identical columns.

- Compare your observation with a partner on another OS or the labelled supplied Windows/Linux/macOS samples.
- Explain which values identify a process and which are approximate or tool-specific measurements.
- If using WSL2, label it Linux under WSL2; inspect Windows separately to discuss Windows processes.

**Explanation:** Linux and macOS are POSIX-family environments for our fork/exec demonstration, but they do not share every kernel API or diagnostic tool. Windows has its own process interfaces. If you lack another platform, compare a supplied trace and state that you did not run that environment. That still supports a conceptual comparison while keeping evidence honest.

**Your turn:** Can a Linux PID from WSL2 be looked up as the same Windows PID in Task Manager?

**Record in your worksheet:** Windows and POSIX comparison.


## 26. POSIX fork creates a child process

After a successful fork, parent and child continue from the call with different return values.

- The parent receives the child PID. The child receives 0 from fork.
- They have separate private memory spaces; inherited resources can still reference shared underlying objects.
- The child is a new process. Copy-on-write can defer physical copying of memory pages.

### Worked fork result

- Before: one process with PID 4100.
- Action: it calls fork successfully.
- Result: parent 4100 receives child PID 4101; child 4101 receives 0.
- Saved data: fork alone creates no enrollment booking and writes no lab file.

**Explanation:** Copy-on-write means a private page may initially share physical backing; a write causes the required private copy rather than changing the other process’s private variable. Linux uses this optimization. Inherited file descriptors can refer to the same open file description, so “separate memory” does not mean “nothing shared.” Use the supplied single-threaded POSIX script from a terminal, not a notebook or a multithreaded GUI runtime. Windows does not provide os.fork.

**Your turn:** If fork returns 0, are you in the parent or child?


## 27. Exec replaces the program inside a process

A successful exec does not create another process identity.

- The process loads and runs the requested new program instead of the old one.
- The PID remains the same. Successful exec does not return to the replaced program.
- If exec fails, the old program can receive an error and handle it.

**Explanation:** Fork and exec are often used together: fork creates a child, then that child calls exec to run another program. Some process-start libraries use other OS facilities, such as posix_spawn, so the portable Python Popen lab is not proof of a literal fork on every POSIX run. Our explicit fork_exec_wait.py illustrates the separate operations. Private process memory is replaced during exec; some resources can survive according to their flags and contracts.

**Your turn:** Parent PID 4100 forks child 4101, then child 4101 execs a new program. What is the new program’s PID?

- 4100
- 4101
- A third new PID must be created


## 28. Wait observes a child’s completion

A parent can continue later after its child exits.

- A blocking wait can suspend the parent while the child is still alive.
- The parent receives completion information, including an exit status.
- On POSIX, waiting also reaps the child’s retained exit record.

**Explanation:** An exit code is a small result reported by a process. Conventionally 0 means success; nonzero signals another outcome whose meaning belongs to the program. Our child deliberately returns 7 as a visible demonstration, not a real booking status. A POSIX zombie is an already terminated child whose exit record has not been reaped; it is not runnable work. Windows waiting and handle lifetime follow their own APIs rather than POSIX zombie terminology.

**Your turn:** Does a waiting parent imply its child must also be waiting?


## 29. Windows starts processes with its own API

CreateProcess creates a process and its initial thread using Windows contracts.

- The caller supplies the program and startup details. This is not POSIX fork’s duplicate-and-continue model.
- Process/thread handles and IDs let the caller manage and observe execution.
- Our portable Python subprocess code uses Windows process creation internally on Windows.

**Explanation:** A thread is an execution path inside a process; Windows creates an initial thread as part of CreateProcess. The caller can wait using Windows mechanisms and query an exit result, then close owned handles. Python’s subprocess module exposes a cross-platform interface but does not make the underlying APIs identical. The lab guide shows portable launch/wait and compares the explicit POSIX trace without asking Windows students to install Linux during class.

**Your turn:** Can you run os.fork unchanged on Windows because Python is cross-platform?


## 30. Task 3: run, finish and explain the code

Use the lab guide’s annotated complete files, then finish the child currently waiting in your terminal.

- Predict the visible result before pressing Enter: the child saves synthetic lab values, exits with 7, and the parent reports 7.
- Press Enter. Open output/child-result.txt and compare its contents with your prediction; typed input is not stored.
- Linux/macOS: run or trace the supplied explicit fork/exec/wait example. Windows: compare its supplied trace and label that part as supplied evidence.

### Core idea, simplified; use the complete supplied files to run

```text
child = subprocess.Popen([sys.executable, "-u", child_path])
exit_code = child.wait()
print("Child exit code:", exit_code)
```

**Explanation:** Popen starts the child using sys.executable, the same interpreter as the parent. The -u argument requests unbuffered Python output. The parent inherits terminal streams, so you can interact with the child directly; wait returns its completion result. Using a list of arguments avoids shell parsing and handles paths with spaces. Reading input blocks until input or end-of-file arrives. The lab child performs a bounded calculation, reads text, writes inside the lab folder and exits. Read the guide for the precise error behavior and cleanup.

**Your turn:** What proves the parent’s final report follows the child’s termination?

**Record in your worksheet:** My parent/child timeline, Windows and POSIX comparison.


## 31. Waiting for an event differs from waiting for CPU

Ask what prevents the next instruction from executing.

- Ready: nothing external is missing; execution awaits CPU dispatch.
- Blocked: an event is missing, such as input, child completion or I/O availability.
- Running: execution has CPU time; it may soon be preempted or block.

**Explanation:** Not every I/O call blocks: cached data or immediately available input may let it finish directly. In this lab the child at an empty input prompt needs input, while the parent waits for the child to end. After input arrives the child can become ready, but you rarely capture that short interval with a desktop monitor. State explanations can be logically inferred from code; label those as reasoning instead of invented sampled observations.

**Your turn:** A process has all its input but another task is using the only core. Ready or blocked?

- Ready
- Blocked
- Terminated


## 32. A log is evidence with limits

Two processes can print messages in different orders across runs.

- Process scheduling and output buffering influence which line you see first.
- A PID labels who printed a line. A wait or other explicit dependency establishes a stronger ordering claim.
- Record your actual output without turning one run into an always-true execution order.

**Explanation:** Flush or -u reduces Python-level buffering but does not create synchronization between unrelated prints. A parent’s “started child” message can appear before or after an early child message. The reliable statement is that parent wait completed after child termination. A timestamp is useful context, but clock resolution and logging behavior also limit inference.

**Your turn:** Must the parent’s first print appear before the child’s first print?


## 33. Task 4: explain three transitions

Write the state, event and next state for the lab’s input wait and completion.

- Individually record: execution asks for missing input; input becomes available; the scheduler dispatches it.
- Add the parent’s wait: explain when it blocks and which event lets it continue.
- Use the simulator to check your sequence, then compare with a partner. Mark which steps were inferred rather than directly sampled.

### Completed state explanation

- Before: the child is executing and reaches input() with no line available.
- Action: it requests input; running → blocked.
- Event: you press Enter; blocked → ready.
- Dispatch: the OS gives execution CPU time; ready → running. No booking data changes during this input transition.

**Explanation:** Use the completed format “running → blocked; reason: input unavailable.” Then add “blocked → ready; reason: input arrived” and “ready → running; reason: scheduler dispatch.” The parent’s wait is an independent state story. Finish your lifecycle diagram with child termination and parent observation; connect saved file contents to the file operation rather than to wait itself.

**Your turn:** What should the arrow blocked → ready say for the parent?

**Record in your worksheet:** My parent/child timeline.


## 34. Record a small runtime decision for the future project

An ADR is an architecture decision record: a short explanation of a choice, its reasons and its limits.

- Fictional project: students request lab seats; the registrar needs accepted bookings to stay within capacity.
- Requirement for this decision: the team must be able to run and inspect a backend on its available computers.
- Compare the course’s provisional C#/.NET route with an agreed alternative, such as Java. Record a provisional choice and an unanswered deployment question.

### Completed provisional decision

- Need: the enrollment team must run a backend locally on its mixed laptops.
- Options: C#/.NET, or Java if agreed by the lecturer. Choice: provisionally C#/.NET, consistent with current course planning.
- Evidence: this lab shows process creation and OS inspection concepts; it does not benchmark either backend runtime.
- Cost/unknown: tooling setup and target deployment still need confirmation. Reconsider if the team or required environment cannot support the chosen toolchain.

**Explanation:** A runtime is the software supporting execution of language code. Python here is an experiment tool, not a decision to implement the enrollment backend in Python. Both C#/.NET and Java have Windows/Linux/macOS development options; verify the future deployment requirements before committing. Do not choose by a tiny Python process measurement. The capacity requirement needs later concurrency and database evidence. An ADR should state requirement, options, choice, cost, evidence/unknowns and reconsideration trigger.

**Your turn:** What evidence is still missing before selecting a production runtime?

**Record in your worksheet:** My runtime decision.


## 35. Change one value and predict the result

Open child.py in a plain-text editor and change only the demonstration exit code from 7 to 0.

- Write your prediction first: what should the parent report, and should the output file disappear?
- Save the file and rerun parent.py using the same OS command. Press Enter at the prompt again.
- Record the command, output, saved-file contents and conclusion in your worksheet. Restore 7 after the comparison if the guide asks you to.

**Explanation:** The guide identifies the named constant to change. Exit status and saved file contents are different outputs. A code of 0 normally indicates success, but the program’s meaning comes from its contract. Changing a return value does not undo an earlier file write. If editing is unavailable, compare the supplied traces and label the experiment as a simulation rather than execution.

**Your turn:** What should the parent report after changing the child’s exit code to 0?

**Record in your worksheet:** My changed-code experiment.


## 36. Check your understanding with short cases

Choose an answer, read the reason, then explain it in your own words.

- Use the interactive questions below individually; a correct click alone is not the goal.
- For every answer, identify the fact that decides it: process identity, privilege, missing event or saved data.
- Compare one answer with your partner and correct your worksheet if needed.

**Explanation:** These questions check the core P02 distinctions. Use the feedback to improve your explanations. On paper, use the cases in the printable presentation and write your choice with a reason.

**Your turn:** Which distinction was hardest to explain without using another unfamiliar term?


## 37. Review the evidence, not just the screenshot

Swap worksheets. Your partner should be able to follow what happened without watching your run.

- Check environment, exact process identity, tool labels, and observed versus supplied evidence.
- Check a complete execution path and lifecycle sequence with named causes for state changes.
- Check the changed-code result, saved file, provisional runtime decision and individual explanation. Add one correction.

**Explanation:** A completed worksheet lets another student reproduce the command and understand the conclusion. A screenshot with no PID or platform is weak evidence. An attractive state diagram with a blocked → running arrow but no dispatch explanation misses the scheduling distinction. A runtime choice without limits overclaims what this lab showed. Each student keeps a personal copy of shared work and explains a contribution.

**Your turn:** What is one specific correction you can give a partner?

**Record in your worksheet:** My individual exit answer.


## 38. Save your work and explain the journey

You can now follow a program into a process, across an OS request and through waiting to completion.

- Save Worksheet.md and your evidence in the lab folder. Check that your online worksheet shows Saved.
- Individually explain: one kernel job; ready versus blocked; fork versus exec; why a saved file survives process exit.
- Next: P03 studies scheduling and multicore execution; P04 studies memory translation and locality. Detailed enrollment correctness comes later.

**Explanation:** Use the lab guide’s checklist to check your worksheet. Your typed answers save to your signed-in account; open My worksheet on the P02 card and check Saved. Keep your worksheet copy and lab output file locally. Label every sample as observed, supplied or simulated. Use your own run to explain how the OS helped the program start, wait, save a file and finish.

**Your turn:** Give a four-sentence explanation using the lab you just completed.

**Record in your worksheet:** My individual exit answer.

## Related sessions and preparation order

- [2026-10-06 18:00 L01 - 23-313 SW + 23-314 SW](../../2026.10.06/18.00-19.20_23-313_23-314_L01_Course%20introduction%20the%20subject%2C%20learning%20roadmap%20and%20expectations/Lesson-explanation.md)
- [2026-10-09 16:30 P01 - 23-313 SW](../../2026.10.09/16.30-17.50_23-313_P01_Course%20introduction%20workshop%20and%20project%20baseline/Lesson-explanation.md)

**Scheduling flag:** OVERLAP. The calendar entry is preserved; the university must clarify the overlapping delivery/purpose.
