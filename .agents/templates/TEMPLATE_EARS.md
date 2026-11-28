# EARS Requirement Syntax

> Canonical template for EARS (Easy Approach to Requirements Syntax) — Mavin, Wilkinson, Harwood & Novak, Rolls-Royce plc, RE'09 (2009).
> A constrained natural-language template that eliminates ambiguity, complexity, and vagueness defects found in free-text "shall" statements.

## General Template

`WHILE <precondition(s)>, WHEN <trigger>, the <system name> SHALL <system response>`

## The Five Patterns

1. **Ubiquitous** (always active, no trigger/precondition):
   `The <system name> SHALL <system response>`
   e.g., "The payment service SHALL encrypt all cardholder data at rest using AES-256."

2. **Event-Driven** (triggered by a discrete event):
   `WHEN <trigger>, the <system name> SHALL <system response>`
   e.g., "WHEN the user submits the checkout form, the order service SHALL create an order record within 2 seconds."

3. **State-Driven** (active only during a state):
   `WHILE <precondition>, the <system name> SHALL <system response>`
   e.g., "WHILE the vendor account is in `suspended` status, the marketplace SHALL reject new listing submissions."

4. **Optional Feature** (present only if a feature is included):
   `WHERE <feature is included>, the <system name> SHALL <system response>`
   e.g., "WHERE the multi-currency module is enabled, the pricing engine SHALL display prices in the buyer's local currency."

5. **Unwanted Behavior / Complex** (undesired event or combined conditions):
   `IF <unwanted trigger>, THEN the <system name> SHALL <system response>`
   e.g., "IF a license key activation attempt fails 5 consecutive times, THEN the licensing service SHALL lock the key and notify the vendor."

## Combination Rules

- Patterns may combine (e.g., state + event: `WHILE <precondition>, WHEN <trigger>, the <system> SHALL <response>`).
- A requirement with more than one trigger or more than one system name must be split.
