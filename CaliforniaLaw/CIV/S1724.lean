/-!
# Civil Code § 1724

Status: **passed**

## The law

Stats. 2021, Ch. 594, Sec. 1 (AB 1391, 2021-22 session). In force from 2022-01-01.

**P01** (a) As used in this section:

**P02** (1) “Authorized person” means a person who has come to possess or access the data lawfully and who continues to maintain the legal authority to possess, access, or use that data, under state or federal law, as applicable.

**P03** (2) “Data” has the same meaning as defined in Section 502 of the Penal Code.

**P04** (b) It is unlawful for a person to sell data, or sell access to data, that the person has obtained or accessed
pursuant to the commission of a crime.

**P05** (c) It is unlawful for a person, who is not an authorized person, to purchase or use data from a source that the person knows or reasonably should know has obtained or accessed that data through the commission of a crime.

**P06** (d) This section shall not be construed to limit the constitutional rights of the public, the rights of whistleblowers, and the press regarding matters of public concern, including, but not limited to, those described in Bartnicki v.

**P07** Vopper, (2001) 532 U.S. 514.

**P08** (e) This section does not limit providing or obtaining data in an otherwise lawful manner for the purpose of protecting a computer system or data stored in a computer system or protecting an individual from risk of identity theft or fraud.

**P09** (f) The court in an action pursuant to this section may award equitable relief, including, but not limited to, an injunction, costs, and any other relief the court deems proper.

**P10** (g) Liability under this section shall not limit or preclude liability under any other law.

**P11** (h) A violation of this section shall not constitute a crime.
-/

/-!
## Choices made where the text is open

- Subdivisions (d) and (e) are applied to every act (sell, purchase, use) so that either flag makes the act not unlawful. (e) literally speaks of "providing or obtaining" data, so does it cover use? Confirm.
- Whether (d)'s protection for constitutional, whistleblower and press rights is a complete exemption or only a rule of construction is left to a court; it is modelled as a complete exemption through the given flag.
- In (c), the "authorized person" test is read as applying to the purchaser or user only; sellers under (b) are liable whether or not authorized.
- Subdivision (b) is read to require only that the seller obtained the data by a crime, with no knowledge element.
- Use (as opposed to providing or obtaining) of crime-sourced data for a protective purpose: P08 speaks of "providing or obtaining data", so whether it shields "use" is unclear.
- Selling crime-obtained data with protectiveLawfulPurpose set: P08 requires an "otherwise lawful manner", which may be inconsistent with data obtained by crime; outcome unclear.
- Selling data by a person flagged as an authorized person while also obtainedThroughCrime: P04 has no authorized-person exception, but the facts are contradictory.
-/

/-!
## Points a checker marked as unclear or missing

- P08 covers 'providing or obtaining' data. The code applies the protective-purpose carve-out to every act, including 'use'. Use is arguably neither providing nor obtaining, but a protective use that follows a lawful protective obtaining fits fairly. The field already requires that the conduct be 'otherwise lawful', so this is a defensible reading.
- P06 is a rule of construction ('shall not be construed to limit'), not an express exemption. The code treats a protectedPublicConcernSpeech flag as fully defeating liability. Given that the flag means the act is constitutionally protected, this is a fair reading.
- P04 has no authorized-person exception, and the code correctly ignores isAuthorizedPerson for sales. obtainedThroughCrime has to mean the person's own crime for sales and the source's crime for purchase/use. The field doc says this, but a single Bool serves both roles.
- 'Data' is defined by reference to Penal Code 502 (P03), which is not in the files. Whether the information counts as data is assumed rather than modeled.
- Remedies (P09), preservation of other liability (P10), and non-criminality (P11) are not modeled. This does not change the unlawfulness answer.
-/

namespace CaliforniaLaw.CIV.S1724

/-- What the person did with the data (P04, P05). -/
inductive DataAct where
  /-- Sold the data (P04). -/
  | sellData
  /-- Sold access to the data (P04). -/
  | sellAccess
  /-- Purchased the data (P05). -/
  | purchase
  /-- Used the data (P05). -/
  | use
  deriving DecidableEq, Repr

/-- One situation under Civil Code 1724. -/
structure Case where
  /-- The act in question (P04, P05). -/
  act : DataAct := DataAct.sellData
  /-- True if the data (as defined in Penal Code 502) was obtained or accessed through the commission of a crime, by the person (for sale) or by the source (for purchase/use) (P04, P05). -/
  obtainedThroughCrime : Bool := false
  /-- True if the person came to possess or access the data lawfully and still has legal authority to possess, access or use it under state or federal law ("authorized person") (P02). -/
  isAuthorizedPerson : Bool := false
  /-- True if the person knows the source obtained the data through a crime (P05). -/
  knowsCrimeSource : Bool := false
  /-- True if the person reasonably should have known the source obtained the data through a crime (P05). -/
  shouldKnowCrimeSource : Bool := false
  /-- True if the act is protected as constitutional rights of the public, whistleblower or press rights on matters of public concern (P06). -/
  protectedPublicConcernSpeech : Bool := false
  /-- True if the data was provided or obtained in an otherwise lawful manner to protect a computer system or its data, or to protect an individual from identity theft or fraud (P08). -/
  protectiveLawfulPurpose : Bool := false
  deriving DecidableEq, Repr

/-- Whether the act is unlawful under this section (P04, P05, P06, P08). Unlawful here is NOT a crime (P11); this does not cover equitable relief (P09) or liability under other laws (P10). -/
/- (b) "It is unlawful for a person to sell data, or sell access to data, that the person has
   obtained or accessed pursuant to the commission of a crime."
   (c) "It is unlawful for a person, who is not an authorized person, to purchase or use data
   from a source that the person knows or reasonably should know has obtained or accessed that
   data through the commission of a crime."
   (d) "This section shall not be construed to limit the constitutional rights of the public,
   the rights of whistleblowers, and the press regarding matters of public concern".
   (e) "This section does not limit providing or obtaining data in an otherwise lawful manner for
   the purpose of protecting a computer system or data ... or protecting an individual from risk
   of identity theft or fraud."
   Reading chosen: (d) and (e) exceptions apply to every act, including use. -/
def unlawfulUnderSection (c : Case) : Bool :=
  let base : Bool :=
    match c.act with
    | DataAct.sellData => c.obtainedThroughCrime
    | DataAct.sellAccess => c.obtainedThroughCrime
    | DataAct.purchase =>
        !c.isAuthorizedPerson && c.obtainedThroughCrime && (c.knowsCrimeSource || c.shouldKnowCrimeSource)
    | DataAct.use =>
        !c.isAuthorizedPerson && c.obtainedThroughCrime && (c.knowsCrimeSource || c.shouldKnowCrimeSource)
  base && !c.protectedPublicConcernSpeech && !c.protectiveLawfulPurpose

-- Tests
#guard unlawfulUnderSection ({ act := DataAct.sellData, obtainedThroughCrime := true } : Case) == true
#guard unlawfulUnderSection ({ act := DataAct.sellAccess, obtainedThroughCrime := true } : Case) == true
#guard unlawfulUnderSection ({ act := DataAct.sellData, obtainedThroughCrime := false } : Case) == false
#guard unlawfulUnderSection ({ act := DataAct.sellData, obtainedThroughCrime := true, isAuthorizedPerson := true } : Case) == true
#guard unlawfulUnderSection ({ act := DataAct.purchase, obtainedThroughCrime := true, knowsCrimeSource := true } : Case) == true
#guard unlawfulUnderSection ({ act := DataAct.use, obtainedThroughCrime := true, shouldKnowCrimeSource := true } : Case) == true
#guard unlawfulUnderSection ({ act := DataAct.purchase, obtainedThroughCrime := true } : Case) == false
#guard unlawfulUnderSection ({ act := DataAct.purchase, obtainedThroughCrime := true, knowsCrimeSource := true, isAuthorizedPerson := true } : Case) == false
#guard unlawfulUnderSection ({ act := DataAct.use, obtainedThroughCrime := false, knowsCrimeSource := true } : Case) == false
#guard unlawfulUnderSection ({ act := DataAct.sellData, obtainedThroughCrime := true, protectedPublicConcernSpeech := true } : Case) == false
#guard unlawfulUnderSection ({ act := DataAct.purchase, obtainedThroughCrime := true, knowsCrimeSource := true, protectiveLawfulPurpose := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sell data obtained through crime (P04): unlawful to sell data obtained via crime
#guard (unlawfulUnderSection {act := DataAct.sellData, obtainedThroughCrime := true} == true)

-- sell access to data obtained through crime (P04): selling access also covered
#guard (unlawfulUnderSection {act := DataAct.sellAccess, obtainedThroughCrime := true} == true)

-- sell lawfully obtained data (P04): no crime
#guard (unlawfulUnderSection {act := DataAct.sellData, obtainedThroughCrime := false} == false)

-- sell access, no crime (P04): no crime
#guard (unlawfulUnderSection {act := DataAct.sellAccess, obtainedThroughCrime := false} == false)

-- purchase, knows crime source, not authorized (P05): knows source obtained via crime
#guard (unlawfulUnderSection {act := DataAct.purchase, obtainedThroughCrime := true, knowsCrimeSource := true} == true)

-- use, should know, not authorized (P05): reasonably should know
#guard (unlawfulUnderSection {act := DataAct.use, obtainedThroughCrime := true, shouldKnowCrimeSource := true} == true)

-- purchase, neither knows nor should know (P05): knowledge element missing
#guard (unlawfulUnderSection {act := DataAct.purchase, obtainedThroughCrime := true} == false)

-- use, neither knows nor should know (P05): knowledge element missing
#guard (unlawfulUnderSection {act := DataAct.use, obtainedThroughCrime := true} == false)

-- purchase by authorized person (P02 P05): P05 applies only to a person who is not an authorized person
#guard (unlawfulUnderSection {act := DataAct.purchase, obtainedThroughCrime := true, knowsCrimeSource := true, isAuthorizedPerson := true} == false)

-- use by authorized person, should know (P02 P05): authorized person excluded
#guard (unlawfulUnderSection {act := DataAct.use, obtainedThroughCrime := true, shouldKnowCrimeSource := true, isAuthorizedPerson := true} == false)

-- purchase, source not criminal (P05): source did not obtain via crime
#guard (unlawfulUnderSection {act := DataAct.purchase, obtainedThroughCrime := false} == false)

-- purchase for lawful protective purpose (P05 P08): section does not limit obtaining data lawfully to protect systems or individuals
#guard (unlawfulUnderSection {act := DataAct.purchase, obtainedThroughCrime := true, knowsCrimeSource := true, protectiveLawfulPurpose := true} == false)

-- use protected as public-concern speech (P05 P06): not construed to limit constitutional, whistleblower or press rights
#guard (unlawfulUnderSection {act := DataAct.use, obtainedThroughCrime := true, knowsCrimeSource := true, protectedPublicConcernSpeech := true} == false)

-- sell, protected public-concern act (P04 P06): a constitutionally protected act is not limited by this section
#guard (unlawfulUnderSection {act := DataAct.sellData, obtainedThroughCrime := true, protectedPublicConcernSpeech := true} == false)

-- purchase, knows and should know (P05): both knowledge prongs
#guard (unlawfulUnderSection {act := DataAct.purchase, obtainedThroughCrime := true, knowsCrimeSource := true, shouldKnowCrimeSource := true} == true)

end CaliforniaLaw.CIV.S1724
