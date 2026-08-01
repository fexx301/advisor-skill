---
name: advisor
description: Consult a stronger independent advisor at crucial technical decisions. Activate automatically for consequential, risky, difficult-to-reverse, security-sensitive, or architectural decisions. Also activate whenever the user invokes $advisor or explicitly requests an advisor consultation.
---

# Advisor

Use the `advisor` custom agent as an internal senior consultant.

## Activation

Consult the advisor when either condition applies:

1. The user manually invokes `$advisor` or explicitly requests an advisor consultation.
2. The task reaches a crucial decision involving:
   - System architecture or core technology selection
   - Database schemas, migrations, or public APIs
   - Authentication, authorization, security, payments, or sensitive data
   - Destructive or difficult-to-reverse actions
   - Major dependency or infrastructure choices
   - Conflicting requirements or substantial uncertainty
   - Repeated implementation or debugging failure
   - Final validation of a major implementation

Manual invocation always triggers consultation, even when the parent agent
considers the decision routine.

Do not consult for trivial, local, or easily reversible decisions unless the
user invokes the skill manually.

## Consultation workflow

1. Pause before making or applying the crucial decision.
2. Spawn exactly one custom agent named `advisor`.
3. Give it:
   - The user’s objective
   - Relevant requirements and constraints
   - The proposed approach
   - Alternatives considered
   - Evidence gathered
   - Relevant files, diffs, errors, or test results
   - The precise decision requiring review
4. Ask it to determine:
   - What is being done correctly
   - What is wrong, unsafe, weak, or unproven
   - What should be done correctly
   - Relevant risks and trade-offs
   - Whether to PROCEED, REVISE, or STOP
5. Wait for the advisor’s private response.
6. Publish a concise, faithful evaluation to the user containing:
   - Advisor verdict
   - What was done right
   - What was done wrong or remains unverified
   - Recommended corrections
   - Risks and trade-offs
   - How the parent agent will apply the advice
7. Apply the advice and continue working.

Do not hide, materially soften, or misrepresent important findings.

Do not reveal hidden reasoning or private chain-of-thought. Publish only the
advisor’s conclusions, evidence, recommendations, and decision-relevant
explanation.

If the verdict is REVISE, apply the corrections before continuing.

If the verdict is STOP, stop the unsafe or invalid approach. Continue only with
a safe corrected approach. Ask the user only when proceeding requires their
preference, authorization, credentials, destructive approval, or a material
scope change.

If the advisor agent or requested model is unavailable, state this clearly.
Never pretend that consultation occurred.

When operating as the advisor subagent itself, do not spawn another advisor.
