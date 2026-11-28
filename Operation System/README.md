# Operating Systems Interview Notes

For each question, explain what the application sees, what the kernel does, and one practical example or tradeoff. The commands and platform-specific examples use Linux.

<br>

## Contents

[OS fundamentals](#os-fundamentals) · [Processes and scheduling](#processes-and-scheduling) · [Concurrency and synchronization](#concurrency-and-synchronization) · [Virtual memory](#virtual-memory) · [Filesystems and storage](#filesystems-and-storage) · [I/O and IPC](#io-and-ipc) · [Linux troubleshooting](#linux-troubleshooting) · [Mock interview](#mock-interview)

<br>

## OS fundamentals

### 1. What is a process, and what is a thread?

A **process** is a running instance of a program with a virtual address space and resources such as open file descriptors. A **thread** is an execution context within a process. Each thread has its own program counter, registers, and stack. Threads in a process share its address space and typically its open file descriptors.

A web server can use several threads to handle concurrent requests while sharing an in-memory cache. That shared state needs synchronization. Separate processes give stronger memory isolation and usually exchange data through IPC.

<br>

### 2. What does the operating system do?

The OS manages CPU time, memory, devices, and persistent storage. It provides abstractions such as processes, files, sockets, and virtual memory. The kernel enforces protection boundaries so an ordinary application cannot directly access another process's memory or arbitrarily control hardware.

<br>

### 3. User mode vs. kernel mode. How does a system call work?

User mode restricts privileged operations. A system call deliberately transfers control to a kernel entry point, where the kernel checks arguments and permissions, performs the operation, and returns a result. For example, `read(fd, buffer, size)` asks the kernel to read from an open resource. A library function can run entirely in user space. Entering kernel mode also does not necessarily switch to another thread.

<br>

### 4. How do interrupts, exceptions, and system calls differ?

A hardware interrupt is typically asynchronous to the currently executing instruction, such as a network device reporting completion. An exception is synchronous to an instruction, such as a page fault. A system call is a deliberate request from a program to the kernel. All transfer control to a handler.

<br>

## Processes and scheduling

### 1. What are the common process states?

In a simplified model, a **ready** task can run but is waiting for CPU time, a **running** task is executing, and a **blocked** task is waiting for an event such as I/O. A blocked task becomes ready when the event completes. Linux tools expose more detailed states, including `R` for running or runnable and `Z` for zombie.

<br>

### 2. What do fork, exec, and wait do?

On Unix-like systems, `fork()` creates a child. Both continue after the call, with a return value of zero in the child and the child's PID in the parent. Linux uses copy-on-write to avoid immediately copying all private memory pages. A successful `exec` replaces the current process image and keeps the PID. `wait()` or `waitpid()` lets the parent collect a child's termination status. A shell commonly forks, has the child exec the requested program, and waits for foreground commands. [Linux fork manual](https://man7.org/linux/man-pages/man2/fork.2.html)

<br>

### 3. Zombie vs. orphan process

A zombie has exited but still has an entry with its termination status because its parent has not collected it. An orphan is a child whose parent exits first. On Linux it is reparented to an appropriate subreaper or init process. If a server accumulates zombies, inspect how the parent handles child exit.

<br>

### 4. What is a context switch?

The kernel saves one task's execution state and restores another's. A switch between processes can also involve changing address spaces. Scheduling work and loss of cache or translation locality can add overhead. A switch can happen after a time slice expires, a task blocks, or a higher-priority task becomes runnable.

<br>

### 5. How do common scheduling algorithms trade off responsiveness and throughput?

**FCFS** runs tasks in arrival order and can make short tasks wait behind a long one. **Round robin** rotates runnable tasks after a time slice. Smaller slices can improve responsiveness at the cost of more switching. **Shortest remaining time** favors short jobs when their remaining work can be estimated, but long jobs can starve. **Priority scheduling** favors higher-priority work. Aging can raise the priority of tasks that have waited a long time. These are textbook models. Production schedulers combine policies and mechanisms.

**Worked example.** A needs 5 ms and B needs 1 ms. Both arrive together with A first. FCFS finishes B at 6 ms. Round robin with a 2 ms slice finishes B at 3 ms, ignoring switch overhead.

<br>

### 6. Concurrency vs. parallelism. Is a bigger thread pool always faster?

Concurrency allows tasks to make progress during overlapping periods. Parallelism executes tasks at the same instant on different execution resources. For CPU-bound work, a very large pool can add contention and switching. For I/O-bound work, extra concurrency can overlap waits, until a dependency or resource limit becomes the bottleneck. Measure throughput and tail latency when choosing a pool size.

<br>

## Concurrency and synchronization

### 1. What is a race condition?

The result depends on the order of concurrent operations. For example, two threads both read a counter at 10 and each writes 11, losing one increment. Use a mutex around the entire read-modify-write operation or a suitable atomic increment. A **data race** has a narrower meaning in languages such as C and C++. It involves conflicting unsynchronized accesses, at least one of which is a write.

<br>

### 2. When do you use a mutex, semaphore, condition variable, or spinlock?

A **mutex** protects a critical section with ownership. A **counting semaphore** manages permits, such as access to a pool of ten connections. A **condition variable** lets threads sleep until shared state may have changed. Wait in a loop that checks the predicate while holding the associated mutex. A **spinlock** repeatedly checks the lock and can make sense for very short waits when sleeping would cost more.

**Worked example.** In a bounded producer-consumer queue, protect the queue with a mutex. Producers wait while it is full, consumers wait while it is empty, and each side signals when its change may let the other proceed.

<br>

### 3. What is deadlock, and how do you prevent it?

Deadlock occurs when participants wait indefinitely for resources held by one another. The classic necessary conditions are **mutual exclusion**, **hold and wait**, **no preemption**, and **circular wait**. If A locks resource 1 and waits for 2 while B holds 2 and waits for 1, both are stuck. A consistent global lock order breaks circular wait. Other approaches include avoiding nested locks or detecting a cycle and aborting work that can be retried.

<br>

### 4. Starvation, livelock, and priority inversion

**Starvation** means a task keeps waiting while others make progress. In **livelock**, tasks keep responding to each other but complete no work, such as two workers repeatedly backing off in sync. With **priority inversion**, a high-priority task waits for a lock held by a low-priority task, which medium-priority work can prevent from running. Priority inheritance can let the lock holder run long enough to release it.

<br>

## Virtual memory

### 1. What is virtual memory, and what does the TLB cache?

A process uses virtual addresses. Page tables map virtual pages to physical frames and store permissions. The hardware memory management unit translates addresses, and the translation lookaside buffer (TLB) caches recent translations. A TLB miss can trigger a page-table lookup even when the page is already resident. Virtual memory enables isolation, controlled sharing, and demand paging. [Linux kernel memory concepts](https://docs.kernel.org/admin-guide/mm/concepts.html)

**Worked example.** With 4 KiB pages, the low 12 bits are the offset. Virtual address `0x1234` is on virtual page `0x1` at offset `0x234`. If that page maps to physical frame `0xA`, the resulting physical address is `0xA234`.

<br>

### 2. What happens on a page fault?

An access that cannot proceed under the current mapping traps into the kernel. If the access is valid, the kernel can allocate a page, resolve a copy-on-write mapping, or load data and retry the instruction. An invalid access can raise a signal such as `SIGSEGV`. On Linux, a minor fault is resolved without the I/O associated with bringing the page in, while a major fault requires I/O. [Linux kernel memory concepts](https://docs.kernel.org/admin-guide/mm/concepts.html)

<br>

### 3. Stack vs. heap

Each thread has a stack for call frames and automatic storage. Deep recursion or large local allocations can exhaust it. The heap supports dynamically allocated objects whose lifetime can extend across calls. Depending on the language, heap allocation is managed explicitly or by a runtime. Threads can access shared heap objects, so concurrent updates may need synchronization.

<br>

### 4. What is copy-on-write?

Two mappings can initially share physical pages. When a process writes a private copy-on-write page, the kernel creates a private copy for that writer. This helps after `fork()`, especially when the child soon calls `exec` and discards the inherited mappings. [Linux fork manual](https://man7.org/linux/man-pages/man2/fork.2.html)

<br>

### 5. How do page replacement, swap, and thrashing relate?

Under memory pressure, the kernel may reclaim clean file-backed pages and reload them later. Anonymous pages can be moved to swap if available. Textbook algorithms include FIFO, least recently used, and Clock, which approximates recency. If active working sets repeatedly exceed available memory, repeated reclaim and faults can dominate execution. This is **thrashing**. If memory cannot be reclaimed sufficiently, Linux may invoke an OOM killer. [Linux kernel memory concepts](https://docs.kernel.org/admin-guide/mm/concepts.html)

<br>

### 6. What are internal and external fragmentation?

**Internal fragmentation** is unused space inside an allocated unit, such as the unused portion of the last page in a mapping. **External fragmentation** means free space exists in separate chunks that cannot satisfy a contiguous allocation. Paging lets a contiguous virtual range map to noncontiguous physical frames.

<br>

## Filesystems and storage

### 1. What are file descriptors and inodes?

A file descriptor is a process-local integer handle used with operations such as `read` and `write`. It can refer to a regular file, socket, or pipe. In Unix-style filesystems, an inode represents a file and its metadata, such as ownership and permissions. Directory entries associate names with inode numbers. Descriptors duplicated with `dup()` can share an open file description, including its current offset.

<br>

### 2. Hard link vs. symbolic link. What happens when you delete an open file?

A hard link is another directory entry for the same inode. A symbolic link stores a pathname and can dangle if its target disappears. Unlinking a file removes a name. On Linux, if the last name is removed while a process still has the file open, it can keep accessing the file and its data can still occupy disk space until the remaining reference closes.

<br>

### 3. Does a successful write mean the data is durable?

A successful buffered `write()` can leave data in the kernel's page cache. `fsync(fd)` requests persistence of the file's data and needed metadata. When crash durability of a new or renamed directory entry matters, the containing directory may also need syncing. Check errors and consider the guarantees of the filesystem and storage device.

<br>

### 4. What do filesystem journaling and the page cache do?

A journaling filesystem records information needed to recover filesystem updates after a crash. The exact coverage depends on the filesystem and mode. The page cache holds file data in RAM to avoid repeated storage access and can hold dirty pages until writeback. Journaling and caching serve different purposes. For database transaction recovery, see the WAL notes. [Database study notes](../Databases/README.md)

<br>

## I/O and IPC

### 1. Blocking vs. non-blocking vs. asynchronous I/O

In **blocking I/O**, a call can wait until it can make progress. In **non-blocking I/O**, it returns promptly when it would have to wait, commonly with `EAGAIN` on Linux. With **asynchronous I/O**, the application submits an operation and receives its completion later. Readiness tells you when to try an operation. Completion tells you that a submitted operation finished.

<br>

### 2. How do select, poll, and epoll handle many sockets?

`select` and `poll` receive a set of descriptors to check on each call. Linux `epoll` maintains a registered interest set and reports ready events, which can help when many sockets are idle. Level-triggered notification remains available while the descriptor is ready. With edge-triggered notification, use non-blocking descriptors and drain available data until `EAGAIN` so unread data is not left waiting for an event that may never come. [Linux epoll manual](https://man7.org/linux/man-pages/man7/epoll.7.html)

<br>

### 3. How do processes communicate?

An anonymous **pipe** is a byte stream commonly used between related processes. A **Unix domain socket** supports local client-server communication. A **message queue** provides message boundaries. **Shared memory** avoids sending each payload through a separate IPC call, but both processes need a synchronization protocol. **Signals** report events such as a shutdown request. In `producer | consumer`, a pipe connects the producer's standard output to the consumer's standard input.

<br>

## Linux troubleshooting

### 1. A process is slow. Which commands would you use?

- **CPU and waits:** Use `top` to identify busy processes and `vmstat 1 5` to compare runnable tasks, CPU usage, and swap activity. Check whether the symptom is sustained.

<br>

- **Memory:** Use `free -h` and `ps -eo pid,comm,rss --sort=-rss` to check available memory and large resident processes. RSS can include shared pages.

<br>

- **Disk:** Compare `df -h`, `df -i`, and `du -sh DIRECTORY`. If a filesystem is full but directory usage looks small, check for deleted files still held open with `lsof +L1` if available.

<br>

- **System calls:** With appropriate permissions, `strace -f -p PID` shows what calls the process is making. An attached trace can add overhead. Start with metrics and logs if they already identify the bottleneck.

<br>

### 2. Why can a container be OOM-killed while the host has free RAM?

A memory cgroup can enforce a limit on the workload independently of the host's total RAM. Check the container's termination reason, usage, and limit. Namespaces isolate views of resources such as processes and networking, while cgroups account for and constrain resources such as CPU and memory. [Cloud study notes](../Cloud/README.md)

<br>

### 3. Why does a server return “too many open files”?

It may have reached its per-process file descriptor limit. Check the running process's limits in `/proc/PID/limits` and examine its descriptors under `/proc/PID/fd` if permitted. Check for a leak or an unexpectedly large number of live connections before raising the limit.

<br>

## Mock interview

### A web server handles 10,000 mostly idle connections. How would you design it?

Compare a thread per connection with an event loop. Explain how non-blocking sockets and readiness notifications let a small number of threads serve many idle connections. Move CPU-heavy work off the event loop, bound queues, and check descriptor limits. Explain where backpressure applies when a client reads slowly.

<br>

### Two requests update the same in-memory balance. How do you make it safe?

Draw the read-modify-write interleaving that loses an update. Explain what the critical section must include, and how you would handle an operation that touches two accounts. Acquire locks in a consistent order. If the service has multiple processes or instances, put the invariant in the shared data store with a transaction or atomic update.

<br>

### A Linux service is killed during a traffic spike. What evidence would you collect?

Check the exit reason and service or container logs. Compare process memory, cgroup usage, configured limits, and traffic at the time of failure. Distinguish a growing leak from a burst of concurrent work or a host-wide shortage. Reproduce the workload, change one factor, and compare memory and latency under the same load.
