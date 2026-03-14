# lex-confabulation

**Level 3 Leaf Documentation**
- **Parent**: `/Users/miverso2/rubymine/legion/extensions-agentic/CLAUDE.md`
- **Gem**: `lex-confabulation`
- **Version**: 0.1.0
- **Namespace**: `Legion::Extensions::Confabulation`

## Purpose

Tracks cognitive claims — assertions made with confidence — and monitors confabulation risk: the gap between confidence and actual evidence strength. A claim with high confidence but low evidence is at risk of confabulation (the cognitive phenomenon of producing plausible but false narratives to fill memory gaps). The system identifies high-risk claims, tracks verification status, and provides calibration metrics for epistemic hygiene.

## Gem Info

- **Gemspec**: `lex-confabulation.gemspec`
- **Require**: `lex-confabulation`
- **Ruby**: >= 3.4
- **License**: MIT
- **Homepage**: https://github.com/LegionIO/lex-confabulation

## File Structure

```
lib/legion/extensions/confabulation/
  version.rb
  helpers/
    constants.rb               # Claim types, risk labels, decay/threshold constants
    claim.rb                   # Claim class — one asserted cognitive claim
    confabulation_engine.rb    # ConfabulationEngine — claim registry with calibration
  runners/
    confabulation.rb           # Runner module — public API
  actors/
    decay.rb                   # Actor::Decay — fires confabulation_report every 300s
  client.rb
```

## Key Constants

| Constant | Value | Meaning |
|---|---|---|
| `MAX_CLAIMS` | 500 | Ring buffer; oldest pruned on insert |
| `CONFABULATION_THRESHOLD` | 0.6 | `confabulation_risk >= this` = high risk claim |
| `EVIDENCE_DECAY` | 0.02 | Defined, not used by the engine currently |

`CLAIM_TYPES`: `[:factual, :causal, :explanatory, :predictive, :autobiographical]`

Risk labels (by `confabulation_risk = confidence - evidence_strength`): `0.0..0.2` = `:minimal`, `0.2..0.4` = `:low`, `0.4..0.6` = `:moderate`, `0.6..0.8` = `:high`, `0.8..1.0` = `:extreme`

## Key Classes

### `Helpers::Claim`

One asserted cognitive claim.

- `confabulation_risk` — `(confidence - evidence_strength).clamp(0.0, 1.0)` — positive gap between how confident the agent is and how much evidence backs the claim
- `verify!` — sets `@verified = true`; does not change confidence or evidence
- `mark_confabulated!` — sets `@confabulated = true`; flags the claim as identified confabulation
- `risk_label` — range-based lookup against `RISK_LABELS`
- Invalid claim types silently default to `:factual`
- Fields: `id` (UUID), `content`, `claim_type`, `confidence`, `evidence_strength`, `verified`, `confabulated`, `created_at`

### `Helpers::ConfabulationEngine`

Claim registry with calibration metrics.

- `register_claim(content:, claim_type:, confidence:, evidence_strength:)` — prunes oldest claim first when at `MAX_CLAIMS`; invalid types default to `:factual`
- `verify_claim(claim_id:)` — returns `{ found: false }` or `{ found: true, verified: true }`
- `flag_confabulation(claim_id:)` — returns `{ found: false }` or `{ found: true, confabulated: true }`
- `high_risk_claims` — claims with `confabulation_risk >= CONFABULATION_THRESHOLD`
- `verified_claims` — claims where `verified == true`
- `confabulation_rate` — ratio of flagged-confabulated claims to total
- `average_calibration` — `1.0 - mean_abs_gap` — gap is `|confidence - evidence_strength|`; high calibration = confidence tracks evidence well
- `confabulation_report` — `{ total_claims:, high_risk_claims:, verified_claims:, confabulated_claims:, confabulation_rate:, average_calibration:, overall_risk:, risk_label: }`
- `prune_if_needed` — deletes oldest (by `created_at`) when at cap

## Runners

Module: `Legion::Extensions::Confabulation::Runners::Confabulation`

| Runner | Key Args | Returns |
|---|---|---|
| `register_claim` | `content:`, `claim_type:`, `confidence:`, `evidence_strength:` | Claim `to_h` directly (no `success:` wrapper) |
| `verify_claim` | `claim_id:` | `{ found:, claim_id:, verified: }` or `{ found: false }` |
| `flag_confabulation` | `claim_id:` | `{ found:, claim_id:, confabulated: }` or `{ found: false }` |
| `confabulation_report` | — | full report hash (no `success:` wrapper) |
| `high_risk_claims` | — | `{ claims:, count: }` |
| `confabulation_status` | — | `{ engine: { claim_count:, confabulation_rate:, average_calibration: } }` |

No `engine:` injection keyword. Engine is a private memoized `@confabulation_engine`.

## Actors

`Actor::Decay` — extends `Legion::Extensions::Actors::Every`

- Fires `confabulation_report` every **300 seconds**
- `run_now?: false`, `use_runner?: false`, `check_subtask?: false`, `generate_task?: false`
- Despite the name `Decay`, the actor calls `confabulation_report` not any decay method — it is a monitoring actor, not a maintenance actor
- `EVIDENCE_DECAY` constant is defined but there is no active evidence decay logic in the current implementation

## Integration Points

- `register_claim` should be called when the agent makes an assertion that could later be verified
- `flag_confabulation` should be called when evidence contradicts a previously registered claim
- `average_calibration` provides an epistemic confidence metric that `lex-consent` or `lex-governance` can use to gate autonomous actions
- `high_risk_claims` surfaces claims that warrant verification before acting on
- Pairs with `lex-memory` — confabulated claims should trigger memory revision of related traces
- All state is in-memory per `ConfabulationEngine` instance

## Development Notes

- `register_claim` returns `claim.to_h` directly — unlike most runners that return `{ success:, ... }`; the runner does not add a `success:` key
- `confabulation_report` also returns the report hash directly without a `success:` wrapper
- `EVIDENCE_DECAY = 0.02` is defined but unused — there is no evidence decay logic in the current implementation
- `prune_if_needed` removes the oldest by `created_at`, not the lowest confidence or highest risk
- The `Decay` actor is misleadingly named — it monitors by calling `confabulation_report`, not by applying decay to claims
