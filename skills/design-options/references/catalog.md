# Where to find candidates

This is a list of **where to look**, grouped by the problem a design must solve. It is not
a citation. Read the page this session before citing it. URLs confirmed reachable by search
on 2026-11-30.

## Catalogs

- Azure Architecture Center — Cloud Design Patterns, grouped by Well-Architected pillar,
  each with problem, considerations and trade-offs:
  https://learn.microsoft.com/azure/architecture/patterns
- AWS Well-Architected Framework, reliability pillar best practices (REL…):
  https://docs.aws.amazon.com/wellarchitected/latest/framework/
- Amazon Builders' Library (how Amazon runs it, with the failures behind it):
  https://aws.amazon.com/builders-library/
- microservices.io pattern list (outbox, saga, API gateway, database per service).

## By problem

- **Calling something that can fail or be slow:** timeouts, capped backoff with jitter,
  retry at one layer only (Builders' Library "Timeouts, retries, and backoff with jitter"),
  circuit breaker, bulkhead, dependency isolation (Builders' Library "Dependency isolation").
- **Repeated or duplicate requests:** idempotency tokens (Builders' Library "Making retries
  safe with idempotent APIs", Well-Architected REL04-BP04).
- **Degrading instead of failing:** graceful degradation (Well-Architected REL05-BP01),
  against Builders' Library "Avoiding fallback in distributed systems". Present both.
- **Load spikes:** queue-based load leveling, rate limiting, competing consumers.
- **Keeping data consistent across services:** transactional outbox, saga, CQRS, event
  sourcing, cache-aside.
- **Overall structure:** monolith, modular monolith, hexagonal, microservices,
  event-driven.
- **Changing what others depend on:** expand/contract schema changes, versioned APIs,
  rollback safety (Builders' Library "Ensuring rollback safety during deployments").
