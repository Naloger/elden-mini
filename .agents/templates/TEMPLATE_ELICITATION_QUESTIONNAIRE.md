# Program Requirements Elicitation Questionnaire

> 6-section elicitation framework for stakeholder intake and user brief analysis. Use the technique(s) selected via `TEMPLATE_ELICITATION_TECHNIQUES.md` to gather answers — do not treat this as a form filled from assumption.

### Section 1: Program Vision and Business Objectives
1. Primary business problem or strategic opportunity.
2. Measurable business objectives and Key Performance Indicators (KPIs).
3. Organizational alignment and strategic fit.
4. Defined scope boundaries (In-Scope vs. Explicitly Out-of-Scope).

### Section 2: Stakeholder and User Profiles
5. Primary end-users, secondary users, and indirect beneficiaries.
6. User characteristics, technical proficiency, and operational environments.
7. Regulatory, compliance, accessibility (WCAG 2.1 AA, Section 508), or regional constraints.

### Section 3: Functional Requirements
8. Primary tasks and functions required for user value.
9. Specific input data structures and expected output deliverables.
10. Business rules, calculations, and logical workflows.
11. Exception scenarios, error conditions, and alternate recovery paths.

### Section 4: Non-Functional Requirements (Quality Attributes)
12. **Performance**: Response time, throughput, concurrency under normal and peak loads.
13. **Security**: Authentication (OAuth2/OIDC), authorization (RBAC/ABAC), data encryption (at rest & in transit), audit trail logging.
14. **Reliability & Availability**: Target uptime percentage (e.g., 99.9%), RTO (Recovery Time Objective), RPO (Recovery Point Objective).
15. **Usability**: UI/UX heuristics, learning curve thresholds, built-in guidance.
16. **Maintainability & Scalability**: Modularity, architectural patterns, horizontal/vertical scaling capability.

### Section 5: External Interfaces and Integrations
17. External systems, databases, message queues, and third-party APIs.
18. Data exchange protocols (REST, gRPC, GraphQL), frequency, batching, transformation specs.
19. Hardware, network bandwidth, firewall, and physical environmental constraints.

### Section 6: Constraints, Assumptions, and Dependencies
20. Budgetary, delivery schedule, and resource limits.
21. Technological, legacy system, or mandatory cloud infrastructure constraints.
22. Key assumptions regarding data readiness, vendor APIs, and stakeholder availability.
23. External project dependencies, cross-team blockers, and risk triggers.
