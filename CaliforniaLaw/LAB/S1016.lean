/-!
# Labor Code § 1016

Status: **passed**

## The law

Stats. 1983, Ch. 1092, Sec. 201. In force from 1984-01-01.

**P01** Any person who willfully uses or displays the genuine label, trademark, insignia, seal, device, or form of advertisement of any association or labor union, in any manner not authorized by such association or labor organization or not in conformity with the bylaws thereof, is guilty of a misdemeanor punishable by a fine not exceeding two hundred dollars ($200) or imprisonment for not more than three months, or both.
-/

/-!
## Choices made where the text is open

- "not authorized by such association or labor organization or not in conformity with the bylaws": read as an offense if EITHER fails (authorized but not conforming to bylaws is still an offense). Confirm.
- "or both" is read as the maximum fine and maximum imprisonment both being available together; the functions report each maximum separately.
-/

/-!
## Points a checker marked as unclear or missing

- there is no separate fact for 'uses or displays'. It is treated as implied by the case. Willful, genuine mark and the authorized-OR-bylaws disjunction are all modelled correctly, and the maxima are $200 (20000 cents) and 3 months, with 'or both' allowed.
-/

namespace CaliforniaLaw.LAB.S1016

/-- A person's use or display of a union's mark (P01). -/
structure Case where
  /-- True if the person acted willfully (P01). -/
  willful : Bool := false
  /-- True if the thing used or displayed is the genuine label, trademark, insignia, seal,
device, or form of advertisement of an association or labor union (P01). -/
  genuineMark : Bool := false
  /-- True if the use or display was authorized by the association or labor organization (P01). -/
  authorized : Bool := false
  /-- True if the use or display conforms to the organization's bylaws (P01). -/
  conformsToBylaws : Bool := false
  deriving DecidableEq, Repr

/- Helper. P01: "Any person who willfully uses or displays the genuine label, trademark, insignia, seal, device,
   or form of advertisement of any association or labor union, in any manner not authorized by such association
   or labor organization or not in conformity with the bylaws thereof, is guilty of a misdemeanor"
   (reading: offense if not authorized OR not in conformity). -/
def offends (c : Case) : Bool :=
  c.willful && c.genuineMark && (!c.authorized || !c.conformsToBylaws)

/-- Maximum fine in cents for the misdemeanor; 0 if no offense is committed.
Does NOT cover the fine actually imposed. -/
/- P01: "punishable by a fine not exceeding two hundred dollars ($200)" = 20000 cents. -/
def maxFineCents (c : Case) : Nat :=
  if offends c then 20000 else 0

/-- Maximum imprisonment in months for the misdemeanor; 0 if no offense is committed.
Does NOT cover the sentence actually imposed. -/
/- P01: "or imprisonment for not more than three months, or both." -/
def maxImprisonmentMonths (c : Case) : Nat :=
  if offends c then 3 else 0

#guard maxFineCents {} = 0
#guard maxFineCents { willful := true, genuineMark := true } = 20000
#guard maxFineCents { willful := true, genuineMark := true, authorized := true, conformsToBylaws := true } = 0
#guard maxFineCents { willful := true, genuineMark := true, authorized := true, conformsToBylaws := false } = 20000
#guard maxFineCents { willful := true, genuineMark := true, authorized := false, conformsToBylaws := true } = 20000
#guard maxFineCents { willful := false, genuineMark := true } = 0
#guard maxFineCents { willful := true, genuineMark := false } = 0
#guard maxImprisonmentMonths { willful := true, genuineMark := true } = 3
#guard maxImprisonmentMonths { willful := true, genuineMark := true, authorized := true, conformsToBylaws := true } = 0
#guard maxImprisonmentMonths { willful := false, genuineMark := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- unauthorized but conforming: fine (P01): not authorized -> misdemeanor, fine up to $200
#guard (maxFineCents {willful := true, genuineMark := true, authorized := false, conformsToBylaws := true} == 20000)

-- unauthorized but conforming: jail (P01): imprisonment not more than three months
#guard (maxImprisonmentMonths {willful := true, genuineMark := true, authorized := false, conformsToBylaws := true} == 3)

-- authorized but not conforming: fine (P01): not in conformity with bylaws is enough
#guard (maxFineCents {willful := true, genuineMark := true, authorized := true, conformsToBylaws := false} == 20000)

-- authorized but not conforming: jail (P01): not in conformity with bylaws is enough
#guard (maxImprisonmentMonths {willful := true, genuineMark := true, authorized := true, conformsToBylaws := false} == 3)

-- neither authorized nor conforming: fine (P01): both failures, still $200 max
#guard (maxFineCents {willful := true, genuineMark := true} == 20000)

-- neither authorized nor conforming: jail (P01): three months max
#guard (maxImprisonmentMonths {willful := true, genuineMark := true} == 3)

-- authorized and conforming: fine (P01): use authorized and in conformity: no offense
#guard (maxFineCents {willful := true, genuineMark := true, authorized := true, conformsToBylaws := true} == 0)

-- authorized and conforming: jail (P01): no offense
#guard (maxImprisonmentMonths {willful := true, genuineMark := true, authorized := true, conformsToBylaws := true} == 0)

-- not willful: fine (P01): requires willful use
#guard (maxFineCents {willful := false, genuineMark := true, authorized := false, conformsToBylaws := false} == 0)

-- not willful: jail (P01): requires willful use
#guard (maxImprisonmentMonths {willful := false, genuineMark := true, authorized := false, conformsToBylaws := false} == 0)

-- not genuine mark: fine (P01): section covers the genuine label etc.
#guard (maxFineCents {willful := true, genuineMark := false, authorized := false, conformsToBylaws := false} == 0)

-- not genuine mark: jail (P01): section covers the genuine label etc.
#guard (maxImprisonmentMonths {willful := true, genuineMark := false, authorized := false, conformsToBylaws := false} == 0)

-- all defaults: fine (P01): not willful, not genuine
#guard (maxFineCents {} == 0)

-- all defaults: jail (P01): not willful, not genuine
#guard (maxImprisonmentMonths {} == 0)

end CaliforniaLaw.LAB.S1016
