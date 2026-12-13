/-!
# Code of Civil Procedure § 481.090

Status: **passed**

## The law

Stats. 1999, Ch. 991, Sec. 12.3 (SB 45, 1999-00 session). In force from 2001-07-01.

**P01** “Document of title” means “document” as defined in paragraph (30) of subdivision (a) of Section 9102 of the Commercial Code.

**P02** A document of title is negotiable if it is negotiable within the meaning of Section 7104 of the Commercial Code.
-/

/-!
## Choices made where the text is open

- A writing that is negotiable under Commercial Code 7104 but is not a "document" under 9102(a)(30) is treated as not a negotiable document of title. Confirm that both conditions are required.
-/

namespace CaliforniaLaw.CCP.S481_090

/-- A writing asked about as a document of title (P01-P02). -/
structure Case where
  /-- It is a "document" as defined in Commercial Code 9102(a)(30); decided by that section (P01). -/
  isDocumentUnderCommCode9102 : Bool := false
  /-- It is negotiable within the meaning of Commercial Code 7104; decided by that section (P02). -/
  isNegotiableUnderCommCode7104 : Bool := false
  deriving DecidableEq, Repr

/-- Whether the writing is a document of title under this section (P01). Does NOT cover negotiability. -/
/-
"'Document of title' means 'document' as defined in paragraph (30) of subdivision (a) of
Section 9102 of the Commercial Code."
-/
def isDocumentOfTitle (c : Case) : Bool :=
  c.isDocumentUnderCommCode9102

/-- Whether the writing is a negotiable document of title (P01-P02). -/
/-
"A document of title is negotiable if it is negotiable within the meaning of Section 7104 of
the Commercial Code."
Reading: it must be a document of title and be negotiable under Section 7104.
-/
def isNegotiableDocumentOfTitle (c : Case) : Bool :=
  isDocumentOfTitle c && c.isNegotiableUnderCommCode7104

#guard isDocumentOfTitle ({} : Case) == false
#guard isDocumentOfTitle ({ isDocumentUnderCommCode9102 := true } : Case) == true
#guard isDocumentOfTitle ({ isNegotiableUnderCommCode7104 := true } : Case) == false
#guard isNegotiableDocumentOfTitle ({} : Case) == false
#guard isNegotiableDocumentOfTitle ({ isDocumentUnderCommCode9102 := true } : Case) == false
#guard isNegotiableDocumentOfTitle ({ isNegotiableUnderCommCode7104 := true } : Case) == false
#guard isNegotiableDocumentOfTitle ({ isDocumentUnderCommCode9102 := true, isNegotiableUnderCommCode7104 := true } : Case) == true
#guard isNegotiableDocumentOfTitle ({ isDocumentUnderCommCode9102 := false, isNegotiableUnderCommCode7104 := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- document, not negotiable: is document of title (P01): means document under 9102
#guard (isDocumentOfTitle {isDocumentUnderCommCode9102 := true} == true)

-- not document (P01): not a 9102 document
#guard (isDocumentOfTitle {isDocumentUnderCommCode9102 := false} == false)

-- not document but negotiable flag (P01): negotiability does not make it a document
#guard (isDocumentOfTitle {isDocumentUnderCommCode9102 := false, isNegotiableUnderCommCode7104 := true} == false)

-- document and negotiable: is document of title (P01): 9102 document
#guard (isDocumentOfTitle {isDocumentUnderCommCode9102 := true, isNegotiableUnderCommCode7104 := true} == true)

-- defaults not document (P01): not a 9102 document
#guard (isDocumentOfTitle {} == false)

-- explicit document, explicit non-negotiable (P01): negotiability irrelevant to P01
#guard (isDocumentOfTitle {isDocumentUnderCommCode9102 := true, isNegotiableUnderCommCode7104 := false} == true)

-- negotiable document of title (P01 P02): document and negotiable under 7104
#guard (isNegotiableDocumentOfTitle {isDocumentUnderCommCode9102 := true, isNegotiableUnderCommCode7104 := true} == true)

-- document not negotiable (P02): not negotiable under 7104
#guard (isNegotiableDocumentOfTitle {isDocumentUnderCommCode9102 := true, isNegotiableUnderCommCode7104 := false} == false)

-- document only (default negotiable false) (P02): not negotiable
#guard (isNegotiableDocumentOfTitle {isDocumentUnderCommCode9102 := true} == false)

-- negotiable but not document (P01 P02): not a document of title
#guard (isNegotiableDocumentOfTitle {isDocumentUnderCommCode9102 := false, isNegotiableUnderCommCode7104 := true} == false)

-- negotiable only (default document false) (P01 P02): not a document of title
#guard (isNegotiableDocumentOfTitle {isNegotiableUnderCommCode7104 := true} == false)

-- neither (P01 P02): neither
#guard (isNegotiableDocumentOfTitle {} == false)

end CaliforniaLaw.CCP.S481_090
