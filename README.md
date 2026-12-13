# California law in Lean

California's statutes as small rules you can run, one section of law at a time, in [Lean 4](https://lean-lang.org).
You give a rule the facts of a situation and it gives you the section's answer.

> **AI wrote and checked these rules. No lawyer has reviewed them, and this is not legal advice.**
> Lean confirms that each rule gives the listed answers. It can't confirm that the rule says what the law says.
> The official text is in every file so you can compare the two.

## An example

[Vehicle Code § 21212.5](CaliforniaLaw/VEH/S21212_5.lean) says you can't sell a class 3 electric bicycle to someone
under 16, with a fine of up to $250. Shortened, the rule is:

```lean
structure Case where
  isSale : Bool := false
  isClass3EBike : Bool := false
  buyerAgeYears : Nat := 18

def isViolation (c : Case) : Bool :=
  c.isSale && c.isClass3EBike && decide (c.buyerAgeYears < 16)

def maxFineCents (c : Case) : Nat :=
  if isViolation c then 25000 else 0

-- sale to a 15-year-old: under 16
#guard isViolation {isSale := true, isClass3EBike := true, buyerAgeYears := 15} == true

-- sale to a 16-year-old: 16 is not under 16
#guard isViolation {isSale := true, isClass3EBike := true, buyerAgeYears := 16} == false
```

Each `#guard` is a worked example. If a rule gives a different answer, the build fails.

## Progress

**The first five rule files are here. The other finished ones are being rechecked and will follow.**

3,005 of 162,801 sections tried so far (1.8%). 2,647 passed every check.

| Code | Sections | Passed | With doubts | Not a rule | Gave up | Not started |
|---|--:|--:|--:|--:|--:|--:|
| Civil Code | 4,139 | 582 | 8 | 59 | 6 | 3,484 |
| Vehicle Code | 3,840 | 539 | 10 | 37 | 11 | 3,243 |
| Labor Code | 2,642 | 458 | 9 | 69 | 10 | 2,096 |
| Code of Civil Procedure | 3,431 | 451 | 4 | 45 | 8 | 2,923 |
| Business and Professions Code | 10,526 | 280 | 3 | 47 | 2 | 10,194 |
| Commercial Code | 672 | 304 | 3 | 17 | 8 | 340 |
| Penal Code | 5,769 | 33 | 1 |  | 1 | 5,734 |
| **All** | **162,801** | **2,647** | **38** | **274** | **46** | **159,796** |

The other 23 codes haven't been started. They are counted in the last row.

- **Passed:** the rule agrees with its known answers, and a final check that hadn't seen the earlier work found nothing wrong that held up.
- **With doubts:** there is a rule, but a check was still not satisfied. The file says why.
- **Not a rule:** there is nothing to work out, for example a title or a definition.
- **Gave up:** the rule and its known answers still disagreed after several tries. No rule is published. Help is welcome.

[`sections.csv`](sections.csv) lists every section tried, its status, and the reason when there is no rule.

## What's in a file

1. The official text, the act it comes from, and the date that wording took effect. `P01`, `P02`… number its
   paragraphs, so each part of the rule can point to the words it comes from.
2. Doubts, choices made where the text is open, and points a checker marked as unclear. Not every file has these.
3. The facts the rule asks for, then the rule.
4. Known answers: 41,279 across all the finished rules. They were worked out from the law and the list of facts, mostly before anyone
   compared them with the rule. A few were added by later checks.

## What these rules don't do yet

- **Each section is read on its own.** If another section changes the result, the rule doesn't know unless it asks for that as a fact.
- **Court decisions aren't included**, so words like "reasonable" are facts you have to supply.
- **The wording is the one in force on December 13, 2026.** Laws change, and many change every January 1.

## Run the checks

Install [Lean](https://lean-lang.org/install/), then:

```sh
lake build
```

To check one section: `lake build CaliforniaLaw.VEH.S21212_5`

## Found a mistake?

Open an issue with the section number, a situation, the answer the rule gives, and the words in the law that say otherwise.

## Related work

- [lean-us-law](https://github.com/lexifina/lean-us-law): the text, structure and cross-references of US federal and state law, including California
- [texas-law-lean](https://github.com/neopunisher/texas-law-lean): Texas law as runnable rules, tested against court cases
- [lean-us-ca-tax](https://github.com/Trinkle23897/lean-us-ca-tax): federal and California income tax
- [Lean Law Map](https://lszoszk.github.io/lean-law-map/): projects like this one around the world

## License

MIT for the rules and examples. The statutes are public law, taken from the California Legislature's
[official files](https://downloads.leginfo.legislature.ca.gov/).
