/-!
# Labor Code § 1011

Status: **passed**

## The law

Stats. 1983, Ch. 1092, Sec. 198. In force from 1984-01-01.

**P01** A person engaged in the production, manufacture, or sale of any article of merchandise in this state, shall not, by any label placed or impressed upon such article, or upon its container, misrepresent or falsely state any of the following as to the production of such article:

**P02** (a) The kind, character, or nature of the labor employed.

**P03** (b) The extent of the labor employed.

**P04** (c) The number or kind of persons exclusively employed.

**P05** (d) That a particular or distinctive class or character of laborers was wholly and exclusively employed, when in fact another class, or character, or distinction of laborers was used or employed either jointly or in anywise supplementary to such exclusive class, character, or distinction of laborers.

**P06** Violation of any provision of this section is a misdemeanor punishable by a fine of not less than one hundred dollars ($100) nor more than one thousand dollars ($1,000), or by imprisonment for not less than 20 nor more than 90 days, or both.
-/

/-!
## Choices made where the text is open

- The 20-day minimum jail term in P06 has no function in the header, so it is not modelled. The header may be missing a minimum-jail-days function.
-/

/-!
## Points a checker marked as unclear or missing

- No function gives the 20-day minimum term of imprisonment in P06. The code acknowledges this. The fine range of $100 to $1,000 and the 90-day maximum are correct.
-/

namespace CaliforniaLaw.LAB.S1011

/-- Facts about one label on one article of merchandise or its container. -/
structure Case where
  /-- The person is engaged in the production, manufacture, or sale of the article in this state (P01). -/
  engagedInProductionManufactureOrSaleInState : Bool := true
  /-- The statement is on a label placed or impressed on the article or on its container (P01). -/
  statementOnLabel : Bool := true
  /-- The label misrepresents or falsely states the kind, character, or nature of the labor employed in producing the article (P02). -/
  misstatesKindOfLabor : Bool := false
  /-- The label misrepresents or falsely states the extent of the labor employed (P03). -/
  misstatesExtentOfLabor : Bool := false
  /-- The label misrepresents or falsely states the number or kind of persons exclusively employed (P04). -/
  misstatesNumberOrKindExclusivelyEmployed : Bool := false
  /-- The label states that a particular class of laborers was wholly and exclusively employed when another class was used, jointly or supplementary (P05). -/
  falselyClaimsExclusiveClassOfLaborers : Bool := false
  deriving DecidableEq, Repr

/-- True if the person violates this section (and so commits a misdemeanor) (P01-P06). Does NOT cover the punishment. -/
/- "A person engaged in the production, manufacture, or sale of any article of merchandise in this
   state, shall not, by any label placed or impressed upon such article, or upon its container,
   misrepresent or falsely state any of the following ...: (a) ... (b) ... (c) ... (d) ..."
   Any one of the four suffices. -/
def isViolation (c : Case) : Bool :=
  c.engagedInProductionManufactureOrSaleInState && c.statementOnLabel
    && (c.misstatesKindOfLabor || c.misstatesExtentOfLabor
        || c.misstatesNumberOrKindExclusivelyEmployed || c.falselyClaimsExclusiveClassOfLaborers)

/-- Maximum fine in cents on a violation (P06); 0 if no violation. Does NOT cover imprisonment. -/
/- "a fine of not less than one hundred dollars ($100) nor more than one thousand dollars ($1,000)" -/
def maxFineCents (c : Case) : Nat :=
  if isViolation c then 100000 else 0

/-- Minimum fine in cents if a fine is imposed on a violation (P06); 0 if no violation. Does NOT cover imprisonment. -/
/- "not less than one hundred dollars ($100)" = 10000 cents. -/
def minFineCents (c : Case) : Nat :=
  if isViolation c then 10000 else 0

/-- Maximum imprisonment in days on a violation (P06); 0 if no violation. Does NOT cover fines. -/
/- "imprisonment for not less than 20 nor more than 90 days, or both." (the 20-day minimum has no
   signature here and is not modelled) -/
def maxJailDays (c : Case) : Nat :=
  if isViolation c then 90 else 0

#guard !isViolation {}
#guard isViolation { misstatesKindOfLabor := true }
#guard isViolation { misstatesExtentOfLabor := true }
#guard isViolation { misstatesNumberOrKindExclusivelyEmployed := true }
#guard isViolation { falselyClaimsExclusiveClassOfLaborers := true }
#guard !isViolation { misstatesKindOfLabor := true, statementOnLabel := false }
#guard !isViolation { misstatesKindOfLabor := true, engagedInProductionManufactureOrSaleInState := false }
#guard maxFineCents { misstatesKindOfLabor := true } == 100000
#guard minFineCents { misstatesKindOfLabor := true } == 10000
#guard maxJailDays { misstatesKindOfLabor := true } == 90
#guard maxFineCents {} == 0
#guard minFineCents {} == 0
#guard maxJailDays {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no misstatement (P01): no listed misstatement
#guard (isViolation {} == false)

-- kind of labor (P02): (a)
#guard (isViolation { misstatesKindOfLabor := true } == true)

-- extent of labor (P03): (b)
#guard (isViolation { misstatesExtentOfLabor := true } == true)

-- number exclusively employed (P04): (c)
#guard (isViolation { misstatesNumberOrKindExclusivelyEmployed := true } == true)

-- false exclusive class (P05): (d)
#guard (isViolation { falselyClaimsExclusiveClassOfLaborers := true } == true)

-- not engaged in state (P01): must be engaged in production/manufacture/sale in state
#guard (isViolation { engagedInProductionManufactureOrSaleInState := false, misstatesKindOfLabor := true } == false)

-- not on label (P01): must be by label
#guard (isViolation { statementOnLabel := false, misstatesExtentOfLabor := true } == false)

-- several misstatements (P02 P03 P05): any one suffices
#guard (isViolation { misstatesKindOfLabor := true, misstatesExtentOfLabor := true, falselyClaimsExclusiveClassOfLaborers := true } == true)

-- max fine on violation (P06): not more than $1,000
#guard (maxFineCents { misstatesKindOfLabor := true } == 100000)

-- min fine on violation (P06): not less than $100
#guard (minFineCents { misstatesKindOfLabor := true } == 10000)

-- max jail on violation (P06): not more than 90 days
#guard (maxJailDays { misstatesKindOfLabor := true } == 90)

-- penalties zero without violation (P06): no violation
#guard (maxFineCents {} == 0 && minFineCents {} == 0 && maxJailDays {} == 0)

-- penalties zero not on label (P01 P06): no violation
#guard (maxFineCents { statementOnLabel := false, misstatesKindOfLabor := true } == 0 && minFineCents { statementOnLabel := false, misstatesKindOfLabor := true } == 0 && maxJailDays { statementOnLabel := false, misstatesKindOfLabor := true } == 0)

-- penalties for exclusive class claim (P05 P06): violation penalties
#guard (maxFineCents { falselyClaimsExclusiveClassOfLaborers := true } == 100000 && minFineCents { falselyClaimsExclusiveClassOfLaborers := true } == 10000 && maxJailDays { falselyClaimsExclusiveClassOfLaborers := true } == 90)

-- not engaged, not on label (P01): neither condition
#guard (isViolation { engagedInProductionManufactureOrSaleInState := false, statementOnLabel := false, misstatesNumberOrKindExclusivelyEmployed := true } == false)

end CaliforniaLaw.LAB.S1011
