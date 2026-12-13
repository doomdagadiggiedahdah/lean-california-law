/-!
# Business and Professions Code § 17528.5

Status: **passed**

## The law

Stats. 2003, Ch. 277, Sec. 3 (AB 277, 2003-04 session). In force from 2004-01-01.

**P01** In addition to any other remedies available under law, a court may order the transfer of a domain name as part of the relief awarded for a violation of this article.
-/

/-!
## Points a checker marked as unclear or missing

- requiring concernsDomainName is an added condition, but transfer of a domain name is meaningless without one; fair.
-/

namespace CaliforniaLaw.BPC.S17528_5

/-- Facts about a proceeding under this article (Business and Professions Code 17528.5). -/
structure Case where
  /-- (P01) A violation of this article has been established. -/
  violationOfArticle : Bool := false
  /-- (P01) The relief concerns a domain name. -/
  concernsDomainName : Bool := false
  deriving DecidableEq, Repr

/-- Whether the court may order transfer of the domain name as part of the relief. Does NOT say whether the court will; it is discretionary and in addition to other remedies. -/
/- "In addition to any other remedies available under law, a court may order the transfer of a domain name
   as part of the relief awarded for a violation of this article." -/
def courtMayOrderTransfer (c : Case) : Bool :=
  c.violationOfArticle && c.concernsDomainName

#guard courtMayOrderTransfer { violationOfArticle := true, concernsDomainName := true } == true
#guard courtMayOrderTransfer { violationOfArticle := true } == false
#guard courtMayOrderTransfer { concernsDomainName := true } == false
#guard courtMayOrderTransfer {} == false
#guard courtMayOrderTransfer { violationOfArticle := false, concernsDomainName := true } == false
#guard courtMayOrderTransfer { violationOfArticle := true, concernsDomainName := false } == false
#guard (courtMayOrderTransfer { violationOfArticle := true, concernsDomainName := true } && !courtMayOrderTransfer {}) == true
#guard courtMayOrderTransfer { concernsDomainName := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violation and domain name (P01): court may order transfer for violation
#guard (courtMayOrderTransfer {violationOfArticle := true, concernsDomainName := true} == true)

-- no violation (P01): relief only for violation of article
#guard (courtMayOrderTransfer {violationOfArticle := false, concernsDomainName := true} == false)

-- violation, no domain name (P01): transfer is of a domain name
#guard (courtMayOrderTransfer {violationOfArticle := true, concernsDomainName := false} == false)

-- neither (P01): no violation
#guard (courtMayOrderTransfer {violationOfArticle := false, concernsDomainName := false} == false)

-- defaults (P01): no violation established
#guard (courtMayOrderTransfer {} == false)

-- only violation given (P01): domain name defaults to false
#guard (courtMayOrderTransfer {violationOfArticle := true} == false)

-- only domain given (P01): violation defaults to false
#guard (courtMayOrderTransfer {concernsDomainName := true} == false)

-- fields reversed order (P01): both conditions met
#guard (courtMayOrderTransfer {concernsDomainName := true, violationOfArticle := true} == true)

-- decide form true (P01): both conditions met
#guard (decide (courtMayOrderTransfer {violationOfArticle := true, concernsDomainName := true} = true))

-- decide form false (P01): no violation
#guard (decide (courtMayOrderTransfer {violationOfArticle := false, concernsDomainName := true} = false))

-- negated no domain (P01): nothing to transfer
#guard (!(courtMayOrderTransfer {violationOfArticle := true, concernsDomainName := false}))

-- result equals violation when domain (P01): violation decides the result
#guard (courtMayOrderTransfer {violationOfArticle := true, concernsDomainName := true} != courtMayOrderTransfer {violationOfArticle := false, concernsDomainName := true})

end CaliforniaLaw.BPC.S17528_5
