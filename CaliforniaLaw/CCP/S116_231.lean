/-!
# Code of Civil Procedure § 116.231

Status: **passed**

## The law

Stats. 1998, Ch. 931, Sec. 39 (SB 2139, 1997-98 session). In force from 1998-09-28.

**P01** (a) Except as provided in subdivision (d), no person may file more than two small claims actions in which the amount demanded exceeds two thousand five hundred dollars ($2,500), anywhere in the state in any calendar year.

**P02** (b) Except as provided in subdivision (d), if the amount demanded in any small claims action exceeds two thousand five hundred dollars ($2,500), the party making the demand shall file a declaration under penalty of perjury attesting to the fact that not
more than two small claims actions in which the amount of the demand exceeded two thousand five hundred dollars ($2,500) have been filed by that party in this state within the calendar year.

**P03** (c) The Legislature finds and declares that the pilot project conducted under the authority of Chapter 1196 of the Statutes of 1991 demonstrated the efficacy of the removal of the limitation on the number of actions public entities may file in the small claims courts on claims exceeding two thousand five hundred dollars ($2,500).

**P04** (d) The limitation on the number of filings exceeding two thousand five hundred dollars ($2,500) does not apply to filings where the claim does not exceed five thousand dollars ($5,000) that are filed by a city, county, city and county, school district, county office of education, community college district, local district, or any other local public entity.

**P05** If any
small claims action is filed by a city, county, city and county, school district, county office of education, community college district, local district, or any other local public entity pursuant to this section, and the defendant informs the court either in advance of the hearing by written notice or at the time of the hearing, that he or she is represented in the action by legal counsel, the action shall be transferred out of the small claims division.

**P06** A city, county, city and county, school district, county office of education, community college district, local district, or any other local public entity may not file a claim within the small claims division if the amount of the demand exceeds five thousand dollars ($5,000).
-/

/-!
## Choices made where the text is open

- P01: "no more than two" actions over $2,500 is read to include the action now being filed, so a plaintiff with 2 earlier such filings this year may not file a third (prior < 2 required). Confirm.
- P02: the declaration is required for any demand over $2,500 except a local public entity's claim of $5,000 or less. For a local entity demanding over $5,000 the rule says the declaration is required (exception does not apply), although such a claim cannot be filed under P06.
- P05: transfer is applied whenever a local public entity filed and the defendant told the court of counsel, whatever the amount; the text does not tie it to the $2,500-$5,000 range.
- P04: "does not exceed $5,000" is read as $5,000 or less (500,000 cents inclusive); "exceeds $2,500" as strictly more than 250,000 cents.
- P01/P02: the header counts only OTHER prior filings, and the declaration text says "not more than two ... have been filed" (which may or may not include the current one). Read as consistent with P01.
- Whether a local public entity filing $2,500 or less is filing "pursuant to this section" so that the P05 transfer rule applies.
- Whether declarationRequired is true for a local public entity demanding over $5,000 (P04 exception does not apply, but P06 bars the filing outright).
- Whether a local public entity demanding over $5,000 that cannot file at all still has a transfer obligation (moot filing).
-/

/-!
## Points a checker marked as unclear or missing

- P04 says 'the limitation on the number of filings' does not apply; the code also drops the P02 declaration for exempt local entities, which is supported by P02's 'Except as provided in subdivision (d)'.
- P05 transfer applies to an action filed by a local public entity 'pursuant to this section'; the code applies it to any small claims action by such an entity, a fair reading.
- priorOver2500FilingsThisYear is a caller-supplied count; whether filings made while exempt under (d) count toward a later non-exempt limit is not expressible (and not relevant for non-entities).
-/

namespace CaliforniaLaw.CCP.S116_231

/-- Facts about a plaintiff filing a small claims action (P01-P06). -/
structure Case where
  /-- Plaintiff is a city, county, city and county, school district, county office of education, community college district, local district, or other local public entity (P04, P05, P06). -/
  isLocalPublicEntity : Bool := false
  /-- Amount demanded in the action, in cents (P01, P04, P06). -/
  amountDemandedCents : Nat := 0
  /-- Number of OTHER small claims actions with demand over $2,500 already filed by this plaintiff anywhere in California in the same calendar year, not counting this action (P01, P02). -/
  priorOver2500FilingsThisYear : Nat := 0
  /-- Defendant has informed the court, by advance written notice or at the hearing, that they are represented by legal counsel (P05). -/
  defendantRepresentedByCounselInformedCourt : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the demand exceeds $2,500 (250,000 cents). -/
def over2500 (c : Case) : Bool := decide (c.amountDemandedCents > 250000)

/-- Helper: a local public entity filing a claim that does not exceed $5,000 (500,000 cents); the (d) exception. -/
def localWithinCap (c : Case) : Bool :=
  c.isLocalPublicEntity && decide (c.amountDemandedCents ≤ 500000)

/-- True if the plaintiff is allowed to file this small claims action under the filing-count limit (P01, P04) and the local entity cap (P06). Does not cover the declaration or transfer. -/
/- (a) "Except as provided in subdivision (d), no person may file more than two small claims actions in which the amount demanded exceeds two thousand five hundred dollars ($2,500), anywhere in the state in any calendar year."
   (d) "The limitation on the number of filings exceeding $2,500 does not apply to filings where the claim does not exceed $5,000 that are filed by a city, county, ... or any other local public entity."
   P06: "A city, county, ... may not file a claim within the small claims division if the amount of the demand exceeds five thousand dollars ($5,000)."
   Local entity: may file iff demand <= $5,000. Others: if demand > $2,500, this action must be at most the second, so prior filings must be < 2. -/
def mayFile (c : Case) : Bool :=
  if c.isLocalPublicEntity then decide (c.amountDemandedCents ≤ 500000)
  else !over2500 c || decide (c.priorOver2500FilingsThisYear < 2)

/-- True if the filer must file a declaration under penalty of perjury about prior filings (P02, P04). -/
/- (b) "Except as provided in subdivision (d), if the amount demanded in any small claims action exceeds $2,500, the party making the demand shall file a declaration under penalty of perjury ..."
   Required when the demand exceeds $2,500, except for a local public entity whose claim does not exceed $5,000. -/
def declarationRequired (c : Case) : Bool :=
  over2500 c && !localWithinCap c

/-- True if the action must be transferred out of the small claims division because a local public entity filed it and the defendant informed the court of representation by counsel (P05). -/
/- "If any small claims action is filed by a city, county, ... or any other local public entity pursuant to this section, and the defendant informs the court ... that he or she is represented in the action by legal counsel, the action shall be transferred out of the small claims division." -/
def mustTransfer (c : Case) : Bool :=
  c.isLocalPublicEntity && c.defendantRepresentedByCounselInformedCourt

#guard mayFile { amountDemandedCents := 250000, priorOver2500FilingsThisYear := 5 } == true
#guard mayFile { amountDemandedCents := 250001, priorOver2500FilingsThisYear := 1 } == true
#guard mayFile { amountDemandedCents := 250001, priorOver2500FilingsThisYear := 2 } == false
#guard mayFile { amountDemandedCents := 250001, priorOver2500FilingsThisYear := 0 } == true
#guard mayFile { isLocalPublicEntity := true, amountDemandedCents := 500000, priorOver2500FilingsThisYear := 9 } == true
#guard mayFile { isLocalPublicEntity := true, amountDemandedCents := 500001 } == false
#guard declarationRequired { amountDemandedCents := 250000 } == false
#guard declarationRequired { amountDemandedCents := 250001 } == true
#guard declarationRequired { isLocalPublicEntity := true, amountDemandedCents := 400000 } == false
#guard declarationRequired { isLocalPublicEntity := true, amountDemandedCents := 500001 } == true
#guard mustTransfer { isLocalPublicEntity := true, defendantRepresentedByCounselInformedCourt := true } == true
#guard mustTransfer { isLocalPublicEntity := false, defendantRepresentedByCounselInformedCourt := true } == false
#guard mustTransfer { isLocalPublicEntity := true, defendantRepresentedByCounselInformedCourt := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- individual, exactly $2,500, many prior (P01): limit only for demands exceeding $2,500
#guard (mayFile {amountDemandedCents := 250000, priorOver2500FilingsThisYear := 5} == true)

-- individual, $2,500.01, 0 prior (P01): this would be the first such action
#guard (mayFile {amountDemandedCents := 250001, priorOver2500FilingsThisYear := 0} == true)

-- individual, $2,500.01, 1 prior (P01): this would be the second; no more than two allowed
#guard (mayFile {amountDemandedCents := 250001, priorOver2500FilingsThisYear := 1} == true)

-- individual, $2,500.01, 2 prior (P01): would be a third over-$2,500 action
#guard (mayFile {amountDemandedCents := 250001, priorOver2500FilingsThisYear := 2} == false)

-- entity, exactly $5,000, many prior (P04 P06): count limit does not apply to entity claims not exceeding $5,000
#guard (mayFile {isLocalPublicEntity := true, amountDemandedCents := 500000, priorOver2500FilingsThisYear := 10} == true)

-- entity, $5,000.01 (P06): entity may not file if demand exceeds $5,000
#guard (mayFile {isLocalPublicEntity := true, amountDemandedCents := 500001, priorOver2500FilingsThisYear := 0} == false)

-- entity, $3,000, 3 prior (P04): count limit inapplicable
#guard (mayFile {isLocalPublicEntity := true, amountDemandedCents := 300000, priorOver2500FilingsThisYear := 3} == true)

-- entity, $4,999.99, 2 prior (P04): under $5,000, count limit inapplicable
#guard (mayFile {isLocalPublicEntity := true, amountDemandedCents := 499999, priorOver2500FilingsThisYear := 2} == true)

-- entity, $2,000 (P01 P06): below both thresholds
#guard (mayFile {isLocalPublicEntity := true, amountDemandedCents := 200000} == true)

-- declaration individual $2,500 (P02): not exceeding $2,500
#guard (declarationRequired {amountDemandedCents := 250000} == false)

-- declaration individual $2,500.01 (P02): exceeds $2,500
#guard (declarationRequired {amountDemandedCents := 250001} == true)

-- declaration entity $5,000 (P02 P04): subdivision (d) exception applies
#guard (declarationRequired {isLocalPublicEntity := true, amountDemandedCents := 500000} == false)

-- declaration entity $3,000 (P02 P04): subdivision (d) exception applies
#guard (declarationRequired {isLocalPublicEntity := true, amountDemandedCents := 300000} == false)

-- declaration individual $4,000 with 1 prior (P02): exceeds $2,500, no exception for non-entities
#guard (declarationRequired {amountDemandedCents := 400000, priorOver2500FilingsThisYear := 1} == true)

-- transfer entity $4,000 with counsel (P05): entity filed, defendant informed court of counsel
#guard (mustTransfer {isLocalPublicEntity := true, amountDemandedCents := 400000, defendantRepresentedByCounselInformedCourt := true} == true)

-- transfer entity $4,000 no counsel (P05): defendant did not inform court of counsel
#guard (mustTransfer {isLocalPublicEntity := true, amountDemandedCents := 400000, defendantRepresentedByCounselInformedCourt := false} == false)

-- transfer individual with counsel (P05): transfer rule only for local public entity plaintiffs
#guard (mustTransfer {isLocalPublicEntity := false, amountDemandedCents := 400000, defendantRepresentedByCounselInformedCourt := true} == false)

-- transfer entity $5,000 with counsel (P05): entity filing within (d), counsel informed
#guard (mustTransfer {isLocalPublicEntity := true, amountDemandedCents := 500000, defendantRepresentedByCounselInformedCourt := true} == true)

end CaliforniaLaw.CCP.S116_231
