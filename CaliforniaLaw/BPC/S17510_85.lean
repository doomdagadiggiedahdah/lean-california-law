/-!
# Business and Professions Code § 17510.85

Status: **passed**

## The law

Stats. 2015, Ch. 299, Sec. 1 (AB 556, 2015-16 session). In force from 2016-01-01.

**P01** (a) An individual, corporation, or other legal entity who for compensation solicits funds or other property in this state for charitable purposes shall disclose prior to an oral solicitation or sales solicitation made by direct personal contact, radio, television, telephone, or over the Internet, or at the same time as a written solicitation or sales solicitation:

**P02** (1) That the solicitation or sales solicitation is being conducted by a commercial fundraiser for charitable purposes.

**P03** (2) The name of the commercial fundraiser for charitable purposes as registered with the Attorney General pursuant to Section
12599 of the Government Code.

**P04** (b) The disclosures required pursuant to this section, if printed or if presented electronically, shall be in at least 12-point type, and shall be clear and conspicuous, as defined in Section 17601.
-/

/-!
## Choices made where the text is open

- P01: timing. For oral media (personal contact, radio, television, telephone, Internet) I require disclosure "prior to" the solicitation. For written I require "at the same time as". So "same" fails for oral media, and "before" fails for written. Please confirm, or say that either is fine.
- P01: a solicitation by a medium not listed (Medium.other) is read as NOT requiring disclosure. Please confirm. If it is not required, disclosureCompliant accepts any timing except afterOrNever for that medium.
- P04: "if printed or if presented electronically" is read as the printedOrElectronic flag, whatever the medium. Oral-only disclosures (printedOrElectronic false) have no size or conspicuousness test. "At least 12-point" means 12 passes, 11 fails.
- P04: "clear and conspicuous" is defined in Section 17601, which is not in this text. I use the given fact clearAndConspicuous as is.
- P01: "for compensation", "in this state" and "for charitable purposes" are all required for the duty.
- P03: whether the name matches the registered name is taken as the fact disclosedRegisteredName.
- Medium `other` (neither listed oral medium nor written): whether disclosure is required, and what timing applies, is not stated.
- Written solicitation with disclosures made before (not at the same time): whether earlier disclosure satisfies "at the same time as" is not stated.
- Internet solicitation that is in written form: whether "prior to" or "at the same time as" governs is ambiguous.
-/

/-!
## Points a checker marked as unclear or missing

- for media outside the listed oral channels and written solicitations (Medium.other), the code imposes no duty. P01 gives timing only for listed oral media and written solicitations, so this is a fair reading.
- for written solicitations, the code accepts only Timing.same and rejects a disclosure made before. P01 says 'at the same time as', so the strict reading is fair. Likewise, oral solicitations need Timing.before ('prior to'), and a same-time disclosure fails.
- 'clear and conspicuous' as defined in Section 17601 is a single Bool; that definition is outside the section's text.
-/

namespace CaliforniaLaw.BPC.S17510_85

/-- How the solicitation was made (P01). -/
inductive Medium where
  /-- Direct personal contact. -/
  | directPersonal
  /-- Radio. -/
  | radio
  /-- Television. -/
  | television
  /-- Telephone. -/
  | telephone
  /-- Over the Internet. -/
  | internet
  /-- A written solicitation or sales solicitation. -/
  | written
  /-- Any other way. -/
  | other
  deriving DecidableEq, Repr

/-- When the disclosures were made relative to the solicitation (P01). -/
inductive Timing where
  /-- Before the solicitation. -/
  | before
  /-- At the same time as the solicitation. -/
  | same
  /-- After the solicitation, or never. -/
  | afterOrNever
  deriving DecidableEq, Repr

/-- One charitable solicitation (BPC 17510.85). -/
structure Case where
  /-- P01: the solicitor is paid (compensation) for soliciting. -/
  forCompensation : Bool := true
  /-- P01: funds or property are solicited in California. -/
  inThisState : Bool := true
  /-- P01: the solicitation is for charitable purposes. -/
  charitablePurposes : Bool := true
  /-- P01: the medium of the solicitation. -/
  medium : Medium := Medium.written
  /-- P01: when the disclosures were made. -/
  timing : Timing := Timing.same
  /-- P02: the disclosure said it is conducted by a commercial fundraiser for charitable purposes. -/
  disclosedCommercialFundraiser : Bool := false
  /-- P03: the disclosure gave the fundraiser's name as registered with the Attorney General. -/
  disclosedRegisteredName : Bool := false
  /-- P04: the disclosures were printed or presented electronically. -/
  printedOrElectronic : Bool := false
  /-- P04: type size in points of the printed/electronic disclosures (0 if none). -/
  typePoints : Nat := 0
  /-- P04: the disclosures were clear and conspicuous (as defined in Section 17601, left to the observer). -/
  clearAndConspicuous : Bool := false
  deriving DecidableEq, Repr

/-- Whether the solicitor is required to make the disclosures at all (P01). Does not cover whether they were made correctly. -/
-- "An individual, corporation, or other legal entity who for compensation solicits funds or other
-- property in this state for charitable purposes shall disclose prior to an oral solicitation or
-- sales solicitation made by direct personal contact, radio, television, telephone, or over the
-- Internet, or at the same time as a written solicitation or sales solicitation"
-- Reading: other media are not covered (the open points above).
def disclosureRequired (c : Case) : Bool :=
  c.forCompensation && c.inThisState && c.charitablePurposes
    && (match c.medium with
        | Medium.other => false
        | _ => true)

/-- Whether the disclosures made fully satisfy the section (content, timing, and for printed/electronic form size and conspicuousness). False if not required is NOT implied; callers combine with disclosureRequired. -/
-- "(1) That the solicitation or sales solicitation is being conducted by a commercial fundraiser
-- for charitable purposes. (2) The name of the commercial fundraiser ... as registered with the
-- Attorney General"
-- "(b) The disclosures ..., if printed or if presented electronically, shall be in at least
-- 12-point type, and shall be clear and conspicuous"
-- Timing: oral media "prior to"; written "at the same time as"; other media: any but afterOrNever.
def disclosureCompliant (c : Case) : Bool :=
  c.disclosedCommercialFundraiser && c.disclosedRegisteredName
    && (match c.medium with
        | Medium.written => c.timing == Timing.same
        | Medium.other => c.timing != Timing.afterOrNever
        | _ => c.timing == Timing.before)
    && (!c.printedOrElectronic || (decide (12 ≤ c.typePoints) && c.clearAndConspicuous))

-- Tests
def testDisc : Case := { disclosedCommercialFundraiser := true, disclosedRegisteredName := true }

#guard disclosureRequired {} == true
#guard disclosureRequired { forCompensation := false } == false
#guard disclosureRequired { inThisState := false } == false
#guard disclosureRequired { charitablePurposes := false } == false
#guard disclosureRequired { medium := Medium.other } == false
#guard disclosureRequired { medium := Medium.telephone } == true
#guard disclosureCompliant testDisc == true
#guard disclosureCompliant { testDisc with disclosedCommercialFundraiser := false } == false
#guard disclosureCompliant { testDisc with disclosedRegisteredName := false } == false
#guard disclosureCompliant { testDisc with timing := Timing.before } == false
#guard disclosureCompliant { testDisc with medium := Medium.radio, timing := Timing.before } == true
#guard disclosureCompliant { testDisc with medium := Medium.radio, timing := Timing.same } == false
#guard disclosureCompliant { testDisc with timing := Timing.afterOrNever } == false
#guard disclosureCompliant { testDisc with printedOrElectronic := true, typePoints := 12, clearAndConspicuous := true } == true
#guard disclosureCompliant { testDisc with printedOrElectronic := true, typePoints := 11, clearAndConspicuous := true } == false
#guard disclosureCompliant { testDisc with printedOrElectronic := true, typePoints := 13, clearAndConspicuous := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- paid charitable solicitation in CA (P01): for compensation, in this state, charitable purposes
#guard (disclosureRequired {} == true)

-- unpaid solicitor (P01): duty applies only to those soliciting for compensation
#guard (disclosureRequired {forCompensation := false} == false)

-- outside California (P01): solicits in this state
#guard (disclosureRequired {inThisState := false} == false)

-- not charitable (P01): for charitable purposes
#guard (disclosureRequired {charitablePurposes := false} == false)

-- telephone solicitation required (P01): telephone listed
#guard (disclosureRequired {medium := .telephone} == true)

-- written, same time, 12 pt, clear, both items (P01 P02 P03 P04): exactly at 12-point minimum
#guard (disclosureCompliant {medium := .written, timing := .same, disclosedCommercialFundraiser := true, disclosedRegisteredName := true, printedOrElectronic := true, typePoints := 12, clearAndConspicuous := true} == true)

-- written, 11 pt (P04): below at least 12-point type
#guard (disclosureCompliant {medium := .written, timing := .same, disclosedCommercialFundraiser := true, disclosedRegisteredName := true, printedOrElectronic := true, typePoints := 11, clearAndConspicuous := true} == false)

-- written, 13 pt (P04): above 12-point minimum
#guard (disclosureCompliant {medium := .written, timing := .same, disclosedCommercialFundraiser := true, disclosedRegisteredName := true, printedOrElectronic := true, typePoints := 13, clearAndConspicuous := true} == true)

-- written, 12 pt, not clear (P04): must be clear and conspicuous
#guard (disclosureCompliant {medium := .written, timing := .same, disclosedCommercialFundraiser := true, disclosedRegisteredName := true, printedOrElectronic := true, typePoints := 12, clearAndConspicuous := false} == false)

-- missing registered name (P03): name as registered must be disclosed
#guard (disclosureCompliant {medium := .written, timing := .same, disclosedCommercialFundraiser := true, disclosedRegisteredName := false, printedOrElectronic := true, typePoints := 12, clearAndConspicuous := true} == false)

-- missing commercial-fundraiser statement (P02): must disclose conducted by commercial fundraiser
#guard (disclosureCompliant {medium := .written, timing := .same, disclosedCommercialFundraiser := false, disclosedRegisteredName := true, printedOrElectronic := true, typePoints := 12, clearAndConspicuous := true} == false)

-- written, disclosed after (P01): must be at same time as written solicitation
#guard (disclosureCompliant {medium := .written, timing := .afterOrNever, disclosedCommercialFundraiser := true, disclosedRegisteredName := true, printedOrElectronic := true, typePoints := 12, clearAndConspicuous := true} == false)

-- telephone, oral, before (P01 P02 P03 P04): prior to oral solicitation; not printed so type rule does not apply
#guard (disclosureCompliant {medium := .telephone, timing := .before, disclosedCommercialFundraiser := true, disclosedRegisteredName := true} == true)

-- telephone, same time (P01): oral solicitation needs disclosure prior
#guard (disclosureCompliant {medium := .telephone, timing := .same, disclosedCommercialFundraiser := true, disclosedRegisteredName := true} == false)

-- telephone, after (P01): not prior
#guard (disclosureCompliant {medium := .telephone, timing := .afterOrNever, disclosedCommercialFundraiser := true, disclosedRegisteredName := true} == false)

-- internet, before, electronic 12 pt clear (P01 P04): prior, electronic at 12 point and clear
#guard (disclosureCompliant {medium := .internet, timing := .before, disclosedCommercialFundraiser := true, disclosedRegisteredName := true, printedOrElectronic := true, typePoints := 12, clearAndConspicuous := true} == true)

-- internet, before, electronic 11 pt (P01 P04): electronic disclosure under 12 point
#guard (disclosureCompliant {medium := .internet, timing := .before, disclosedCommercialFundraiser := true, disclosedRegisteredName := true, printedOrElectronic := true, typePoints := 11, clearAndConspicuous := true} == false)

-- radio, before, no disclosures (P01 P02 P03): neither required item disclosed
#guard (disclosureCompliant {medium := .radio, timing := .before} == false)

end CaliforniaLaw.BPC.S17510_85
