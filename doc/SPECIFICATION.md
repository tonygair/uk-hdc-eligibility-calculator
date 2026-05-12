# Specification — UK Home Detention Curfew (HDC) eligibility calculator

Plain-English reading of `src/hdc_eligibility.ads`.

## What this calculates

For a UK prisoner serving a determinate custodial sentence under the
post-CJA-2003 release regime, decide whether they are currently eligible
for **Home Detention Curfew** — supervised release under electronic
monitoring before the Conditional Release Date.

The calculation is **point-in-time**: given today's date and the
prisoner's current record across four data sources, classify into one
of seven mutually-exclusive decision reasons.

## Scope and limits

**In scope:**
- Determinate custodial sentences in the 12-weeks-to-under-4-years
  band
- Standard, non-excluded offence types
- The HDC window opens 135 days before the Conditional Release Date
  (CRD = sentence start + half the sentence length)
- Cross-source identity reconciliation (MoJ / HMPPS / Probation / Citizen)
- Statutory exclusions for Sexual_Offence, Extended_Violence, and
  Life_Mandatory offence classes
- Recall status (recalled prisoners not HDC-eligible)
- Probation conditions (approved address + risk assessment, represented
  as a single boolean from the Probation source)

**Out of scope — deliberately:**
- Pre-CJA-2003 release rules
- Extended-sentence calculation (excluded via Offence_Class)
- Life sentences (excluded via Offence_Class)
- Sentence aggregation across multiple custodial sentences (one
  sentence per case)
- Foreign national / deportation status (treated as a probation-
  conditions failure)
- Time spent on remand (assumed separately accounted for upstream)
- Re-offending or breach predictions (only the static eligibility
  test, not the dynamic risk model)

## The four data sources

| Source | What it knows | Why type-distinct |
|---|---|---|
| **MoJ** (Court) | Subject ID, sentence start, sentence length, offence class | The original sentencing record |
| **HMPPS** (Prison) | Subject ID, sentence start (cross-check with MoJ), recall status | The carceral administration |
| **Probation** | Subject ID, conditions-met boolean (approved address + risk pass) | The community-supervision side |
| **Citizen** | Self-asserted Subject ID | Reconciliation check |

Each source's `Subject_Id` is a distinct Ada type. The compiler **refuses
to silently confuse** a MoJ_Subject_Id with an HMPPS_Subject_Id (or any
other pair). The only place the type-distinction is dropped — via
explicit cast to `Natural` — is inside `Records_Agree`, which is the
explicit cross-source reconciliation step.

## The decision tree

The `Decide` procedure exhausts seven mutually-exclusive cases:

1. **Records_Disagree** — the four sources do not all agree on subject
   identity, or MoJ and HMPPS disagree on sentence start date. **No
   eligibility issued.**

2. **Sentence_Out_Of_HDC_Range** — sources agree, but the sentence
   length is below 12 weeks (84 days) or 4 years and over (1,460+
   days). Statutory minimum / maximum violated; not HDC-eligible.

3. **Excluded_Offence** — sentence in range, but the offence class is
   one of the statutorily-excluded categories (Sexual_Offence,
   Extended_Violence, Life_Mandatory). Not HDC-eligible regardless of
   other conditions.

4. **Recall_Active** — sentence in range, standard offence, but the
   prisoner has been recalled to custody from licence. Recalled
   prisoners are not HDC-eligible.

5. **Pre_HDC_Window** — sentence in range, standard offence, not
   recalled, but today is before `CRD - 135 days` (HDC window not yet
   open). Reapply once the window opens.

6. **Probation_Conditions_Not_Met** — all of the above pass, but
   probation has not approved the address / risk profile. Not
   HDC-eligible until probation conditions are satisfied.

7. **Eligible_For_HDC** — all conditions met. Subject is HDC-eligible
   from today; release on curfew may proceed.

## What the formal proof guarantees

For **every input combination the type system admits**, `gnatprove`
machine-checks that:

- The reason returned is consistent with the inputs (each case's
  conditions are necessary and sufficient)
- Zero eligibility is issued whenever sources disagree
- Zero eligibility is issued whenever the sentence is out of statutory
  range
- Zero eligibility is issued whenever the offence is in an excluded
  class
- Zero eligibility is issued whenever recall is active
- Zero eligibility is issued whenever the HDC window has not opened
- Zero eligibility is issued whenever probation conditions are not met
- The Conditional_Release_Day function returns exactly `sentence_start +
  sentence_length / 2`
- No integer overflow occurs in any arithmetic on the bounded types
- No runtime exception is raised by any operation in the proven core

What the proof does NOT guarantee:

- That the input records are themselves correct (calling code is
  responsible for sourcing accurate data from MoJ / HMPPS / Probation)
- That the simplified statutory schedule matches the *current* law in
  every edge case (e.g. recent expansions to the HDC band for specific
  offence types are not modelled here)
- That the probation-conditions boolean adequately captures the
  underlying address-approval and risk-assessment logic (those are
  upstream decisions outside this calculator's scope)

## The pattern this instantiates

This is the **third instantiation** of The Dark Factory's SPARK
statutory-calculator engine pattern:

| Chapter | Calculator | Department | Sources | Decision reasons |
|---|---|---|---|---|
| 1 | HMPPS sentence-release | MoJ | 4 (Court / NOMIS / OASys / Delius) | 7 |
| 2 | UK State Pension qualifying years | DWP | 3 (DWP / HMRC / Citizen) | 5 |
| **3** | **HDC eligibility (this Chapter)** | **MoJ** | **4 (MoJ / HMPPS / Probation / Citizen)** | **7** |

Chapter 1 and Chapter 3 sit in the **same £4M Owens-Review-driven MoJ
procurement scope** — sentence-release and HDC are two of the five
sub-calculators that procurement is meant to cover. Both are now
released free under Apache-2.0, formally verified.

## Reuse — other calculators with the same shape

The engine pattern is naturally suited to any statutory
eligibility-and-classification calculation with multi-source identity
reconciliation. Concrete candidates remaining:

| Calculator | Department | Status |
|---|---|---|
| Parole eligibility | MoJ | Within £4M procurement scope — Chapter 4 candidate |
| Release on Temporary Licence (ROTL) | MoJ | Within £4M procurement scope — Chapter 5 candidate |
| Sentence recall calculation | MoJ | Within £4M procurement scope — Chapter 6 candidate |
| Statutory Sick Pay calculator | HMRC / DWP | Different department, qualifying-day pattern |
| Tax-Free Childcare eligibility | HMRC | Combined-income threshold |
| Carer's Allowance eligibility | DWP | Earnings test |

The MoJ list (Parole, ROTL, Recall) would close out the **entire £4M
procurement scope** as a complete civic-software gift. That's the
natural Chapter 4 / 5 / 6 sequence.
