/-!
# Commercial Code § 7602

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** Unless a document of title was originally issued upon delivery of the goods by a person that did not have power to dispose of them, a lien does not attach by virtue of any judicial process to goods in the possession of a bailee for which a negotiable document of title is outstanding unless possession or control of the document is first surrendered to the bailee or the document’s negotiation is enjoined.

**P02** The bailee may not be compelled to deliver the goods pursuant to process until possession or control of the document is surrendered to the bailee or to the court.

**P03** A purchaser of the document for value without notice of the process or injunction takes free of the lien imposed by judicial process.
-/

/-!
## Choices made where the text is open

- When no negotiable document is outstanding (or it was issued by a person without power), does a lien attach? This section is silent; lienAttaches returns true there. Confirm.
- Does the P01 "unless the document was issued by a person without power" exception also lift the P02 bar on compelling delivery? Modelled as no (P02 has no such exception).
- Does P02 apply only when a negotiable document is outstanding? Modelled as yes.
- In P03, does "takes free" also require the document to be negotiable, or the purchaser to have taken by due negotiation? Not stated; not modelled.
- No negotiable document is outstanding: P01 only bars the lien when a document is outstanding and does not itself say the lien attaches otherwise.
- The document was issued by a person without power to dispose of the goods: P01's opening exception removes the bar, but the section does not say the lien attaches. It is also unclear whether that exception reaches P02 (compelling delivery).
- P02 or P03 when no negotiable document is outstanding.
-/

/-!
## Points a checker marked as unclear or missing

- the code returns true (lien attaches) outside the P01 restriction. The section only says when a lien does NOT attach, so this is a fair default.
- docSurrenderedToBailee and docSurrenderedToBaileeOrCourt are independent fields, so inconsistent inputs can be built (surrendered to the bailee but not to 'bailee or court'). P01's 'goods in the possession of a bailee' is folded into negotiableDocOutstanding.
-/

namespace CaliforniaLaw.COM.S7602

/-- Facts about a judicial-process lien on goods held by a bailee. -/
structure Case where
  /-- P01: a negotiable document of title is outstanding for the goods in the bailee's possession. -/
  negotiableDocOutstanding : Bool := false
  /-- P01: the document was originally issued upon delivery of the goods by a person who did not have power to dispose of them. -/
  issuedByPersonWithoutPower : Bool := false
  /-- P01: possession or control of the document was first surrendered to the bailee. -/
  docSurrenderedToBailee : Bool := false
  /-- P01: the document's negotiation is enjoined. -/
  negotiationEnjoined : Bool := false
  /-- P02: possession or control of the document was surrendered to the bailee or to the court. -/
  docSurrenderedToBaileeOrCourt : Bool := false
  /-- P03: the person claiming the goods is a purchaser of the document. -/
  isPurchaserOfDocument : Bool := false
  /-- P03: the purchaser gave value. -/
  gaveValue : Bool := false
  /-- P03: the purchaser had notice of the process or injunction. -/
  hadNoticeOfProcessOrInjunction : Bool := false
  deriving DecidableEq, Repr

/-- True when a lien attaches by virtue of judicial process to the goods (P01). Does NOT cover whether a purchaser takes free of it. -/
-- "Unless a document of title was originally issued upon delivery of the goods by a person
-- that did not have power to dispose of them, a lien does not attach by virtue of any
-- judicial process to goods in the possession of a bailee for which a negotiable document
-- of title is outstanding unless possession or control of the document is first surrendered
-- to the bailee or the document's negotiation is enjoined."
-- The restriction applies only if a negotiable document is outstanding and it was not issued
-- by a person without power. Then the lien attaches only if surrendered or enjoined.
-- Outside the restriction this section does not block the lien; we return true (plainest reading).
def lienAttaches (c : Case) : Bool :=
  let restricted := c.negotiableDocOutstanding && !c.issuedByPersonWithoutPower
  !restricted || c.docSurrenderedToBailee || c.negotiationEnjoined

/-- True when the bailee may be compelled to deliver the goods pursuant to process (P02). -/
-- "The bailee may not be compelled to deliver the goods pursuant to process until possession
-- or control of the document is surrendered to the bailee or to the court."
-- Read as applying when a negotiable document is outstanding; the P01 "unless" is not applied here.
def baileeMayBeCompelled (c : Case) : Bool :=
  !c.negotiableDocOutstanding || c.docSurrenderedToBaileeOrCourt

/-- True when a purchaser of the document takes free of the lien imposed by judicial process (P03). -/
-- "A purchaser of the document for value without notice of the process or injunction takes
-- free of the lien imposed by judicial process."
def purchaserTakesFree (c : Case) : Bool :=
  c.isPurchaserOfDocument && c.gaveValue && !c.hadNoticeOfProcessOrInjunction

#guard lienAttaches {} = true
#guard lienAttaches { negotiableDocOutstanding := true } = false
#guard lienAttaches { negotiableDocOutstanding := true, docSurrenderedToBailee := true } = true
#guard lienAttaches { negotiableDocOutstanding := true, negotiationEnjoined := true } = true
#guard lienAttaches { negotiableDocOutstanding := true, issuedByPersonWithoutPower := true } = true
#guard baileeMayBeCompelled { negotiableDocOutstanding := true } = false
#guard baileeMayBeCompelled { negotiableDocOutstanding := true, docSurrenderedToBaileeOrCourt := true } = true
#guard baileeMayBeCompelled {} = true
#guard purchaserTakesFree { isPurchaserOfDocument := true, gaveValue := true } = true
#guard purchaserTakesFree { isPurchaserOfDocument := true, gaveValue := true, hadNoticeOfProcessOrInjunction := true } = false
#guard purchaserTakesFree { isPurchaserOfDocument := true } = false
#guard purchaserTakesFree { gaveValue := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- negotiable doc outstanding, not surrendered or enjoined (P01): lien does not attach
#guard (lienAttaches { negotiableDocOutstanding := true } == false)

-- doc surrendered to bailee (P01): unless clause: surrender
#guard (lienAttaches { negotiableDocOutstanding := true, docSurrenderedToBailee := true, docSurrenderedToBaileeOrCourt := true } == true)

-- negotiation enjoined (P01): unless clause: enjoined
#guard (lienAttaches { negotiableDocOutstanding := true, negotiationEnjoined := true } == true)

-- surrendered and enjoined (P01): both
#guard (lienAttaches { negotiableDocOutstanding := true, docSurrenderedToBailee := true, docSurrenderedToBaileeOrCourt := true, negotiationEnjoined := true } == true)

-- surrendered to court only (P01): P01 needs surrender to the bailee, not the court
#guard (lienAttaches { negotiableDocOutstanding := true, docSurrenderedToBaileeOrCourt := true } == false)

-- no surrender, cannot compel (P02): P02
#guard (baileeMayBeCompelled { negotiableDocOutstanding := true } == false)

-- surrendered to bailee, compel (P02): surrender to bailee
#guard (baileeMayBeCompelled { negotiableDocOutstanding := true, docSurrenderedToBailee := true, docSurrenderedToBaileeOrCourt := true } == true)

-- surrendered to court, compel (P02): surrender to court suffices in P02
#guard (baileeMayBeCompelled { negotiableDocOutstanding := true, docSurrenderedToBaileeOrCourt := true } == true)

-- enjoined but not surrendered, cannot compel (P01 P02): P02 requires surrender even if lien attaches
#guard (baileeMayBeCompelled { negotiableDocOutstanding := true, negotiationEnjoined := true } == false)

-- purchaser for value without notice (P03): P03
#guard (purchaserTakesFree { negotiableDocOutstanding := true, isPurchaserOfDocument := true, gaveValue := true } == true)

-- purchaser without value (P03): value required
#guard (purchaserTakesFree { negotiableDocOutstanding := true, isPurchaserOfDocument := true, gaveValue := false } == false)

-- purchaser with notice (P03): must be without notice
#guard (purchaserTakesFree { negotiableDocOutstanding := true, isPurchaserOfDocument := true, gaveValue := true, hadNoticeOfProcessOrInjunction := true } == false)

-- not a purchaser (P03): must be a purchaser
#guard (purchaserTakesFree { negotiableDocOutstanding := true, isPurchaserOfDocument := false, gaveValue := true } == false)

end CaliforniaLaw.COM.S7602
