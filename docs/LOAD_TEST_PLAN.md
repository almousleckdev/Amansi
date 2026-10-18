# Load test plan (draft, awaiting Project Owner approval)

Closes risk 13 in `RISK_REGISTER.md`. Nothing here is built or run yet.

## Why

Three flows scale with the number of riders and viewers rather than with orders: the rider uplink (one request every 4 seconds per delivering rider and every 30 seconds per idle rider), the live push to customers and vendors over WebSocket, and the dispatch polling by the rider app. None of them has been measured.

## Questions to answer

1. How many delivering riders can one backend instance serve before the p95 latency of `PUT /api/v1/driver/presence/location` exceeds 300 ms?
2. How long after a rider's fix is accepted does a subscribed customer receive it (p50, p95, p99)?
3. How many concurrent tracking sockets does one instance hold, and what is the memory and CPU cost per socket?
4. Does a second instance deliver to its own sockets through Redis pub/sub without loss or duplication?
5. What happens when Redis or Postgres slows down: do riders' requests fail fast, do sockets stay up?

## Scenarios

| Scenario | Load | Duration |
|---|---|---|
| Uplink only | 100, 300, 1,000 riders on a delivery, a fix every 4 s | 10 min each |
| Uplink and push | the same riders, 2 viewers each (customer and vendor) | 10 min each |
| Idle fleet | 3,000 online idle riders, a fix every 30 s | 10 min |
| Reconnect storm | 2,000 sockets dropped at once and reconnecting | until stable |
| Two instances | the 300-rider scenario across two backend instances | 10 min |

## Method

- Environment: staging (Railway) with production-sized Postgres and Redis, never production. Stripe in test mode. A dedicated set of test accounts created by a script, deleted afterwards.
- Tool: k6 for the HTTP traffic. The STOMP clients are a small script, because k6 has no STOMP: it opens the WebSocket, sends `CONNECT` with a ticket, subscribes, and records the time between the server-side `recordedAt` and the arrival. Riders' phone clocks and the test machine are the same machine, so the timing is not skewed.
- Measure: request latency and error rate (k6), the `dispatch.location.ignored` counter, JVM heap and CPU, Redis ops and memory, Postgres connections, socket count.
- A run fails if the error rate is above 0.5%, or p95 uplink latency above 300 ms, or p99 push delay above 2 s.

## Decisions needed from the Project Owner

- Approve the numbers above or give the real expected fleet size.
- Approve a staging window (the load will use real Railway resources and may be billed).
- Say whether the admin Live deliveries board should be included (it still polls).
