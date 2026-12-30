# Backend Engineering

## System Design

### Monoliths and Microservices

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

### Event-Driven Architecture

An **event** records something that happened, such as `OrderPlaced`. A **publisher** sends the event to a topic. A **message broker** delivers a copy to each matching subscription, so several **subscribers** can react independently.

```text
Order service ──► OrderPlaced topic ──┬──► Inventory service     → Reserve stock
                                     ├──► Notification service  → Notify the seller
                                     └──► Analytics service     → Update sales totals
```

### Publish/Subscribe and Work Queues

Each subscription gets its own copy of the event. Within the notification subscription, several workers can share a work queue. One worker handles each email job at a time.

<br>

## API Design

### REST API

| Method | Purpose |
|---|---|
| GET | Retrieve data |
| POST | Create a resource |
| PUT | Replace a resource |
| PATCH | Update part of a resource |
| DELETE | Remove a resource |

### gRPC

gRPC defines service methods and typed messages, usually in Protocol Buffers, and generates client and server code. It supports unary calls and streaming over HTTP/2. For example, internal services can use a typed `GetOrder` call or stream order updates. HTTP/JSON is often easier for public clients to consume and inspect. [gRPC core concepts](https://grpc.io/docs/what-is-grpc/core-concepts/)

### Idempotent Order Creation

Define the request, response, and failure behavior. Scope the idempotency key to the caller and enforce uniqueness in the database. Store the request identity and outcome with the order so a retry can return the original result. Explain how concurrent retries and a timeout after commit are handled.

<br>

## Security

### Authentication and Authorization

Authentication verifies identity. Authorization checks permissions for the requested action and resource. A signed-in user can still receive 403 when they request an order they do not own.

### Input Validation and Data Protection

Validate the shape and range of inputs on the server and use parameterized queries for database calls. Use HTTPS for transport, keep secrets out of source code, and store passwords using a salted password hashing algorithm.

### Server-Side Sessions and Signed Access Tokens

With a server-side session, the client holds an opaque ID and the server looks up session state. Revocation can be immediate. With a signed access token, services can verify claims locally, but immediate revocation usually needs extra state or a short expiry to limit exposure.

<br>

## Concurrency and Rate Limiting

### Concurrency and Parallelism

Concurrency lets multiple tasks make progress during overlapping time periods. Parallelism runs multiple tasks simultaneously.

### Race Conditions

If two checkout requests both see one item in stock, both may try to sell it. Make the stock check and decrement atomic.

```sql
UPDATE inventory
SET stock = stock - 1
WHERE product_id = ? AND stock > 0;
```

Check the affected row count. If no row changed, the request did not reserve an item.

### Rate Limiting and Queue Capacity

Bound concurrency and queue sizes. A token bucket rate limiter allows a short burst while enforcing a sustained request rate. When capacity runs out, reject or defer work according to what the caller can safely retry.

<br>

## Caching and Redis

### Cache-Aside

Read Redis first. On a miss, read the database and cache the result with a time to live (TTL). After committing a write, invalidate the affected key. [Redis cache-aside](https://redis.io/docs/latest/develop/use-cases/cache-aside/)

### Cache Stampedes

When a popular key expires, many requests can miss and hit the database together. Coalesce concurrent refreshes for that key. Add small random offsets to TTLs to avoid many keys expiring at once.

### Expiration and Eviction

Expiration removes a key after its TTL. Eviction removes keys under memory pressure according to the configured policy. The application should be able to handle a cache miss in either case.

<br>

## Testing

### Test Levels

Unit-test a price calculation in isolation. Integration-test order creation against a test database. End-to-end test checkout through the running application. Each level covers a different failure mode and has a different runtime and maintenance cost.




