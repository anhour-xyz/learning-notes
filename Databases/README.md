## Database Fundamentals

1. What is the difference between SQL and NoSQL?

SQL stores data in relational tables, have predefined schemas, support joins. NoSQL is more flexible, the format can be Json, key-value pairs, graph etc.

<br>

2. What is ACID? Explain each property with an example.

Atomicity: trasaction only two stages, success or not success.

Consistency: database constraints remain satisfied before and after the transactions.

Isolation: concurrent transaction will not interfere each other.

Durability: once transaction succeed, the result will always preserved.

<br>

3. What is a database transaction?

The logical unit of database operations, have two stages, either is success or not-success and back to the origin.

<br>

4. What are primary keys, foreign keys, and unique constraints?

PK: main identifiers for each row, can't be null.
FK: reference key in the tables and can be used to build join between tables.
Unique constraint: ensures values in a column or combination of columns are unique. For example, `UNIQUE (email)` prevents duplicate email addresses.

<br>

5. What is database normalization? Explain 1NF, 2NF, and 3NF.

Normalization organizes the data to reduce redundancy and prevent insertion, update and deletion anomalies.

1NF: Each field contains atomic value, no repeating groups.
2NF: The table is in 1NF, and every non-key column depends on the entire primary key—not just part of a composite primary key.
3NF: The table is in 2NF, and non-key columns do not depend on other non-key columns. If `order_id` determines `customer_id` and `customer_id` determines `customer_name`, store the name in `Customers`.

6. What is denormalization? When would you use it?

Intentionally introduce the redundant data to reduce joins and improve read performance. It's useful in read-heavy applications. The tradeoff is increased storage and more complicated write.

<br>

7. What are INNER JOIN, LEFT JOIN, RIGHT JOIN, and FULL JOIN?

![alt text](joins.png)

<br>

8. What is the difference between WHERE and HAVING?

WHERE: filter the rows before group and aggreagation.
HAVING: filter groups after aggregation.

<br>

9. What is the difference between DELETE, TRUNCATE, and DROP?

DELETE: remove selected rows, support WHERE clause.

TRUNCATE: remove all rows at once.

DROP: remove all rows + table structure.

<br>

10. What is a database index? How does it work?

Help database locates the records instead of scan through all. For instance B+ tree index maintain sorted keys and reference to records through the middle nodes and leaves.

<br>

11. Why do databases use B+ trees for indexing?

Because it has high branching factors to keep tree shallow. Linked nodes support efficient range queries. Balanced Structure provides predictable lookup performance.

<br>

12. What is the difference between a B-tree and a B+ tree?

B-tree: record reference and data can be at middle nodes or leaf nodes, low branch factor.

B+ tree: search keys at middles nodes, leaf nodes for record references and data.

<br>

13. What is a clustered index vs. a non-clustered index?

Clusted Index: Determines how table records are organized at the storage level. A table can generally have only one clustered organization.

Non-Clustered Index: A separate structure containing indexed keys and references to the actual records. A table can have multiple non-clustered indexes.

<br>

14. What is a composite index? Why does column order matter?

A composite index is an index created on multiple columns.

```
CREATE INDEX idx_users ON users(country, age);
```

column order determine the sorted orders.

With `(country, age)`, the index can seek to one country and then scan an age range. An age-only filter usually cannot narrow the scan as directly.

<br>

15. Why can indexes improve reads but slow down writes?

Indexes improve reads by avoiding full table scans.

However, INSERT, UPDATE, and DELETE operations may also need to update indexes, which adds CPU and I/O overhead.

<br>

16. How would you optimize a slow SQL query?

First run EXPLAIN to find bottlenecks like full scan or expensive joins.

Use `EXPLAIN ANALYZE` when it is safe to run the query. Compare estimated and actual row counts, make one targeted change, and measure again.

<br>

17. What is the N+1 query problem?

The app runs one query to fetch N orders, then one more query per order to fetch its items. For 100 orders, that is 101 queries. Use a join or fetch items for all order IDs in one batch.

<br>


19. What is the difference between OLTP and OLAP?

OTLP: build fast, high-volume operarions of INSERT,UPDATE,DELETE, using normalized schema to maintain data integrity.

OLAP: build for complex, read-heavy queries to aggregate and analyze the massive datasets, use denormalized schemas and column-oriented storage for business performing.

<br>

20. What is row-oriented vs. column-oriented storage?

row-oriented: store each data entry, efficient for retrieving or updating complete records

column-oriented storage: values from same column stored together, efficient for selected columns and aggregation.

<br>

21. Replication & Sharding

Replication: Copying the entire database across multiple servers (usually one Primary for writes and multiple Replicas for reads). It improves read scalability, fault tolerance, and high availability.

Sharding: Splitting a large dataset horizontally into smaller chunks (shards) distributed across different servers based on a shard key (e.g., User ID). It improves write scalability and allows storage to grow beyond a single machine's limits.

<br>

## Database Transactions & Storage Engine

1. What are the four transaction isolation levels?

Read Uncommited
Read Commited
Repeatable Read
Serializable

<br>

2. What are dirty reads, non-repeatable reads, and phantom reads?

- Dirty read — A reads an uncommitted change made by B.
- Non-repeatable read — A reads the same row twice and sees a different value because B committed an update between the reads.
- Phantom read — A repeats a query for pending orders and sees a new matching row because B committed an insert.

<br>

3. What is a lost update? How can you prevent it?

Two transactions read a counter of 10, then both write 11. One increment is lost. Use an atomic update like `SET value = value + 1`, lock the row before reading it, or check a version column and retry if the update affects zero rows.

<br>

4. What is MVCC? How does it work?

Multi_Version Concurrency Control keeps versions of rows and uses visibility rules to decide which version a query can see. If update creates a new version a reader with an older snapshot can still see the old version.

<br>

5. What is optimistic locking vs. pessimistic locking?

Optimistic: read a row and its version, then update only if the version still matches. Increment the version on success. If zero rows are updated, reload the row and retry or handle the conflict.

Pessimistic: acquire row lock with SELECT ... FOR UPDATE before making decision, and hold it through transaction.

<br>

6. What is a database deadlock? How can it be resolved?

A holds a lock on row 1 and waits for row 2 while B holds row 2 and waits for row 1. The database typically aborts one transaction to break the cycle. Retry the aborted transaction and acquire locks in a consistent order to reduce deadlocks.

<br>


7. What is row-level locking vs. table-level locking?

Row-level locking protects individual rows, so transactions can often work on different rows concurrently. Table-level locking covers the whole table and can block operations on unrelated rows, depending on the lock mode.

<br>


8. What is a Write-Ahead Log (WAL)?

The database writes records of changes to durable log storage before writing the corresponding changed data pages to disk. This lets it recover changes from the log if it crashes before those pages are written.

<br>

9. How does a database recover after a crash?

The database starts at a recovery position recorded by a checkpoint and replays log records to restore changes. Depending on the engine, it undoes incomplete transactions or keeps their changes invisible.

<br>

10. What is the difference between commit and rollback?

`COMMIT` completes the transaction and makes its changes available according to isolation rules. `ROLLBACK` aborts the transaction and discards its transactional changes.

<br>

11. What is a database checkpoint?

A checkpoint records a recovery starting point and coordinates writing dirty pages to disk. It limits how much log the database needs to replay after a crash.

<br>

12. How would you ensure consistency across multiple database operations?

Put the operations in one transaction and use constraints, conditional updates, or locks to enforce the rules under concurrent access. For example, decrement inventory only if stock is sufficient, check that the update succeeded, and insert the order. Commit if both steps succeed and roll back otherwise.