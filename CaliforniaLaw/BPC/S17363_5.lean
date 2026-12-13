/-!
# Business and Professions Code § 17363.5

Status: **passed**

## The law

Stats. 1984, Ch. 544, Sec. 2. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** Any person advertising or offering for sale automatic dialing-announcing devices, as defined in Section 2871 of the Public Utilities Code, shall specify on all advertising therefor and in the instruction manual or other information included with the equipment that the equipment may be operated within California only in accordance with Article 1 (commencing with Section 2871) of Chapter 10 of Part 2 of Division 1 of the Public Utilities Code.

**P02** The person shall also provide a full copy of that article to each purchaser of the equipment, and shall also provide a full copy to each prospective purchaser upon request.
-/

/-!
## Choices made where the text is open

- P02 duty to give a copy to a purchaser: I required that the person still be one who advertises or offers for sale a defined device (the "person" of P01), even though a purchaser has already bought. A person should confirm that a seller who is no longer advertising is still bound.
- P01 requires the notice on "all advertising"; the model gives one yes/no per person, not per advertisement.
-/

/-!
## Points a checker marked as unclear or missing

- The code models only whether the P01 statement is required, not where it appears. It does not model whether every ad and the included information actually carry it.
-/

namespace CaliforniaLaw.BPC.S17363_5

/-- Who is receiving the article copy (P02). -/
inductive Recipient where
  /-- A person who has purchased the equipment. -/
  | purchaser
  /-- A person who has not purchased but is a prospective purchaser. -/
  | prospectivePurchaser
  deriving DecidableEq, Repr

/-- Facts about one person's advertising or sale of a device. -/
structure Case where
  /-- The person advertises or offers for sale the equipment (P01). -/
  advertisesOrOffers : Bool := false
  /-- The equipment is an automatic dialing-announcing device as defined in Public Utilities Code Section 2871 (P01); decided elsewhere, one yes/no. -/
  isDefinedDevice : Bool := false
  /-- The recipient asking about or receiving the article copy (P02). -/
  recipient : Recipient := Recipient.purchaser
  /-- The recipient has requested a copy of the article (P02); matters only for prospective purchasers. -/
  recipientRequestedCopy : Bool := false
  deriving DecidableEq, Repr

/-- Must the person specify, on all advertising and in the instruction manual or other information included with the equipment, the statement that the equipment may be operated in California only per Article 1 (commencing with PUC Section 2871) of Chapter 10 of Part 2 of Division 1 of the PUC (P01)? Does NOT cover penalties or the wording. -/
/- P01: "Any person advertising or offering for sale automatic dialing-announcing devices ... shall specify on all advertising therefor and in the instruction manual or other information included with the equipment that the equipment may be operated within California only in accordance with Article 1 ..." -/
def mustSpecifyNotice (c : Case) : Bool :=
  c.advertisesOrOffers && c.isDefinedDevice

/-- Must the person provide a full copy of that article to this recipient (P02)? Purchasers always; prospective purchasers only upon request. Does NOT cover timing or penalties. -/
/- P02: "The person shall also provide a full copy of that article to each purchaser of the equipment, and shall also provide a full copy to each prospective purchaser upon request."
   "upon request" attaches to prospective purchasers only. "The person" is the P01 person. -/
def mustProvideArticleCopy (c : Case) : Bool :=
  c.advertisesOrOffers && c.isDefinedDevice
  && (match c.recipient with
      | Recipient.purchaser => true
      | Recipient.prospectivePurchaser => c.recipientRequestedCopy)

#guard mustSpecifyNotice { advertisesOrOffers := true, isDefinedDevice := true } == true
#guard mustSpecifyNotice { advertisesOrOffers := true } == false
#guard mustSpecifyNotice { isDefinedDevice := true } == false
#guard mustSpecifyNotice {} == false
#guard mustProvideArticleCopy { advertisesOrOffers := true, isDefinedDevice := true } == true
#guard mustProvideArticleCopy { advertisesOrOffers := true, isDefinedDevice := true, recipient := Recipient.prospectivePurchaser } == false
#guard mustProvideArticleCopy { advertisesOrOffers := true, isDefinedDevice := true, recipient := Recipient.prospectivePurchaser, recipientRequestedCopy := true } == true
#guard mustProvideArticleCopy { advertisesOrOffers := true, isDefinedDevice := true, recipient := Recipient.purchaser, recipientRequestedCopy := false } == true
#guard mustProvideArticleCopy { advertisesOrOffers := true, recipient := Recipient.purchaser } == false
#guard mustProvideArticleCopy { isDefinedDevice := true, recipient := Recipient.prospectivePurchaser, recipientRequestedCopy := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- advertises defined device (P01): person advertising an ADAD must specify
#guard (mustSpecifyNotice {advertisesOrOffers := true, isDefinedDevice := true} == true)

-- advertises other equipment (P01): not an automatic dialing-announcing device
#guard (mustSpecifyNotice {advertisesOrOffers := true, isDefinedDevice := false} == false)

-- device but not advertising (P01): duty is on persons advertising or offering
#guard (mustSpecifyNotice {advertisesOrOffers := false, isDefinedDevice := true} == false)

-- defaults (P01): neither condition
#guard (mustSpecifyNotice {} == false)

-- notice duty regardless of recipient (P01): P01 duty does not depend on recipient
#guard (mustSpecifyNotice {advertisesOrOffers := true, isDefinedDevice := true, recipient := Recipient.prospectivePurchaser} == true)

-- purchaser, no request (P02): each purchaser gets a copy
#guard (mustProvideArticleCopy {advertisesOrOffers := true, isDefinedDevice := true, recipient := Recipient.purchaser, recipientRequestedCopy := false} == true)

-- purchaser, requested (P02): each purchaser gets a copy
#guard (mustProvideArticleCopy {advertisesOrOffers := true, isDefinedDevice := true, recipient := Recipient.purchaser, recipientRequestedCopy := true} == true)

-- prospective, no request (P02): prospective purchasers only upon request
#guard (mustProvideArticleCopy {advertisesOrOffers := true, isDefinedDevice := true, recipient := Recipient.prospectivePurchaser, recipientRequestedCopy := false} == false)

-- prospective, requested (P02): upon request
#guard (mustProvideArticleCopy {advertisesOrOffers := true, isDefinedDevice := true, recipient := Recipient.prospectivePurchaser, recipientRequestedCopy := true} == true)

-- not a defined device, prospective requested (P01 P02): duty only for ADAD sellers
#guard (mustProvideArticleCopy {advertisesOrOffers := true, isDefinedDevice := false, recipient := Recipient.prospectivePurchaser, recipientRequestedCopy := true} == false)

-- not advertising, purchaser (P01 P02): 'the person' is the advertiser/offeror
#guard (mustProvideArticleCopy {advertisesOrOffers := false, isDefinedDevice := true, recipient := Recipient.purchaser} == false)

-- not a device, purchaser (P01 P02): not an ADAD
#guard (mustProvideArticleCopy {advertisesOrOffers := true, isDefinedDevice := false, recipient := Recipient.purchaser} == false)

end CaliforniaLaw.BPC.S17363_5
