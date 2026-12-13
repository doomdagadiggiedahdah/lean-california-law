/-!
# Commercial Code § 7304

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) Except as customary in international transportation, a tangible bill of lading may not be issued in a set of parts.

**P02** The issuer is liable for damages caused by violation of this subdivision.

**P03** (b) If a tangible bill of lading is lawfully issued in a set of parts, each of which contains an identification code and is expressed to be valid only if the goods have not been delivered against any other part, the whole of the parts constitutes one bill.

**P04** (c) If a tangible negotiable bill of lading is lawfully issued in a set of parts and different parts are negotiated to different persons, the title of the holder to which the first due negotiation is made prevails as to both the document of title and the goods even if any later holder may have received the goods from the carrier
in good faith and discharged the carrier’s obligation by surrendering its part.

**P05** (d) A person that negotiates or transfers a single part of a tangible bill of lading issued in a set is liable to holders of that part as if it were the whole set.

**P06** (e) The bailee shall deliver in accordance with Chapter 4 (commencing with Section 7401) against the first presented part of a tangible bill of lading lawfully issued in a set.

**P07** Delivery in this manner discharges the bailee’s obligation on the whole bill.
-/

/-!
## Choices made where the text is open

- "Lawfully issued in a set" in (c) is taken to mean issued in a set and customary in international transportation (as the header says). Subdivision (b)'s conditions (identification code, "valid only if the goods have not been delivered against any other part") are not in the header, so they are not checked. A person must decide whether they matter.
- "Different parts negotiated to different persons" is read as at least two distinct holder ids in the list.
- "Liable ... as if it were the whole set" in (d): the rule only says whether the liability exists, not its extent. It does not ask whether the set was lawfully issued.
- (b), (e) and the discharge sentence are not modelled because the header has no field or function for them.
- Only one holder in the due-negotiation list (or the same holder repeated): whether "different parts are negotiated to different persons" is met, so whether prevailingHolder returns that holder or none.
-/

/-!
## Points a checker marked as unclear or missing

- 'lawfully issued' is modeled as issued in a set and customary in international transportation. That is a fair reading of (a).
- dueNegotiationHolders lists only holders who received a due negotiation. Suppose parts are negotiated to different persons but only one negotiation is 'due', for example [A non-due, B due]. Then (c) applies and B prevails. The list holds only [B], so the code returns none. The facts cannot say that parts went to different persons other than through due negotiations.
- P03 (the whole set is one bill when each part has an ID code and a validity clause) and P06/P07 (bailee delivery against the first presented part, which discharges the bailee) are not modeled.
-/

namespace CaliforniaLaw.COM.S7304

/-- One tangible bill of lading (COM 7304). -/
structure Case where
  /-- The bill of lading is tangible (not electronic) (P01). -/
  isTangible : Bool := true
  /-- The bill is issued in a set of parts (P01). -/
  issuedInSetOfParts : Bool := false
  /-- Issuing in a set of parts is customary in international transportation for this bill (P01). -/
  customaryInInternationalTransport : Bool := false
  /-- The bill is negotiable (P04). -/
  isNegotiable : Bool := false
  /-- Holder ids to whom the different parts received a first due negotiation, in order of the time of due negotiation, earliest first (P04). -/
  dueNegotiationHolders : List Nat := []
  /-- A person negotiated or transferred a single part of the set (P05). -/
  singlePartNegotiatedOrTransferred : Bool := false
  deriving DecidableEq, Repr

/-- True if the issuer is liable for damages caused by violating subdivision (a): a tangible bill issued in a set of parts when that is not customary in international transportation. Does NOT give the amount of damages. -/
/- "(a) Except as customary in international transportation, a tangible bill of lading may not be issued in a set of parts.
   The issuer is liable for damages caused by violation of this subdivision." -/
def issuerLiableForSetViolation (c : Case) : Bool :=
  c.isTangible && c.issuedInSetOfParts && !c.customaryInInternationalTransport

/-- For a tangible negotiable bill lawfully issued in a set (set issued and customary in international transportation) with different parts negotiated to different persons: the holder id whose title prevails, namely the holder of the first due negotiation. None if (c) does not apply. Does NOT cover delivery by the bailee. -/
/- "(c) If a tangible negotiable bill of lading is lawfully issued in a set of parts and different parts are negotiated to different persons,
   the title of the holder to which the first due negotiation is made prevails ..."
   Reading: "lawfully issued" = issued in a set and customary in international transportation (per the header);
   "different persons" = at least two distinct holder ids in the list. -/
def prevailingHolder (c : Case) : Option Nat :=
  if c.isTangible && c.isNegotiable && c.issuedInSetOfParts && c.customaryInInternationalTransport then
    match c.dueNegotiationHolders with
    | [] => none
    | h :: rest => if rest.any (fun x => x != h) then some h else none
  else none

/-- True if the person who negotiated or transferred a single part of a tangible bill issued in a set is liable to holders of that part as if it were the whole set (subdivision (d)). -/
/- "(d) A person that negotiates or transfers a single part of a tangible bill of lading issued in a set is liable to holders of that part as if it were the whole set." -/
def liableAsIfWholeSet (c : Case) : Bool :=
  c.isTangible && c.issuedInSetOfParts && c.singlePartNegotiatedOrTransferred

#guard issuerLiableForSetViolation { issuedInSetOfParts := true } = true
#guard issuerLiableForSetViolation { issuedInSetOfParts := true, customaryInInternationalTransport := true } = false
#guard issuerLiableForSetViolation { issuedInSetOfParts := false } = false
#guard issuerLiableForSetViolation { isTangible := false, issuedInSetOfParts := true } = false
#guard prevailingHolder { issuedInSetOfParts := true, customaryInInternationalTransport := true, isNegotiable := true, dueNegotiationHolders := [3, 5] } = some 3
#guard prevailingHolder { issuedInSetOfParts := true, customaryInInternationalTransport := true, isNegotiable := true, dueNegotiationHolders := [3] } = none
#guard prevailingHolder { issuedInSetOfParts := true, customaryInInternationalTransport := true, isNegotiable := true, dueNegotiationHolders := [3, 3] } = none
#guard prevailingHolder { issuedInSetOfParts := true, customaryInInternationalTransport := false, isNegotiable := true, dueNegotiationHolders := [3, 5] } = none
#guard prevailingHolder { issuedInSetOfParts := true, customaryInInternationalTransport := true, isNegotiable := false, dueNegotiationHolders := [3, 5] } = none
#guard liableAsIfWholeSet { issuedInSetOfParts := true, singlePartNegotiatedOrTransferred := true } = true
#guard liableAsIfWholeSet { issuedInSetOfParts := false, singlePartNegotiatedOrTransferred := true } = false
#guard liableAsIfWholeSet { issuedInSetOfParts := true, singlePartNegotiatedOrTransferred := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- tangible set, not customary (P01 P02): issued in set without international custom violates (a)
#guard (issuerLiableForSetViolation {isTangible := true, issuedInSetOfParts := true, customaryInInternationalTransport := false} == true)

-- tangible set, customary (P01 P02): customary in international transport is excepted
#guard (issuerLiableForSetViolation {isTangible := true, issuedInSetOfParts := true, customaryInInternationalTransport := true} == false)

-- tangible, not in set (P01 P02): no set, no violation
#guard (issuerLiableForSetViolation {isTangible := true, issuedInSetOfParts := false} == false)

-- electronic bill in set (P01 P02): (a) covers tangible bills only
#guard (issuerLiableForSetViolation {isTangible := false, issuedInSetOfParts := true, customaryInInternationalTransport := false} == false)

-- first due negotiation prevails (P04): holder of first due negotiation prevails
#guard (prevailingHolder {isTangible := true, issuedInSetOfParts := true, customaryInInternationalTransport := true, isNegotiable := true, dueNegotiationHolders := [7, 3]} == some 7)

-- three holders, first prevails (P04): earliest due negotiation wins over later holders
#guard (prevailingHolder {isTangible := true, issuedInSetOfParts := true, customaryInInternationalTransport := true, isNegotiable := true, dueNegotiationHolders := [2, 9, 5]} == some 2)

-- not negotiable (P04): (c) is about negotiable bills
#guard (prevailingHolder {isTangible := true, issuedInSetOfParts := true, customaryInInternationalTransport := true, isNegotiable := false, dueNegotiationHolders := [7, 3]} == (none : Option Nat))

-- not lawfully issued in set (P01 P04): (c) needs lawful issue in a set
#guard (prevailingHolder {isTangible := true, issuedInSetOfParts := true, customaryInInternationalTransport := false, isNegotiable := true, dueNegotiationHolders := [7, 3]} == (none : Option Nat))

-- no negotiations (P04): no parts negotiated
#guard (prevailingHolder {isTangible := true, issuedInSetOfParts := true, customaryInInternationalTransport := true, isNegotiable := true, dueNegotiationHolders := []} == (none : Option Nat))

-- electronic bill (P04): (c) is about tangible bills
#guard (prevailingHolder {isTangible := false, issuedInSetOfParts := true, customaryInInternationalTransport := true, isNegotiable := true, dueNegotiationHolders := [7, 3]} == (none : Option Nat))

-- single part transferred from lawful set (P05): (d) liability
#guard (liableAsIfWholeSet {isTangible := true, issuedInSetOfParts := true, customaryInInternationalTransport := true, singlePartNegotiatedOrTransferred := true} == true)

-- single part transferred from set not customary (P05): (d) says 'issued in a set', not 'lawfully'
#guard (liableAsIfWholeSet {isTangible := true, issuedInSetOfParts := true, customaryInInternationalTransport := false, singlePartNegotiatedOrTransferred := true} == true)

-- no single part transferred (P05): no transfer of a single part
#guard (liableAsIfWholeSet {isTangible := true, issuedInSetOfParts := true, customaryInInternationalTransport := true, singlePartNegotiatedOrTransferred := false} == false)

-- not issued in set (P05): (d) requires a set
#guard (liableAsIfWholeSet {isTangible := true, issuedInSetOfParts := false, singlePartNegotiatedOrTransferred := true} == false)

-- electronic bill single part (P05): (d) covers tangible bills
#guard (liableAsIfWholeSet {isTangible := false, issuedInSetOfParts := true, customaryInInternationalTransport := true, singlePartNegotiatedOrTransferred := true} == false)

end CaliforniaLaw.COM.S7304
