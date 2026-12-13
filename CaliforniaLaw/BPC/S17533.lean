/-!
# Business and Professions Code § 17533

Status: **passed**

## The law

Stats. 1998, Ch. 599, Sec. 10 (SB 597, 1997-98 session). In force from 1999-01-01.

**P01** It is unlawful for any proprietor or publisher of any newspaper or periodical, including any newspaper or periodical published over the Internet, willfully and knowingly to misrepresent the circulation of the newspaper or periodical, for the purpose of securing advertising or other patronage.
-/

/-!
## Choices made where the text is open

- "Willfully and knowingly" is read as two separate requirements, both needed.
-/

namespace CaliforniaLaw.BPC.S17533

/-- Facts about one statement about a newspaper or periodical's circulation (P01). -/
structure Case where
  /-- The person is a proprietor or publisher of the newspaper or periodical (P01). -/
  isProprietorOrPublisher : Bool := false
  /-- The publication is a newspaper or periodical, including one published over the Internet (P01). -/
  isNewspaperOrPeriodical : Bool := true
  /-- The circulation was misrepresented (P01). -/
  misrepresentedCirculation : Bool := false
  /-- The misrepresentation was willful (P01). -/
  willful : Bool := false
  /-- The person knew it was a misrepresentation (P01). -/
  knowing : Bool := false
  /-- The purpose was to secure advertising or other patronage (P01). -/
  forPurposeOfSecuringPatronage : Bool := false
  deriving DecidableEq, Repr

/-- Whether the conduct is unlawful under this section: 1 if unlawful, 0 if not (P01). Does not
cover penalties or other laws. -/
/- P01: "It is unlawful for any proprietor or publisher of any newspaper or periodical, including any newspaper
or periodical published over the Internet, willfully and knowingly to misrepresent the circulation of the
newspaper or periodical, for the purpose of securing advertising or other patronage."
"willfully and knowingly": both required. -/
def isUnlawful (c : Case) : Nat :=
  if c.isProprietorOrPublisher && c.isNewspaperOrPeriodical && c.misrepresentedCirculation
      && c.willful && c.knowing && c.forPurposeOfSecuringPatronage then 1 else 0

#guard isUnlawful { isProprietorOrPublisher := true, misrepresentedCirculation := true, willful := true, knowing := true, forPurposeOfSecuringPatronage := true } == 1
#guard isUnlawful { isProprietorOrPublisher := true, misrepresentedCirculation := true, willful := false, knowing := true, forPurposeOfSecuringPatronage := true } == 0
#guard isUnlawful { isProprietorOrPublisher := true, misrepresentedCirculation := true, willful := true, knowing := false, forPurposeOfSecuringPatronage := true } == 0
#guard isUnlawful { isProprietorOrPublisher := true, misrepresentedCirculation := true, willful := true, knowing := true, forPurposeOfSecuringPatronage := false } == 0
#guard isUnlawful { isProprietorOrPublisher := false, misrepresentedCirculation := true, willful := true, knowing := true, forPurposeOfSecuringPatronage := true } == 0
#guard isUnlawful { isProprietorOrPublisher := true, misrepresentedCirculation := false, willful := true, knowing := true, forPurposeOfSecuringPatronage := true } == 0
#guard isUnlawful { isProprietorOrPublisher := true, isNewspaperOrPeriodical := false, misrepresentedCirculation := true, willful := true, knowing := true, forPurposeOfSecuringPatronage := true } == 0
#guard isUnlawful {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements present (P01): every element met
#guard (isUnlawful {isProprietorOrPublisher := true, misrepresentedCirculation := true, willful := true, knowing := true, forPurposeOfSecuringPatronage := true} == 1)

-- not proprietor or publisher (P01): only proprietors or publishers
#guard (isUnlawful {isProprietorOrPublisher := false, misrepresentedCirculation := true, willful := true, knowing := true, forPurposeOfSecuringPatronage := true} == 0)

-- not a newspaper or periodical (P01): must be newspaper or periodical
#guard (isUnlawful {isProprietorOrPublisher := true, isNewspaperOrPeriodical := false, misrepresentedCirculation := true, willful := true, knowing := true, forPurposeOfSecuringPatronage := true} == 0)

-- no misrepresentation (P01): no misrepresentation
#guard (isUnlawful {isProprietorOrPublisher := true, misrepresentedCirculation := false, willful := true, knowing := true, forPurposeOfSecuringPatronage := true} == 0)

-- willful but not knowing (P01): willfully AND knowingly
#guard (isUnlawful {isProprietorOrPublisher := true, misrepresentedCirculation := true, willful := true, knowing := false, forPurposeOfSecuringPatronage := true} == 0)

-- knowing but not willful (P01): willfully AND knowingly
#guard (isUnlawful {isProprietorOrPublisher := true, misrepresentedCirculation := true, willful := false, knowing := true, forPurposeOfSecuringPatronage := true} == 0)

-- no patronage purpose (P01): must be for securing advertising or patronage
#guard (isUnlawful {isProprietorOrPublisher := true, misrepresentedCirculation := true, willful := true, knowing := true, forPurposeOfSecuringPatronage := false} == 0)

-- defaults (P01): nothing present
#guard (isUnlawful {} == 0)

-- only misrepresentation missing purpose and willful (P01): missing willful and purpose
#guard (isUnlawful {isProprietorOrPublisher := true, misrepresentedCirculation := true, knowing := true} == 0)

-- explicit newspaper true, all elements (P01): every element met (Internet publications included)
#guard (isUnlawful {isProprietorOrPublisher := true, isNewspaperOrPeriodical := true, misrepresentedCirculation := true, willful := true, knowing := true, forPurposeOfSecuringPatronage := true} == 1)

-- non-publisher with everything else (P01): default not proprietor/publisher
#guard (isUnlawful {misrepresentedCirculation := true, willful := true, knowing := true, forPurposeOfSecuringPatronage := true} == 0)

-- publisher, not newspaper, nothing else (P01): no misrepresentation
#guard (isUnlawful {isProprietorOrPublisher := true, isNewspaperOrPeriodical := false} == 0)

end CaliforniaLaw.BPC.S17533
