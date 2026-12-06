/*
@description: Tests for the ClaimCommon library
@comment: Each test expression is named `Test...` and evaluates to `true` when the test passes.

The test data is in `input/tests/library/ClaimCommonTests/<patient id>/`, one folder per patient,
and each patient id is the label of the test case it represents (e.g. `01-Claim-Status`). See the
README there for what each case contains. Every expression is evaluated once per case, so case tests
list the expected result for each case they cover, and are `true` for any other case. So every test
must be `true` on every case: `false` or `null` is a failure.

The tests find resources, and compare the results of the list functions, by resource id.

The status and use functions compare only the code value of the element. The type and diagnosis and
procedure type functions compare codings, so the case data codes them independently of the ClaimCommon
code declarations, which are tested separately against independently declared codes.
*/
library ClaimCommonTests

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2'
include ClaimCommon version '3.0.0'

codesystem "ClaimStatus": 'http://hl7.org/fhir/fm-status'
codesystem "ExplanationOfBenefitStatus": 'http://hl7.org/fhir/explanationofbenefit-status'
codesystem "ClaimUse": 'http://hl7.org/fhir/claim-use'
codesystem "ClaimType": 'http://terminology.hl7.org/CodeSystem/claim-type'
codesystem "DiagnosisType": 'http://terminology.hl7.org/CodeSystem/ex-diagnosistype'
codesystem "ProcedureType": 'http://terminology.hl7.org/CodeSystem/ex-procedure-type'

context Patient

/*
 * Helpers
 */

// The case is the test case label, which is the patient id (and the name of the test case folder)
define "Case": Patient.id.value

define function ClaimId(claim FHIR.Claim):
  claim.id.value

define function ExplanationOfBenefitId(explanationOfBenefit FHIR.ExplanationOfBenefit):
  explanationOfBenefit.id.value

define function ClaimIds(claims List<FHIR.Claim>):
  claims C
    return all ClaimId(C)

define function ExplanationOfBenefitIds(explanationsOfBenefit List<FHIR.ExplanationOfBenefit>):
  explanationsOfBenefit E
    return all ExplanationOfBenefitId(E)

// True if the ids are exactly the expected ids, in any order
define function SameIds(ids List<String>, expected List<String>):
  Count(ids) = Count(expected)
    and ids includes expected

define "Claims": [Claim]
define "ExplanationsOfBenefit": [ExplanationOfBenefit]
define "Coverages": [Coverage]

define function CoverageIds(coverages List<FHIR.Coverage>):
  coverages C
    return all C.id.value

define function GetCoverage(id String):
  singleton from ("Coverages" C where C.id.value = id)

// The retrieved resource with the given id. An id that isn't in the case gives null, so an assertion
// on it is null and fails.
define function GetClaim(id String):
  singleton from ("Claims" C where ClaimId(C) = id)

define function GetExplanationOfBenefit(id String):
  singleton from ("ExplanationsOfBenefit" E where ExplanationOfBenefitId(E) = id)

// The diagnoses and procedures of the 07 case claim, and the type of the one with the given sequence
define "Case 07 Diagnoses": GetClaim('cl-07').diagnosis

define "Case 07 Procedures": GetClaim('cl-07').procedure

define function DiagnosisTypeOf(sequence Integer):
  (singleton from ("Case 07 Diagnoses" D where D.sequence = sequence)).type

define function ProcedureTypeOf(sequence Integer):
  (singleton from ("Case 07 Procedures" P where P.sequence = sequence)).type

/*
 * Code declarations
 */

define TestClaimStatusDeclarations:
  ClaimCommon."claim-active" ~ Code 'active' from "ClaimStatus"
    and ClaimCommon."claim-cancelled" ~ Code 'cancelled' from "ClaimStatus"
    and ClaimCommon."claim-draft" ~ Code 'draft' from "ClaimStatus"
    and ClaimCommon."claim-entered-in-error" ~ Code 'entered-in-error' from "ClaimStatus"

define TestExplanationOfBenefitStatusDeclarations:
  ClaimCommon."explanationofbenefit-active" ~ Code 'active' from "ExplanationOfBenefitStatus"
    and ClaimCommon."explanationofbenefit-cancelled" ~ Code 'cancelled' from "ExplanationOfBenefitStatus"
    and ClaimCommon."explanationofbenefit-draft" ~ Code 'draft' from "ExplanationOfBenefitStatus"
    and ClaimCommon."explanationofbenefit-entered-in-error" ~ Code 'entered-in-error' from "ExplanationOfBenefitStatus"

define TestUseDeclarations:
  ClaimCommon."use-claim" ~ Code 'claim' from "ClaimUse"
    and ClaimCommon."use-preauthorization" ~ Code 'preauthorization' from "ClaimUse"
    and ClaimCommon."use-predetermination" ~ Code 'predetermination' from "ClaimUse"

define TestTypeDeclarations:
  ClaimCommon."type-institutional" ~ Code 'institutional' from "ClaimType"
    and ClaimCommon."type-oral" ~ Code 'oral' from "ClaimType"
    and ClaimCommon."type-pharmacy" ~ Code 'pharmacy' from "ClaimType"
    and ClaimCommon."type-professional" ~ Code 'professional' from "ClaimType"
    and ClaimCommon."type-vision" ~ Code 'vision' from "ClaimType"

define TestDiagnosisTypeDeclarations:
  ClaimCommon."diagnosistype-principal" ~ Code 'principal' from "DiagnosisType"
    and ClaimCommon."diagnosistype-admitting" ~ Code 'admitting' from "DiagnosisType"
    and ClaimCommon."diagnosistype-discharge" ~ Code 'discharge' from "DiagnosisType"

define TestProcedureTypeDeclarations:
  ClaimCommon."proceduretype-primary" ~ Code 'primary' from "ProcedureType"
    and ClaimCommon."proceduretype-secondary" ~ Code 'secondary' from "ProcedureType"

/*
 * Claim status
 */

define TestClaimIsActive:
  case "Case"
    when '01-Claim-Status' then
      GetClaim('cl-01-active').isActive()
        and not GetClaim('cl-01-cancelled').isActive()
        and not GetClaim('cl-01-draft').isActive()
        and not GetClaim('cl-01-entered-in-error').isActive()
    else true
  end

define TestClaimActive:
  case "Case"
    when '01-Claim-Status' then SameIds(ClaimIds("Claims".active()), { 'cl-01-active' })
    when '08-No-Claims' then not exists "Claims".active()
    else true
  end

define TestClaimIsCancelled:
  case "Case"
    when '01-Claim-Status' then
      GetClaim('cl-01-cancelled').isCancelled()
        and not GetClaim('cl-01-active').isCancelled()
    else true
  end

define TestClaimIsDraft:
  case "Case"
    when '01-Claim-Status' then
      GetClaim('cl-01-draft').isDraft()
        and not GetClaim('cl-01-active').isDraft()
    else true
  end

define TestClaimIsEnteredInError:
  case "Case"
    when '01-Claim-Status' then
      GetClaim('cl-01-entered-in-error').isEnteredInError()
        and not GetClaim('cl-01-active').isEnteredInError()
    else true
  end

/*
 * Claim use
 */

define TestClaimIsClaim:
  case "Case"
    when '02-Claim-Use' then
      GetClaim('cl-02-claim').isClaim()
        and not GetClaim('cl-02-preauthorization').isClaim()
        and not GetClaim('cl-02-predetermination').isClaim()
    else true
  end

define TestClaimClaims:
  case "Case"
    when '02-Claim-Use' then SameIds(ClaimIds("Claims".claims()), { 'cl-02-claim' })
    when '08-No-Claims' then not exists "Claims".claims()
    else true
  end

define TestClaimIsPreauthorization:
  case "Case"
    when '02-Claim-Use' then
      GetClaim('cl-02-preauthorization').isPreauthorization()
        and not GetClaim('cl-02-claim').isPreauthorization()
    else true
  end

define TestClaimIsPredetermination:
  case "Case"
    when '02-Claim-Use' then
      GetClaim('cl-02-predetermination').isPredetermination()
        and not GetClaim('cl-02-claim').isPredetermination()
    else true
  end

/*
 * Claim type
 */

define TestClaimIsInstitutional:
  case "Case"
    when '03-Claim-Type' then
      GetClaim('cl-03-institutional').isInstitutional()
        and not GetClaim('cl-03-professional').isInstitutional()
        and not GetClaim('cl-03-wrong-system').isInstitutional()
    else true
  end

define TestClaimInstitutional:
  case "Case"
    when '03-Claim-Type' then SameIds(ClaimIds("Claims".institutional()), { 'cl-03-institutional' })
    when '08-No-Claims' then not exists "Claims".institutional()
    else true
  end

define TestClaimIsProfessional:
  case "Case"
    when '03-Claim-Type' then
      GetClaim('cl-03-professional').isProfessional()
        and not GetClaim('cl-03-institutional').isProfessional()
    else true
  end

define TestClaimProfessional:
  case "Case"
    when '03-Claim-Type' then SameIds(ClaimIds("Claims".professional()), { 'cl-03-professional' })
    when '08-No-Claims' then not exists "Claims".professional()
    else true
  end

define TestClaimIsPharmacyOralVision:
  case "Case"
    when '03-Claim-Type' then
      GetClaim('cl-03-pharmacy').isPharmacy()
        and GetClaim('cl-03-oral').isOral()
        and GetClaim('cl-03-vision').isVision()
        and not GetClaim('cl-03-professional').isPharmacy()
        and not GetClaim('cl-03-professional').isOral()
        and not GetClaim('cl-03-professional').isVision()
    else true
  end

// The composition the library header recommends in place of an aggregate helper
define TestClaimInstitutionalOrProfessional:
  case "Case"
    when '03-Claim-Type' then
      SameIds(
        ClaimIds("Claims" C where C.isActive() and C.isClaim() and (C.isInstitutional() or C.isProfessional())),
        { 'cl-03-institutional', 'cl-03-professional' }
      )
    else true
  end

/*
 * ExplanationOfBenefit status
 */

define TestExplanationOfBenefitIsActive:
  case "Case"
    when '04-EOB-Status' then
      GetExplanationOfBenefit('eob-04-active').isActive()
        and not GetExplanationOfBenefit('eob-04-cancelled').isActive()
        and not GetExplanationOfBenefit('eob-04-draft').isActive()
        and not GetExplanationOfBenefit('eob-04-entered-in-error').isActive()
    else true
  end

define TestExplanationOfBenefitActive:
  case "Case"
    when '04-EOB-Status' then SameIds(ExplanationOfBenefitIds("ExplanationsOfBenefit".active()), { 'eob-04-active' })
    when '08-No-Claims' then not exists "ExplanationsOfBenefit".active()
    else true
  end

define TestExplanationOfBenefitOtherStatuses:
  case "Case"
    when '04-EOB-Status' then
      GetExplanationOfBenefit('eob-04-cancelled').isCancelled()
        and GetExplanationOfBenefit('eob-04-draft').isDraft()
        and GetExplanationOfBenefit('eob-04-entered-in-error').isEnteredInError()
        and not GetExplanationOfBenefit('eob-04-active').isCancelled()
        and not GetExplanationOfBenefit('eob-04-active').isDraft()
        and not GetExplanationOfBenefit('eob-04-active').isEnteredInError()
    else true
  end

/*
 * ExplanationOfBenefit use
 */

define TestExplanationOfBenefitUse:
  case "Case"
    when '05-EOB-Use' then
      GetExplanationOfBenefit('eob-05-claim').isClaim()
        and GetExplanationOfBenefit('eob-05-preauthorization').isPreauthorization()
        and GetExplanationOfBenefit('eob-05-predetermination').isPredetermination()
        and not GetExplanationOfBenefit('eob-05-preauthorization').isClaim()
        and not GetExplanationOfBenefit('eob-05-claim').isPreauthorization()
        and not GetExplanationOfBenefit('eob-05-claim').isPredetermination()
    else true
  end

define TestExplanationOfBenefitClaims:
  case "Case"
    when '05-EOB-Use' then SameIds(ExplanationOfBenefitIds("ExplanationsOfBenefit".claims()), { 'eob-05-claim' })
    when '08-No-Claims' then not exists "ExplanationsOfBenefit".claims()
    else true
  end

/*
 * ExplanationOfBenefit type
 */

define TestExplanationOfBenefitType:
  case "Case"
    when '06-EOB-Type' then
      GetExplanationOfBenefit('eob-06-institutional').isInstitutional()
        and GetExplanationOfBenefit('eob-06-professional').isProfessional()
        and GetExplanationOfBenefit('eob-06-pharmacy').isPharmacy()
        and GetExplanationOfBenefit('eob-06-oral').isOral()
        and GetExplanationOfBenefit('eob-06-vision').isVision()
        and not GetExplanationOfBenefit('eob-06-professional').isInstitutional()
        and not GetExplanationOfBenefit('eob-06-institutional').isProfessional()
    else true
  end

define TestExplanationOfBenefitInstitutionalProfessional:
  case "Case"
    when '06-EOB-Type' then
      SameIds(ExplanationOfBenefitIds("ExplanationsOfBenefit".institutional()), { 'eob-06-institutional' })
        and SameIds(ExplanationOfBenefitIds("ExplanationsOfBenefit".professional()), { 'eob-06-professional' })
    when '08-No-Claims' then
      not exists "ExplanationsOfBenefit".institutional()
        and not exists "ExplanationsOfBenefit".professional()
    else true
  end

/*
 * Diagnosis and procedure type
 */

define TestIsPrincipalDiagnosis:
  case "Case"
    when '07-Diagnosis-Procedure-Type' then
      DiagnosisTypeOf(1).isPrincipalDiagnosis()
        and DiagnosisTypeOf(4).isPrincipalDiagnosis()
        and not DiagnosisTypeOf(2).isPrincipalDiagnosis()
        and not DiagnosisTypeOf(5).isPrincipalDiagnosis()
    else true
  end

define TestIsAdmittingDiagnosis:
  case "Case"
    when '07-Diagnosis-Procedure-Type' then
      DiagnosisTypeOf(2).isAdmittingDiagnosis()
        and not DiagnosisTypeOf(1).isAdmittingDiagnosis()
        and not DiagnosisTypeOf(5).isAdmittingDiagnosis()
    else true
  end

define TestIsDischargeDiagnosis:
  case "Case"
    when '07-Diagnosis-Procedure-Type' then
      DiagnosisTypeOf(3).isDischargeDiagnosis()
        and DiagnosisTypeOf(4).isDischargeDiagnosis()
        and not DiagnosisTypeOf(1).isDischargeDiagnosis()
        and not DiagnosisTypeOf(5).isDischargeDiagnosis()
    else true
  end

define TestIsPrimaryProcedure:
  case "Case"
    when '07-Diagnosis-Procedure-Type' then
      ProcedureTypeOf(1).isPrimaryProcedure()
        and not ProcedureTypeOf(2).isPrimaryProcedure()
        and not ProcedureTypeOf(3).isPrimaryProcedure()
    else true
  end

define TestIsSecondaryProcedure:
  case "Case"
    when '07-Diagnosis-Procedure-Type' then
      ProcedureTypeOf(2).isSecondaryProcedure()
        and not ProcedureTypeOf(1).isSecondaryProcedure()
        and not ProcedureTypeOf(3).isSecondaryProcedure()
    else true
  end

/*
 * Coverage status
 */

define TestCoverageStatusDeclarations:
  ClaimCommon."coverage-active" ~ Code 'active' from "ClaimStatus"
    and ClaimCommon."coverage-cancelled" ~ Code 'cancelled' from "ClaimStatus"
    and ClaimCommon."coverage-draft" ~ Code 'draft' from "ClaimStatus"
    and ClaimCommon."coverage-entered-in-error" ~ Code 'entered-in-error' from "ClaimStatus"

define TestCoverageIsActive:
  case "Case"
    when '09-Coverage-Status' then
      GetCoverage('cov-09-active').isActive()
        and not GetCoverage('cov-09-cancelled').isActive()
        and not GetCoverage('cov-09-draft').isActive()
        and not GetCoverage('cov-09-entered-in-error').isActive()
    else true
  end

define TestCoverageActive:
  case "Case"
    when '09-Coverage-Status' then SameIds(CoverageIds("Coverages".active()), { 'cov-09-active' })
    when '08-No-Claims' then not exists "Coverages".active()
    else true
  end

define TestCoverageIsCancelled:
  case "Case"
    when '09-Coverage-Status' then
      SameIds(CoverageIds("Coverages" C where C.isCancelled()), { 'cov-09-cancelled' })
    else true
  end

define TestCoverageIsDraft:
  case "Case"
    when '09-Coverage-Status' then
      SameIds(CoverageIds("Coverages" C where C.isDraft()), { 'cov-09-draft' })
    else true
  end

define TestCoverageIsEnteredInError:
  case "Case"
    when '09-Coverage-Status' then
      SameIds(CoverageIds("Coverages" C where C.isEnteredInError()), { 'cov-09-entered-in-error' })
    else true
  end
