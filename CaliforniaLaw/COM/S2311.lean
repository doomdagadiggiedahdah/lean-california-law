/-!
# Commercial Code § 2311

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) An agreement for sale which is otherwise sufficiently definite (subdivision (3) of Section 2204) to be a contract is not made invalid by the fact that it leaves particulars of performance to be specified by one of the parties.

**P02** Any such specification must be made in good faith and within limits set by commercial reasonableness.

**P03** (2) Unless otherwise agreed specifications relating to assortment of the goods are at the buyer’s option and except as otherwise provided in subdivisions (1)(c) and (3) of Section 2319 specifications or arrangements relating to shipment are at the seller’s option.

**P04** (3) Where such specification would materially affect the other party’s performance but is not seasonably made or where one party’s co-operation is necessary to the agreed performance of the other but is not seasonably forthcoming, the other party in addition to all other remedies

**P05** (a) Is excused for
any resulting delay in his own performance; and

**P06** (b) May also either proceed to perform in any reasonable manner or after the time for a material part of his own performance treat the failure to specify or to co-operate as a breach by failure to deliver or accept the goods.
-/

/-!
## Choices made where the text is open

- P03: "Unless otherwise agreed" is placed before the assortment half, and the shipment half begins "except as otherwise provided in ... Section 2319". I read "unless otherwise agreed" as governing the shipment half too, as the header says. Is that right?
- P04 "such specification": I read it as any specification left to a party under P01, and the two triggers (late specification, or missing co-operation) as alternatives.
- P06(b): the right to treat the failure as a breach needs both a P04 trigger and that the time for a material part of the other party's performance has passed.
- P05(a) and P06(b) both apply together: the other party is excused and may also act under (b). I do not make them exclusive.
- P02 good faith limit: not modelled; the header has no fact for it.
- Shipment specifications where the parties otherwise agreed: "Unless otherwise agreed" opens the sentence but may attach only to the assortment clause.
-/

/-!
## Points a checker marked as unclear or missing

- The code lets 'Unless otherwise agreed' govern the shipment default as well as assortment. The sentence could be read as attaching it only to assortment, but applying it to both is a fair reading.
- Not modelled: P01 validity (an agreement that is otherwise definite is not invalidated), the P02 good-faith/commercial-reasonableness limit, and the P06 option to proceed in any reasonable manner.
-/

namespace CaliforniaLaw.COM.S2311

/-- Which party. -/
inductive Party where
  | buyer
  | seller
  deriving DecidableEq, Repr

/-- What a specification is about (P03). -/
inductive SpecMatter where
  /-- Assortment of the goods (P03). -/
  | assortment
  /-- Shipment or shipping arrangements (P03). -/
  | shipment
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Who holds the option to specify (P03). `none` means this section gives no default. -/
abbrev Option_ := Option Party

/-- An agreement for sale that leaves particulars of performance to be specified (P01-P06). -/
structure Case where
  /-- What the unspecified particular concerns (P03). -/
  matter : SpecMatter := SpecMatter.other
  /-- The parties otherwise agreed on who specifies (P03 "Unless otherwise agreed"). -/
  otherwiseAgreed : Bool := false
  /-- For shipment: Section 2319 subdivisions (1)(c) or (3) provide otherwise (one yes/no, decided by that other section) (P03). -/
  section2319ProvidesOtherwise : Bool := false
  /-- The specification would materially affect the other party's performance (P04). -/
  specMateriallyAffectsOther : Bool := false
  /-- The specification was not seasonably (timely) made (P04). -/
  specNotSeasonable : Bool := false
  /-- One party's co-operation is necessary to the other's agreed performance (P04). -/
  cooperationNecessary : Bool := false
  /-- That co-operation is not seasonably forthcoming (P04). -/
  cooperationNotSeasonable : Bool := false
  /-- The time for a material part of the other party's own performance has passed (P06(b)). -/
  timeForMaterialPartPassed : Bool := false
  deriving DecidableEq, Repr

/-- Who has the statutory default option to specify (P03): buyer for assortment, seller for shipment; `none`
if otherwise agreed, otherwise provided by 2319, or the matter is other. Does NOT cover good faith limits. -/
/- P03: "Unless otherwise agreed specifications relating to assortment of the goods are at the buyer's option
   and except as otherwise provided in subdivisions (1)(c) and (3) of Section 2319 specifications or
   arrangements relating to shipment are at the seller's option."
   "Unless otherwise agreed" is read as governing both halves (as the header says). -/
def optionHolder (c : Case) : Option Party :=
  if c.otherwiseAgreed then none
  else
    match c.matter with
    | SpecMatter.assortment => some Party.buyer
    | SpecMatter.shipment => if c.section2319ProvidesOtherwise then none else some Party.seller
    | SpecMatter.other => none

/- P04: "Where such specification would materially affect the other party's performance but is not seasonably
   made or where one party's co-operation is necessary to the agreed performance of the other but is not
   seasonably forthcoming". Two alternative triggers; each has its own two parts. -/
def delayTrigger (c : Case) : Bool :=
  (c.specMateriallyAffectsOther && c.specNotSeasonable)
    || (c.cooperationNecessary && c.cooperationNotSeasonable)

/-- True when the other party is excused for resulting delay in their own performance (P04, P05(a)).
Does NOT cover other remedies. -/
/- P05: "(a) Is excused for any resulting delay in his own performance". -/
def excusedForDelay (c : Case) : Bool :=
  delayTrigger c

/-- True when the other party may treat the failure to specify or co-operate as a breach by failure to deliver
or accept (P06(b)): the P04 condition holds and the time for a material part of their performance has passed.
Does NOT cover proceeding to perform in a reasonable manner. -/
/- P06: "(b) May also either proceed to perform in any reasonable manner or after the time for a material part
   of his own performance treat the failure to specify or to co-operate as a breach by failure to deliver or
   accept the goods." -/
def mayTreatAsBreach (c : Case) : Bool :=
  delayTrigger c && c.timeForMaterialPartPassed

#guard optionHolder { matter := SpecMatter.assortment } == some Party.buyer
#guard optionHolder { matter := SpecMatter.shipment } == some Party.seller
#guard optionHolder { matter := SpecMatter.other } == none
#guard optionHolder { matter := SpecMatter.assortment, otherwiseAgreed := true } == none
#guard optionHolder { matter := SpecMatter.shipment, otherwiseAgreed := true } == none
#guard optionHolder { matter := SpecMatter.shipment, section2319ProvidesOtherwise := true } == none
#guard optionHolder { matter := SpecMatter.assortment, section2319ProvidesOtherwise := true } == some Party.buyer
#guard excusedForDelay { specMateriallyAffectsOther := true, specNotSeasonable := true } == true
#guard excusedForDelay { specMateriallyAffectsOther := true } == false
#guard excusedForDelay { specNotSeasonable := true } == false
#guard excusedForDelay { cooperationNecessary := true, cooperationNotSeasonable := true } == true
#guard excusedForDelay { cooperationNecessary := true } == false
#guard excusedForDelay { specMateriallyAffectsOther := true, cooperationNotSeasonable := true } == false
#guard mayTreatAsBreach { cooperationNecessary := true, cooperationNotSeasonable := true, timeForMaterialPartPassed := true } == true
#guard mayTreatAsBreach { cooperationNecessary := true, cooperationNotSeasonable := true } == false
#guard mayTreatAsBreach { timeForMaterialPartPassed := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- assortment default (P03): assortment at buyer's option
#guard (optionHolder {matter := SpecMatter.assortment} == some Party.buyer)

-- shipment default (P03): shipment at seller's option
#guard (optionHolder {matter := SpecMatter.shipment} == some Party.seller)

-- shipment, 2319 provides otherwise (P03): except as otherwise provided in 2319
#guard (optionHolder {matter := SpecMatter.shipment, section2319ProvidesOtherwise := true} == (none : Option Party))

-- other matter (P03): no default for other matters
#guard (optionHolder {} == (none : Option Party))

-- assortment otherwise agreed (P03): unless otherwise agreed
#guard (optionHolder {matter := SpecMatter.assortment, otherwiseAgreed := true} == (none : Option Party))

-- assortment with 2319 flag (P03): 2319 exception is only for shipment
#guard (optionHolder {matter := SpecMatter.assortment, section2319ProvidesOtherwise := true} == some Party.buyer)

-- material spec not seasonable (P04 P05): excused for resulting delay
#guard (excusedForDelay {specMateriallyAffectsOther := true, specNotSeasonable := true} == true)

-- material spec made seasonably (P04 P05): spec was timely
#guard (excusedForDelay {specMateriallyAffectsOther := true} == false)

-- late spec not material (P04 P05): spec must materially affect other's performance
#guard (excusedForDelay {specNotSeasonable := true} == false)

-- needed co-operation not forthcoming (P04 P05): second branch of P04
#guard (excusedForDelay {cooperationNecessary := true, cooperationNotSeasonable := true} == true)

-- needed co-operation forthcoming (P04 P05): co-operation came seasonably
#guard (excusedForDelay {cooperationNecessary := true} == false)

-- late co-operation not necessary (P04 P05): co-operation must be necessary
#guard (excusedForDelay {cooperationNotSeasonable := true} == false)

-- breach: late material spec, time passed (P04 P06): after time for material part of own performance
#guard (mayTreatAsBreach {specMateriallyAffectsOther := true, specNotSeasonable := true, timeForMaterialPartPassed := true} == true)

-- breach: late material spec, time not passed (P04 P06): only after the time for a material part
#guard (mayTreatAsBreach {specMateriallyAffectsOther := true, specNotSeasonable := true} == false)

-- breach: time passed, no failure (P04 P06): P04 condition not met
#guard (mayTreatAsBreach {timeForMaterialPartPassed := true} == false)

-- breach: co-operation not forthcoming, time passed (P04 P06): failure to co-operate treated as breach
#guard (mayTreatAsBreach {cooperationNecessary := true, cooperationNotSeasonable := true, timeForMaterialPartPassed := true} == true)

-- excused also when time passed (P04 P05 P06): excuse under (a) does not depend on time
#guard (excusedForDelay {specMateriallyAffectsOther := true, specNotSeasonable := true, timeForMaterialPartPassed := true} == true)

end CaliforniaLaw.COM.S2311
