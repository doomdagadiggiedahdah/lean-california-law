/-!
# Civil Code § 1785.6

Status: **passed**

## The law

Stats. 1993, Ch. 285, Sec. 2 (AB 1340, 1993-94 session). In force from 1993-08-02.

**P01** The notices and disclosures to consumers provided for in this title shall be required to be made only to those consumers who have a mailing address in California.
-/

/-!
## Choices made where the text is open

- The section limits notices "provided for in this title". For a notice outside this title, this section does not require it, so noticeRequired returns false. Please confirm that reading.
- Having a California mailing address is only a necessary condition ("only to those"). Whether a notice is actually due to such a consumer depends on the other sections of the title.
- A notice not provided for in this title, to a consumer with a California mailing address: the section says nothing about whether it is required.
-/

namespace CaliforniaLaw.CIV.S1785_6

/-- Facts about a consumer notice, under CIV 1785.6. -/
structure Case where
  /-- The notice or disclosure is one provided for in this title (the consumer credit reporting title) (P01). -/
  noticeIsUnderThisTitle : Bool := true
  /-- The consumer has a mailing address in California (P01). -/
  hasCaliforniaMailingAddress : Bool := false
  deriving DecidableEq, Repr

/-- True if the notice or disclosure must be made to this consumer: required only for consumers with a California mailing address (P01). Does NOT cover whether the notice is required for other reasons. -/
-- "The notices and disclosures to consumers provided for in this title shall be required to
-- be made only to those consumers who have a mailing address in California."
-- Reading: a notice outside this title is not required by this section (false).
def noticeRequired (c : Case) : Bool :=
  c.noticeIsUnderThisTitle && c.hasCaliforniaMailingAddress

#guard noticeRequired { hasCaliforniaMailingAddress := true } == true
#guard noticeRequired { hasCaliforniaMailingAddress := false } == false
#guard noticeRequired {} == false
#guard noticeRequired { noticeIsUnderThisTitle := false, hasCaliforniaMailingAddress := true } == false
#guard noticeRequired { noticeIsUnderThisTitle := false, hasCaliforniaMailingAddress := false } == false
#guard noticeRequired { noticeIsUnderThisTitle := true, hasCaliforniaMailingAddress := true } == true
#guard noticeRequired { noticeIsUnderThisTitle := true, hasCaliforniaMailingAddress := false } == false
#guard noticeRequired { noticeIsUnderThisTitle := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- title notice, California address (P01): consumer has a California mailing address
#guard (noticeRequired {noticeIsUnderThisTitle := true, hasCaliforniaMailingAddress := true} == true)

-- title notice, no California address (P01): required only for California mailing addresses
#guard (noticeRequired {noticeIsUnderThisTitle := true, hasCaliforniaMailingAddress := false} == false)

-- default case (P01): default has no California address
#guard (noticeRequired {} == false)

-- only CA address set (P01): title notice by default, CA address
#guard (noticeRequired {hasCaliforniaMailingAddress := true} == true)

-- not title notice, no California address (P01): required only to consumers with a California mailing address
#guard (noticeRequired {noticeIsUnderThisTitle := false, hasCaliforniaMailingAddress := false} == false)

-- negated form, no CA address (P01): not required without California address
#guard ((!noticeRequired {noticeIsUnderThisTitle := true, hasCaliforniaMailingAddress := false}) == true)

-- decide form, CA address (P01): California mailing address
#guard (decide (noticeRequired {noticeIsUnderThisTitle := true, hasCaliforniaMailingAddress := true} = true))

-- address makes the difference (P01): the address is the deciding fact
#guard (noticeRequired {hasCaliforniaMailingAddress := true} != noticeRequired {hasCaliforniaMailingAddress := false})

-- CA yes, other no (P01): only CA addresses
#guard (noticeRequired {hasCaliforniaMailingAddress := true} && !noticeRequired {hasCaliforniaMailingAddress := false})

-- decide form, no CA address (P01): no California address
#guard (decide (noticeRequired {noticeIsUnderThisTitle := true, hasCaliforniaMailingAddress := false} = false))

-- non-title and title without CA both false (P01): no California address in either
#guard ((noticeRequired {noticeIsUnderThisTitle := false} || noticeRequired {noticeIsUnderThisTitle := true}) == false)

-- title with CA versus non-title without CA (P01): only California addresses
#guard (noticeRequired {noticeIsUnderThisTitle := true, hasCaliforniaMailingAddress := true} && !noticeRequired {noticeIsUnderThisTitle := false, hasCaliforniaMailingAddress := false})

end CaliforniaLaw.CIV.S1785_6
