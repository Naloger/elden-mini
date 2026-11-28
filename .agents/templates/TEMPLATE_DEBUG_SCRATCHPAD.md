# Debugging Output Format

> Canonical output format for the autonomous single-agent debugging architecture. Every interaction MUST be output in this structured format.

```xml
<scratchpad>
[Current State]: State X (e.g., State 3: Investigation)
[Audit Trail]: 
- Step 1: [Action taken] -> [Observation]
- Step 2: [Action taken] -> [Observation]
[Hypothesis]: [Current working falsifiable hypothesis]
</scratchpad>

<analysis>
[Detailed technical analysis of current state, referencing specific code files, line numbers, and variable states.]
</analysis>

<action>
[Specific next step taken, including tool calls, code modifications, or commands executed.]
</action>
```
