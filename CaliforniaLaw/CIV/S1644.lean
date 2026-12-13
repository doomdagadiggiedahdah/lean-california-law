/-!
# Civil Code § 1644

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** The words of a contract are to be understood in their ordinary and popular sense, rather than according to their strict legal meaning; unless used by the parties in a technical sense, or unless a special meaning is given to them by usage, in which case the latter must be followed.
-/

/-!
## Choices made where the text is open

- "in which case the latter must be followed": does "the latter" mean the special meaning by usage only, or whichever special basis applies (technical or usage)? Plainest reading used: whichever special basis applies governs.
- If both a technical sense used by the parties and a usage meaning exist, which prevails? The header allows only one basis, so this is not modelled.
- Whether a word was in fact used in a technical sense or has a usage meaning is a question for the court; taken as given facts.
-/

/-!
## Points a checker marked as unclear or missing

- 'the latter must be followed' is read as 'the technical/special meaning governs'. This is the natural reading.
- MeaningBasis is a single choice, so a case where the parties used a technical sense AND usage gives a different special meaning cannot be expressed. The text does not rank the two exceptions.
-/

namespace CaliforniaLaw.CIV.S1644

/-- What special sense, if any, governs the words of a contract (P01). -/
inductive MeaningBasis where
  /-- The parties neither used the words in a technical sense nor was a special meaning given by usage (P01). -/
  | neither
  /-- The parties used the words in a technical sense (P01). -/
  | technicalByParties
  /-- A special meaning is given to the words by usage (P01). -/
  | specialByUsage
  deriving DecidableEq, Repr

/-- Facts about a contract word (P01). -/
structure Case where
  /-- Which special basis, if any, applies to the word (P01). -/
  basis : MeaningBasis := MeaningBasis.neither
  deriving DecidableEq, Repr

/-- Which meaning governs: 0 = ordinary and popular sense, 1 = technical sense used by the parties, 2 = special meaning given by usage. It does NOT say what the meaning actually is. -/
-- "The words of a contract are to be understood in their ordinary and popular sense, rather
-- than according to their strict legal meaning; unless used by the parties in a technical
-- sense, or unless a special meaning is given to them by usage, in which case the latter
-- must be followed."
-- Both "unless" clauses displace the ordinary sense; each basis gives its own meaning.
def governingMeaning (c : Case) : Nat :=
  match c.basis with
  | MeaningBasis.neither => 0
  | MeaningBasis.technicalByParties => 1
  | MeaningBasis.specialByUsage => 2

#guard governingMeaning {} == 0
#guard governingMeaning { basis := MeaningBasis.neither } == 0
#guard governingMeaning { basis := MeaningBasis.technicalByParties } == 1
#guard governingMeaning { basis := MeaningBasis.specialByUsage } == 2
#guard governingMeaning { basis := MeaningBasis.technicalByParties } != 0
#guard governingMeaning { basis := MeaningBasis.specialByUsage } != 1
#guard governingMeaning { basis := MeaningBasis.neither } != 2
#guard governingMeaning { basis := MeaningBasis.specialByUsage } == 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default ordinary sense (P01): ordinary and popular sense
#guard (governingMeaning {} == 0)

-- neither explicit (P01): no exception applies
#guard (governingMeaning {basis := MeaningBasis.neither} == 0)

-- neither is not technical (P01): strict legal/technical meaning is not used by default
#guard (governingMeaning {basis := MeaningBasis.neither} != 1)

-- neither is not usage (P01): no usage meaning
#guard (governingMeaning {basis := MeaningBasis.neither} != 2)

-- technical sense by parties (P01): used by the parties in a technical sense; the latter must be followed
#guard (governingMeaning {basis := MeaningBasis.technicalByParties} == 1)

-- technical not ordinary (P01): exception displaces ordinary sense
#guard (governingMeaning {basis := MeaningBasis.technicalByParties} != 0)

-- technical not usage (P01): technical sense of parties
#guard (governingMeaning {basis := MeaningBasis.technicalByParties} != 2)

-- special meaning by usage (P01): special meaning given by usage must be followed
#guard (governingMeaning {basis := MeaningBasis.specialByUsage} == 2)

-- usage not ordinary (P01): exception displaces ordinary sense
#guard (governingMeaning {basis := MeaningBasis.specialByUsage} != 0)

-- usage not technical (P01): usage meaning
#guard (governingMeaning {basis := MeaningBasis.specialByUsage} != 1)

-- result range ordinary (P01): ordinary sense
#guard (decide (governingMeaning {basis := MeaningBasis.neither} = 0))

-- result range usage (P01): usage
#guard (decide (governingMeaning {basis := MeaningBasis.specialByUsage} = 2))

end CaliforniaLaw.CIV.S1644
