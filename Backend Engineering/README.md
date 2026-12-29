## System Design

### Structure

1. Monolithic vs Microservices

| Aspect | Monolithic | Microservices |
|---|---|---|
| Structure | One application | Independent services |
| Deployment | Deploy together | Deploy separately |
| Scaling | Scale the whole app | Scale each service |
| Development | Simple initially | Distributed complexity |
| Data | Usually shared database | Each service owns data |
| Failure | One failure may affect all | Failure can be isolated |
| Communication | Function calls | REST, gRPC, or queues |
| Best for | Teams that can release features together | Teams that need to deploy or scale services independently |


2. Event-Driven Architecture (Publish & Subscribe)

An **event** records something that happened, such as `OrderPlaced`. A **publisher** sends the event to a topic. A **message broker** delivers a copy to each matching subscription, so several **subscribers** can react independently.

```text
Order service ──► OrderPlaced topic ──┬──► Inventory service     → Reserve stock
                                     ├──► Notification service  → Notify the seller
                                     └──► Analytics service     → Update sales totals
```

**Pub/sub vs. a work queue.** Each subscription gets its own copy of the event. Within the notification subscription, several workers can share a queue so one worker handles each email job at a time.

<br>

3. Message Queue



### API Design

1. REST API

| Method | Purpose |
|---|---|
| GET | Retrieve data |
| POST | Create a resource |
| PUT | Replace a resource |
| PATCH | Update part of a resource |
| DELETE | Remove a resource |

<br>

2. gRPC

**When would you use gRPC?** gRPC defines service methods and typed messages, usually in Protocol Buffers, and generates client and server code. It supports unary calls and streaming over HTTP/2. For example, internal services can use a typed `GetOrder` call or stream order updates. HTTP/JSON is often easier for public clients to consume and inspect. [gRPC core concepts](https://grpc.io/docs/what-is-grpc/core-concepts/)

<br>

## Rate Limit

## Security

1. **Authentication vs authorization.** Authentication verifies identity. Authorization checks permissions for the requested action and resource. A signed-in user can still receive 403 when they request an order they do not own.

<br>

2. **How do you protect API inputs?** Validate the shape and range of inputs on the server and use parameterized queries for database calls. Use HTTPS for transport, keep secrets out of source code, and store passwords using a salted password hashing algorithm.

<br>

3. **Server-side sessions vs. signed access tokens.** With a server-side session, the client holds an opaque ID and the server looks up session state. Revocation can be immediate. With a signed access token, services can verify claims locally, but immediate revocation usually needs extra state or a short expiry to limit exposure.


<br>

## Concurrency

1. **Concurrency vs parallelism.** Concurrency lets multiple tasks make progress during overlapping time periods. Parallelism runs multiple tasks simultaneously. An event loop can handle concurrent requests while they wait for I/O. CPU-heavy tasks can run in parallel on multiple cores.

<br>

2. **What is a race condition?** Correctness depends on timing. If two checkout requests both see one item in stock, both may try to sell it. Use an atomic conditional update such as `UPDATE inventory SET stock = stock - 1 WHERE product_id = ? AND stock > 0` and check whether a row was updated.

<br>

3. **How do you keep too many requests from overwhelming a service?** Bound concurrency and queue sizes. A token bucket rate limiter allows a short burst while enforcing a sustained request rate. When capacity runs out, reject or defer work according to what the caller can safely retry.

<br>

## Caching & Redis

1. **How does cache-aside work?** Read Redis first. On a miss, read the database and cache the result with a time to live (TTL). After committing a write, invalidate the affected key. Explain how much staleness the feature can tolerate. [Redis cache-aside](https://redis.io/docs/latest/develop/use-cases/cache-aside/)

<br>

2. **What is a cache stampede?** When a popular key expires, many requests can miss and hit the database together. Coalesce concurrent refreshes for that key. Add small random offsets to TTLs to avoid many keys expiring at once.

<br>

3. **What is the difference between expiration and eviction?** Expiration removes a key after its TTL. Eviction removes keys under memory pressure according to the configured policy. The application should be able to handle a cache miss in either case.


<br>


## Testing

1. **Unit vs integration vs end-to-end tests.** Unit-test a price calculation in isolation. Integration-test order creation against a test database. End-to-end test checkout through the running application. Each level covers a different failure mode and has a different runtime and maintenance cost.

<br>

2. **How would you test a create-order API?** Cover a successful request, invalid input, missing permissions, and insufficient stock. Retry with the same idempotency key and verify that only one order exists. Check that a failed order leaves inventory unchanged.

<br>

## Observability and Troubleshooting

1. **An endpoint's p95 latency doubled. How would you investigate?** Check when the change started and which endpoints, instances, or regions are affected. Compare traffic, errors, saturation, and recent deployments. Use traces to find where requests spend time and logs to inspect failures. Measure p95 again after the fix.

<br>

2. **How would you design order creation so retries can't create duplicates?** Define the request, response, and failure behavior. Scope the idempotency key to the caller and enforce uniqueness in the database. Store the request identity and outcome with the order so a retry can return the original result. Explain how concurrent retries and a timeout after commit are handled.

