# Processed results

This directory contains sanitized datasets and analyses that can be shared
without exposing cloud-account identifiers, state, credentials, or local
machine paths.

| File | Scope |
|---|---|
| `comparison.csv` | Supporting AWS baseline dataset: three successful complete trials per tool plus the retained incomplete pilot row. |
| `analysis.md` | Supporting analysis of the original AWS baseline. It is intentionally a three-trial result and is not the final enterprise comparison. |
| `enterprise-comparison.csv` | Trial-level enterprise-lite audit dataset, including the 10 successful complete observations per tool and documented excluded attempts. |
| `enterprise-10-trial-summary.md` | Authoritative final enterprise-lite medians, ranges, reliability results, exclusion rules, and same-commit sensitivity check. |

The principal thesis performance result is the ten-trial enterprise-lite
summary. The smaller baseline dataset is retained for development traceability
and as supporting context for the direct state-handoff case.
