/-!
# Code of Civil Procedure § 429.30

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** (a) As used in this section:

**P02** (1) “Complaint” includes a cross-complaint.

**P03** (2) “Plaintiff” includes the person filing a cross-complaint.

**P04** (b) If the complaint contains a demand for relief on account of the alleged infringement of the plaintiff’s rights in and to a literary, artistic, or intellectual production, there shall be attached to the complaint a copy of the production as to which the infringement is claimed and a copy of the alleged infringing
production.

**P05** If, by reason of bulk or the nature of the production, it is not practicable to attach a copy to the complaint, that fact and the reasons why it is impracticable to attach a copy of the production to the complaint shall be alleged; and the court, in connection with any demurrer, motion, or other proceedings in the cause in which a knowledge of the contents of such production may be necessary or desirable, shall make such order for a view of the production not attached as will suit the convenience of the court to the end that the contents of such production may be deemed to be a part of the complaint to the same extent and with the same force as though such production had been capable of being and had been attached to the complaint.

**P06** The attachment of any such production in accordance with the provisions of this section shall not be deemed a making public of the production within the meaning of Section 983 of the Civil Code.
-/

/-!
## Choices made where the text is open

- Whether it is "not practicable" to attach a production is a judgment (bulk or nature); taken as a given fact per production.
- P05's court order for a view of an unattached production is not modelled (header excludes it).
- P05 speaks of "the production" in the singular; I read it as applying separately to each of the two productions, and the allegation duty arises if either is impracticable.
- Whether a complaint that fails to allege impracticability still escapes the attachment duty: I follow the header (the duty to attach falls away whenever attaching is impracticable, regardless of the allegation).
-/

/-!
## Points a checker marked as unclear or missing

- The code treats impracticability as excusing attachment whether or not it was alleged. Making the allegation a condition of the excuse is another possible reading, but the code keeps the duty to allege as a separate output.
- The court's view order (P05) and the not-a-publication rule (P06) are not modelled.
-/

namespace CaliforniaLaw.CCP.S429_30

/-- Facts about one complaint or cross-complaint (CCP 429.30). -/
structure Case where
  /-- The complaint demands relief for alleged infringement of the plaintiff's rights in a literary, artistic, or intellectual production (P04). -/
  demandsInfringementRelief : Bool := false
  /-- Because of bulk or the nature of the plaintiff's own production, attaching a copy of it is not practicable (P05). -/
  plaintiffProductionImpracticable : Bool := false
  /-- Because of bulk or the nature of the alleged infringing production, attaching a copy of it is not practicable (P05). -/
  infringingProductionImpracticable : Bool := false
  /-- The complaint alleges that fact and the reasons why attaching a copy of the plaintiff's production is impracticable (P05). -/
  plaintiffImpracticabilityAlleged : Bool := false
  /-- The complaint alleges that fact and the reasons why attaching a copy of the alleged infringing production is impracticable (P05). -/
  infringingImpracticabilityAlleged : Bool := false
  deriving DecidableEq, Repr

/-- True if a copy of the plaintiff's production must be attached to the complaint (P04). False if no infringement relief is demanded, or if attaching it is impracticable (P05). Whether impracticability was alleged does not change this answer. Does NOT cover the court's order for a view. -/
/- "If the complaint contains a demand for relief on account of the alleged infringement of the
   plaintiff's rights in and to a literary, artistic, or intellectual production, there shall be
   attached to the complaint a copy of the production as to which the infringement is claimed ..."
   "If, by reason of bulk or the nature of the production, it is not practicable to attach a copy
   ... that fact and the reasons ... shall be alleged" -/
def mustAttachPlaintiffProduction (c : Case) : Bool :=
  c.demandsInfringementRelief && !c.plaintiffProductionImpracticable

/-- True if a copy of the alleged infringing production must be attached to the complaint (P04). False if no infringement relief is demanded, or if attaching it is impracticable (P05). Whether impracticability was alleged does not change this answer. -/
/- "... and a copy of the alleged infringing production." Same impracticability exception. -/
def mustAttachInfringingProduction (c : Case) : Bool :=
  c.demandsInfringementRelief && !c.infringingProductionImpracticable

/-- True if the complaint must allege impracticability and the reasons, for at least one of the two productions (P05): infringement relief is demanded and a production is impracticable to attach. -/
/- "that fact and the reasons why it is impracticable to attach a copy of the production to the
   complaint shall be alleged" -/
def mustAllegeImpracticability (c : Case) : Bool :=
  c.demandsInfringementRelief
    && (c.plaintiffProductionImpracticable || c.infringingProductionImpracticable)

#guard mustAttachPlaintiffProduction {} == false
#guard mustAttachPlaintiffProduction { demandsInfringementRelief := true } == true
#guard mustAttachPlaintiffProduction { demandsInfringementRelief := true, plaintiffProductionImpracticable := true } == false
#guard mustAttachPlaintiffProduction { demandsInfringementRelief := true, infringingProductionImpracticable := true } == true
#guard mustAttachInfringingProduction { demandsInfringementRelief := true } == true
#guard mustAttachInfringingProduction { demandsInfringementRelief := true, infringingProductionImpracticable := true } == false
#guard mustAttachInfringingProduction { demandsInfringementRelief := true, infringingProductionImpracticable := true, infringingImpracticabilityAlleged := true } == false
#guard mustAttachInfringingProduction { infringingProductionImpracticable := true } == false
#guard mustAllegeImpracticability {} == false
#guard mustAllegeImpracticability { demandsInfringementRelief := true } == false
#guard mustAllegeImpracticability { demandsInfringementRelief := true, plaintiffProductionImpracticable := true } == true
#guard mustAllegeImpracticability { demandsInfringementRelief := true, infringingProductionImpracticable := true } == true
#guard mustAllegeImpracticability { plaintiffProductionImpracticable := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- infringement claim, both practicable: attach plaintiff's (P04): copy of the production must be attached
#guard (mustAttachPlaintiffProduction { demandsInfringementRelief := true } == true)

-- infringement claim, both practicable: attach infringing (P04): copy of the alleged infringing production must be attached
#guard (mustAttachInfringingProduction { demandsInfringementRelief := true } == true)

-- infringement claim, both practicable: no allegation needed (P05): nothing impracticable
#guard (mustAllegeImpracticability { demandsInfringementRelief := true } == false)

-- no infringement claim: plaintiff's (P04): section applies only to infringement relief
#guard (mustAttachPlaintiffProduction { demandsInfringementRelief := false } == false)

-- no infringement claim: infringing (P04): section applies only to infringement relief
#guard (mustAttachInfringingProduction { demandsInfringementRelief := false } == false)

-- no infringement claim, bulky production: no allegation (P05): no infringement claim, no duty
#guard (mustAllegeImpracticability { demandsInfringementRelief := false, plaintiffProductionImpracticable := true, infringingProductionImpracticable := true } == false)

-- plaintiff's bulky: plaintiff's not attached (P05): impracticable to attach
#guard (mustAttachPlaintiffProduction { demandsInfringementRelief := true, plaintiffProductionImpracticable := true } == false)

-- plaintiff's bulky: infringing still attached (P04 P05): infringing copy is practicable
#guard (mustAttachInfringingProduction { demandsInfringementRelief := true, plaintiffProductionImpracticable := true } == true)

-- plaintiff's bulky: must allege (P05): fact and reasons must be alleged
#guard (mustAllegeImpracticability { demandsInfringementRelief := true, plaintiffProductionImpracticable := true } == true)

-- infringing bulky: plaintiff's attached (P04 P05): plaintiff's copy is practicable
#guard (mustAttachPlaintiffProduction { demandsInfringementRelief := true, infringingProductionImpracticable := true } == true)

-- infringing bulky: infringing not attached (P05): impracticable to attach
#guard (mustAttachInfringingProduction { demandsInfringementRelief := true, infringingProductionImpracticable := true } == false)

-- infringing bulky: must allege (P05): fact and reasons must be alleged
#guard (mustAllegeImpracticability { demandsInfringementRelief := true, infringingProductionImpracticable := true } == true)

-- both bulky: neither attached (plaintiff's) (P05): impracticable
#guard (mustAttachPlaintiffProduction { demandsInfringementRelief := true, plaintiffProductionImpracticable := true, infringingProductionImpracticable := true } == false)

-- both bulky: neither attached (infringing) (P05): impracticable
#guard (mustAttachInfringingProduction { demandsInfringementRelief := true, plaintiffProductionImpracticable := true, infringingProductionImpracticable := true } == false)

-- both bulky: must allege (P05): impracticability must be alleged
#guard (mustAllegeImpracticability { demandsInfringementRelief := true, plaintiffProductionImpracticable := true, infringingProductionImpracticable := true } == true)

-- plaintiff's bulky and alleged: still not attached (P05): alleging does not change whether attachment is required
#guard (mustAttachPlaintiffProduction { demandsInfringementRelief := true, plaintiffProductionImpracticable := true, plaintiffImpracticabilityAlleged := true } == false)

-- allegation made, both practicable: still attach (P04): allegation without actual impracticability does not excuse attachment
#guard (mustAttachInfringingProduction { demandsInfringementRelief := true, infringingImpracticabilityAlleged := true } == true)

end CaliforniaLaw.CCP.S429_30
