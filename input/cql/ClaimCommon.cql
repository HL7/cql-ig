/*
@description: Status, use, and type functions for the FHIR Claim and ExplanationOfBenefit resources, and status
functions for the Coverage resource.

@comment: The area libraries define status functions for clinical resources (such as ObservationCommon,
for Observation, and ConditionCommon, for Condition and AllergyIntolerance), but nothing equivalent for
the financial resources. Logic that reaches into claim information therefore repeats inline tests such
as `C.status = 'active' and C.use = 'claim'`, which is both verbose and easy to get wrong.

This library supplies those functions, following the item-level and list-level conventions of this implementation guide (see
https://hl7.org/fhir/uv/cql/conventions.html#item-level-and-list-level-functions): an `is` prefixed
predicate that operates on a single resource and, for the commonly filtered values, an unprefixed function
of the same meaning that filters a list. It also supplies predicates for the diagnosis and procedure types of a claim.

Element-level access to claim items, diagnoses, and procedures is in the ClaimElements library. This
library is concerned with selecting which Claim, ExplanationOfBenefit, and Coverage resources should be
considered in the first place, and with the diagnosis and procedure type predicates.

The functions in this library are universal realm. Realm-specific aspects of claims, such as the
institutional claim subtypes used to distinguish inpatient from outpatient institutional claims, the
supporting information categories used for discharge status and point of origin, and the code systems
used for present-on-admission indicators, are defined by realm-specific implementation guides.

An aggregate helper for the recurring combination - an active claim, with a use of claim, of an
institutional or professional type - is deliberately not defined here, for the same reason as in
MedicationCommon: naming it requires agreement on what it means. Callers compose the predicates, as in
`C.isActive() and C.isClaim() and (C.isInstitutional() or C.isProfessional())`.

This library was promoted from the ClaimCommon library in the CMS FHIR Quality Measure Development
implementation guide (see https://jira.hl7.org/browse/FHIR-58911).
*/
library ClaimCommon version '3.0.0'

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2'

// Note that Claim and ExplanationOfBenefit do not share a status code system, though the codes in
// each are the same. Coverage uses the same status code system as Claim. The use and type code systems are shared, but do not share a base: use is
// defined in the FHIR code system space, type in the terminology space.
codesystem "ClaimStatusCodes": 'http://hl7.org/fhir/fm-status'
codesystem "ExplanationOfBenefitStatusCodes": 'http://hl7.org/fhir/explanationofbenefit-status'
codesystem "ClaimUseCodes": 'http://hl7.org/fhir/claim-use'
codesystem "ClaimTypeCodes": 'http://terminology.hl7.org/CodeSystem/claim-type'
codesystem "DiagnosisTypeCodes": 'http://terminology.hl7.org/CodeSystem/ex-diagnosistype'
codesystem "ProcedureTypeCodes": 'http://terminology.hl7.org/CodeSystem/ex-procedure-type'

// Claim status codes
code "claim-active": 'active' from "ClaimStatusCodes" display 'Active'
code "claim-cancelled": 'cancelled' from "ClaimStatusCodes" display 'Cancelled'
code "claim-draft": 'draft' from "ClaimStatusCodes" display 'Draft'
code "claim-entered-in-error": 'entered-in-error' from "ClaimStatusCodes" display 'Entered in Error'

// Coverage status codes
code "coverage-active": 'active' from "ClaimStatusCodes" display 'Active'
code "coverage-cancelled": 'cancelled' from "ClaimStatusCodes" display 'Cancelled'
code "coverage-draft": 'draft' from "ClaimStatusCodes" display 'Draft'
code "coverage-entered-in-error": 'entered-in-error' from "ClaimStatusCodes" display 'Entered in Error'

// ExplanationOfBenefit status codes
code "explanationofbenefit-active": 'active' from "ExplanationOfBenefitStatusCodes" display 'Active'
code "explanationofbenefit-cancelled": 'cancelled' from "ExplanationOfBenefitStatusCodes" display 'Cancelled'
code "explanationofbenefit-draft": 'draft' from "ExplanationOfBenefitStatusCodes" display 'Draft'
code "explanationofbenefit-entered-in-error": 'entered-in-error' from "ExplanationOfBenefitStatusCodes" display 'Entered In Error'

// Use codes, shared by Claim and ExplanationOfBenefit
code "use-claim": 'claim' from "ClaimUseCodes" display 'Claim'
code "use-preauthorization": 'preauthorization' from "ClaimUseCodes" display 'Preauthorization'
code "use-predetermination": 'predetermination' from "ClaimUseCodes" display 'Predetermination'

// Type codes, shared by Claim and ExplanationOfBenefit
code "type-institutional": 'institutional' from "ClaimTypeCodes" display 'Institutional'
code "type-oral": 'oral' from "ClaimTypeCodes" display 'Oral'
code "type-pharmacy": 'pharmacy' from "ClaimTypeCodes" display 'Pharmacy'
code "type-professional": 'professional' from "ClaimTypeCodes" display 'Professional'
code "type-vision": 'vision' from "ClaimTypeCodes" display 'Vision'

// Diagnosis type codes
code "diagnosistype-principal": 'principal' from "DiagnosisTypeCodes" display 'Principal Diagnosis'
code "diagnosistype-admitting": 'admitting' from "DiagnosisTypeCodes" display 'Admitting Diagnosis'
code "diagnosistype-discharge": 'discharge' from "DiagnosisTypeCodes" display 'Discharge Diagnosis'

// Procedure type codes. Note that there is no principal procedure code; the code identifying the
// procedure chiefly responsible for the encounter is primary.
code "proceduretype-primary": 'primary' from "ProcedureTypeCodes" display 'Primary procedure'
code "proceduretype-secondary": 'secondary' from "ProcedureTypeCodes" display 'Secondary procedure'

context Patient

/*
 * Claim status
 */

/*
@description: Returns true if the given claim has a status of active
*/
define fluent function isActive(claim FHIR.Claim):
  claim.status ~ "claim-active".code

/*
@description: Returns the claims in the given list that have a status of active
*/
define fluent function active(claims List<FHIR.Claim>):
  claims claim
    where claim.isActive()

/*
@description: Returns true if the given claim has a status of cancelled
*/
define fluent function isCancelled(claim FHIR.Claim):
  claim.status ~ "claim-cancelled".code

/*
@description: Returns true if the given claim has a status of draft
@comment: A draft claim has not been submitted and should generally not be considered by logic that
uses claim information.
*/
define fluent function isDraft(claim FHIR.Claim):
  claim.status ~ "claim-draft".code

/*
@description: Returns true if the given claim has a status of entered-in-error
@comment: A claim with this status is an erroneous record and should be excluded from consideration.
*/
define fluent function isEnteredInError(claim FHIR.Claim):
  claim.status ~ "claim-entered-in-error".code

/*
 * Claim use
 */

/*
@description: Returns true if the given claim has a use of claim, i.e. it is a request for adjudication
rather than a preauthorization or predetermination
*/
define fluent function isClaim(claim FHIR.Claim):
  claim.use ~ "use-claim".code

/*
@description: Returns the claims in the given list that have a use of claim
*/
define fluent function claims(claimList List<FHIR.Claim>):
  claimList claim
    where claim.isClaim()

/*
@description: Returns true if the given claim has a use of preauthorization
*/
define fluent function isPreauthorization(claim FHIR.Claim):
  claim.use ~ "use-preauthorization".code

/*
@description: Returns true if the given claim has a use of predetermination
*/
define fluent function isPredetermination(claim FHIR.Claim):
  claim.use ~ "use-predetermination".code

/*
 * Claim type
 */

/*
@description: Returns true if the given claim has a type of institutional
@comment: Institutional claims are submitted by hospitals and other facilities, for both inpatient and
outpatient services. Distinguishing inpatient from outpatient institutional claims uses subType, with
codes defined by realm-specific implementation guides.
*/
define fluent function isInstitutional(claim FHIR.Claim):
  claim.type ~ "type-institutional"

/*
@description: Returns the claims in the given list that have a type of institutional
*/
define fluent function institutional(claims List<FHIR.Claim>):
  claims claim
    where claim.isInstitutional()

/*
@description: Returns true if the given claim has a type of professional
@comment: Professional claims are submitted by physicians and other practitioners for their services.
*/
define fluent function isProfessional(claim FHIR.Claim):
  claim.type ~ "type-professional"

/*
@description: Returns the claims in the given list that have a type of professional
*/
define fluent function professional(claims List<FHIR.Claim>):
  claims claim
    where claim.isProfessional()

/*
@description: Returns true if the given claim has a type of pharmacy
*/
define fluent function isPharmacy(claim FHIR.Claim):
  claim.type ~ "type-pharmacy"

/*
@description: Returns true if the given claim has a type of oral
*/
define fluent function isOral(claim FHIR.Claim):
  claim.type ~ "type-oral"

/*
@description: Returns true if the given claim has a type of vision
*/
define fluent function isVision(claim FHIR.Claim):
  claim.type ~ "type-vision"

/*
 * ExplanationOfBenefit status
 */

/*
@description: Returns true if the given explanation of benefit has a status of active
*/
define fluent function isActive(explanationOfBenefit FHIR.ExplanationOfBenefit):
  explanationOfBenefit.status ~ "explanationofbenefit-active".code

/*
@description: Returns the explanations of benefit in the given list that have a status of active
*/
define fluent function active(explanationsOfBenefit List<FHIR.ExplanationOfBenefit>):
  explanationsOfBenefit explanationOfBenefit
    where explanationOfBenefit.isActive()

/*
@description: Returns true if the given explanation of benefit has a status of cancelled
*/
define fluent function isCancelled(explanationOfBenefit FHIR.ExplanationOfBenefit):
  explanationOfBenefit.status ~ "explanationofbenefit-cancelled".code

/*
@description: Returns true if the given explanation of benefit has a status of draft
*/
define fluent function isDraft(explanationOfBenefit FHIR.ExplanationOfBenefit):
  explanationOfBenefit.status ~ "explanationofbenefit-draft".code

/*
@description: Returns true if the given explanation of benefit has a status of entered-in-error
*/
define fluent function isEnteredInError(explanationOfBenefit FHIR.ExplanationOfBenefit):
  explanationOfBenefit.status ~ "explanationofbenefit-entered-in-error".code

/*
 * ExplanationOfBenefit use
 */

/*
@description: Returns true if the given explanation of benefit has a use of claim
*/
define fluent function isClaim(explanationOfBenefit FHIR.ExplanationOfBenefit):
  explanationOfBenefit.use ~ "use-claim".code

/*
@description: Returns the explanations of benefit in the given list that have a use of claim
*/
define fluent function claims(explanationOfBenefitList List<FHIR.ExplanationOfBenefit>):
  explanationOfBenefitList explanationOfBenefit
    where explanationOfBenefit.isClaim()

/*
@description: Returns true if the given explanation of benefit has a use of preauthorization
*/
define fluent function isPreauthorization(explanationOfBenefit FHIR.ExplanationOfBenefit):
  explanationOfBenefit.use ~ "use-preauthorization".code

/*
@description: Returns true if the given explanation of benefit has a use of predetermination
*/
define fluent function isPredetermination(explanationOfBenefit FHIR.ExplanationOfBenefit):
  explanationOfBenefit.use ~ "use-predetermination".code

/*
 * ExplanationOfBenefit type
 */

/*
@description: Returns true if the given explanation of benefit has a type of institutional
*/
define fluent function isInstitutional(explanationOfBenefit FHIR.ExplanationOfBenefit):
  explanationOfBenefit.type ~ "type-institutional"

/*
@description: Returns the explanations of benefit in the given list that have a type of institutional
*/
define fluent function institutional(explanationsOfBenefit List<FHIR.ExplanationOfBenefit>):
  explanationsOfBenefit explanationOfBenefit
    where explanationOfBenefit.isInstitutional()

/*
@description: Returns true if the given explanation of benefit has a type of professional
*/
define fluent function isProfessional(explanationOfBenefit FHIR.ExplanationOfBenefit):
  explanationOfBenefit.type ~ "type-professional"

/*
@description: Returns the explanations of benefit in the given list that have a type of professional
*/
define fluent function professional(explanationsOfBenefit List<FHIR.ExplanationOfBenefit>):
  explanationsOfBenefit explanationOfBenefit
    where explanationOfBenefit.isProfessional()

/*
@description: Returns true if the given explanation of benefit has a type of pharmacy
*/
define fluent function isPharmacy(explanationOfBenefit FHIR.ExplanationOfBenefit):
  explanationOfBenefit.type ~ "type-pharmacy"

/*
@description: Returns true if the given explanation of benefit has a type of oral
*/
define fluent function isOral(explanationOfBenefit FHIR.ExplanationOfBenefit):
  explanationOfBenefit.type ~ "type-oral"

/*
@description: Returns true if the given explanation of benefit has a type of vision
*/
define fluent function isVision(explanationOfBenefit FHIR.ExplanationOfBenefit):
  explanationOfBenefit.type ~ "type-vision"

/*
 * Claim diagnosis and procedure type
 */

/*
@description: Returns true if the given claim diagnosis type identifies a principal diagnosis
@comment: Claim.diagnosis.type is a list, so this tests for the presence of the principal diagnosis
code rather than comparing the element directly.
*/
define fluent function isPrincipalDiagnosis(diagnosisType List<FHIR.CodeableConcept>):
  exists (diagnosisType T where T ~ "diagnosistype-principal")

/*
@description: Returns true if the given claim diagnosis type identifies an admitting diagnosis
*/
define fluent function isAdmittingDiagnosis(diagnosisType List<FHIR.CodeableConcept>):
  exists (diagnosisType T where T ~ "diagnosistype-admitting")

/*
@description: Returns true if the given claim diagnosis type identifies a discharge diagnosis
*/
define fluent function isDischargeDiagnosis(diagnosisType List<FHIR.CodeableConcept>):
  exists (diagnosisType T where T ~ "diagnosistype-discharge")

/*
@description: Returns true if the given claim procedure type identifies a primary procedure
@comment: Claim.procedure.type is a list, so this tests for the presence of the primary procedure
code rather than comparing the element directly.
*/
define fluent function isPrimaryProcedure(procedureType List<FHIR.CodeableConcept>):
  exists (procedureType T where T ~ "proceduretype-primary")

/*
@description: Returns true if the given claim procedure type identifies a secondary procedure
*/
define fluent function isSecondaryProcedure(procedureType List<FHIR.CodeableConcept>):
  exists (procedureType T where T ~ "proceduretype-secondary")

/*
 * Coverage status
 */

/*
@description: Returns true if the given coverage has a status of active
@comment: The status of a coverage indicates whether the coverage record is in force, not whether the
coverage applied on a particular date, which is determined by its `period` element (see
https://hl7.org/fhir/uv/cql/patterns-claims.html#coverage).
*/
define fluent function isActive(coverage FHIR.Coverage):
  coverage.status ~ "coverage-active".code

/*
@description: Returns the coverages in the given list that have a status of active
*/
define fluent function active(coverages List<FHIR.Coverage>):
  coverages coverage
    where coverage.isActive()

/*
@description: Returns true if the given coverage has a status of cancelled
*/
define fluent function isCancelled(coverage FHIR.Coverage):
  coverage.status ~ "coverage-cancelled".code

/*
@description: Returns true if the given coverage has a status of draft
*/
define fluent function isDraft(coverage FHIR.Coverage):
  coverage.status ~ "coverage-draft".code

/*
@description: Returns true if the given coverage has a status of entered-in-error
@comment: A coverage with this status is an erroneous record and should be excluded from consideration.
*/
define fluent function isEnteredInError(coverage FHIR.Coverage):
  coverage.status ~ "coverage-entered-in-error".code
