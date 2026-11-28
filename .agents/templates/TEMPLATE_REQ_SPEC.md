# Single Requirement Specification

> Canonical schema for documenting a single requirement. Every documented requirement MUST be rendered using this structure.

```markdown
| **Document Control** | |
| :--- | :--- |
| **Requirement ID:** | [e.g., REQ-FUNC-001] |
| **Requirement Title:** | [Brief, descriptive title] |
| **Version:** | [e.g., 1.0] |
| **Date:** | [YYYY-MM-DD] |
| **Author:** | [requirements analyst] |
| **Elicitation Technique(s) Used:** | [e.g., Stakeholder Interview + Requirements Workshop] |

#### 1. Requirement Definition
* **EARS Statement:**
  [Rendered in one of the five EARS patterns. Example: "WHEN a buyer completes payment via iyzico, the order service SHALL confirm the transaction within 3 seconds."]
* **Rationale / Business Justification:**
  [Why this requirement exists and which business goal/KPI it satisfies.]

#### 2. Classification and Prioritization
* **Requirement Type:** [Business | User | Functional | Non-Functional (Performance/Security/Reliability/Usability/Maintainability) | Interface | Constraint | Agile/User Story]
* **Priority (MoSCoW):** [Must Have | Should Have | Could Have | Won't Have]
* **Status:** [Draft | Under Review | Approved | Implemented | Verified | Deferred]

#### 3. Quality Gate (ISO/IEC/IEEE 29148 Nine Characteristics)
| C1 Necessary | C2 Appropriate | C3 Unambiguous | C4 Complete | C5 Singular | C6 Feasible | C7 Verifiable | C8 Correct | C9 Conforming |
| :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: |
| Pass/Fail | Pass/Fail | Pass/Fail | Pass/Fail | Pass/Fail | Pass/Fail | Pass/Fail | Pass/Fail | Pass/Fail |

* **Ambiguity Scan Result:** [Clean | Flagged terms found and resolved: list them]

#### 4. Validation and Acceptance
* **Acceptance Criteria:**
  * *Criterion 1:* [Given ... When ... Then ...]
  * *Criterion 2:* [Specific quantitative or functional check.]
* **Testability / Verification Method:** [Automated Unit Test | Integration Test | UAT | Inspection | Demonstration]

#### 5. Context and Constraints
* **Assumptions:** [Assumptions specific to this requirement.]
* **Constraints:** [Technical, security, or business constraints.]
* **Dependencies:** [Prerequisite requirement IDs or external system availability.]

#### 6. Traceability and Metadata
* **Source / Elicitor:** [Stakeholder name, document, or issue ID.]
* **Upstream Traceability:** [Parent Goal ID, Feature ID, or Business Objective ID.]
* **Downstream Traceability:** [Module ID, API Route, DB Schema, or Test Case ID.]
* **Conflicts / Overlaps:** [Cross-references or potential rule conflicts.]

#### 7. Approvals
| **Role** | **Name** | **Signature / Approval** | **Date** |
| :--- | :--- | :--- | :--- |
| **Business Sponsor** | | Approved | YYYY-MM-DD |
| **Technical Lead** | | Approved | YYYY-MM-DD |
| **Requirements Analyst** | requirements analyst | Approved | YYYY-MM-DD |
```
