/*
@description: Tests for the PatientCommon library
@comment: Each test expression is named `Test...` and evaluates to `true` when the test passes.

The test data is in `input/tests/library/PatientCommonTests/<patient id>/`, one folder per patient, and each
patient id is the label of the test case it represents (e.g. `01-Birth-Date`). See the README there for what each
case contains. Every expression is evaluated once per case, so case tests list the expected result for each case
they cover, and are `true` for any other case. So every test must be `true` on every case: `false` or `null` is a
failure.
*/
library PatientCommonTests

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2'
include FHIRCommon version '3.0.0'
include PatientCommon version '3.0.0'

codesystem "LOINC": 'http://loinc.org'
codesystem "SNOMEDCT": 'http://snomed.info/sct'

context Patient

// The case is the test case label, which is the patient id (and the name of the test case folder)
define "Case": Patient.id.value

define function "Family"(name FHIR.HumanName): name.family.value

define function "First Given"(name FHIR.HumanName): First(name.given G return G.value)

define "Sex Parameter Codes":
  (Patient.sexParameterForClinicalUse()) S return First(S.value.coding C return C.code.value)

define function "Sex Parameter Codes As Of"(asOf DateTime):
  (Patient.sexParameterForClinicalUse(asOf)) S return First(S.value.coding C return C.code.value)

/*
 * Code declarations
 */

define TestCodeDeclarations:
  PatientCommon."Birthdate" ~ Code '21112-8' from "LOINC"
    and PatientCommon."Dead" ~ Code '419099009' from "SNOMEDCT"

/*
 * Age
 */

define TestAgeInYearsAt:
  case "Case"
    when '01-Birth-Date' then
      Patient.ageInYearsAt(@2025-03-14T12:00:00Z) = 24
        and Patient.ageInYearsAt(@2025-03-15T12:00:00Z) = 25
    // The birth time is not used for age in years
    when '02-Birth-Time' then
      Patient.ageInYearsAt(@2001-03-15T00:00:00Z) = 1
    else true
  end

define TestAgeInMonthsAt:
  case "Case"
    when '01-Birth-Date' then
      Patient.ageInMonthsAt(@2000-05-14T12:00:00Z) = 1
        and Patient.ageInMonthsAt(@2000-05-15T12:00:00Z) = 2
    else true
  end

define TestAgeInDaysAt:
  case "Case"
    when '01-Birth-Date' then
      Patient.ageInDaysAt(@2000-03-25T12:00:00Z) = 10
    // The birth time is used for age in days: a day has not passed until 22:30 the following day
    when '02-Birth-Time' then
      Patient.ageInDaysAt(@2000-03-16T22:29:00Z) = 0
        and Patient.ageInDaysAt(@2000-03-16T22:30:00Z) = 1
    else true
  end

// The current age functions are equivalent to the as-of functions as of now
define TestCurrentAge:
  case "Case"
    when '01-Birth-Date' then
      Patient.ageInYears() = Patient.ageInYearsAt(Now())
        and Patient.ageInMonths() = Patient.ageInMonthsAt(Now())
        and Patient.ageInDays() = Patient.ageInDaysAt(Now())
    else true
  end

/*
 * Name
 */

define TestOfficialName:
  case "Case"
    when '01-Birth-Date' then "Family"(Patient.officialName()) = 'Smith'
    when '02-Birth-Time' then Patient.officialName() is null
    else true
  end

define TestUsualName:
  case "Case"
    when '01-Birth-Date' then "First Given"(Patient.usualName()) = 'Bob'
    when '02-Birth-Time' then "First Given"(Patient.usualName()) = 'Alex'
    else true
  end

define TestName:
  case "Case"
    when '01-Birth-Date' then "Family"(Patient.name()) = 'Smith'
    when '02-Birth-Time' then "First Given"(Patient.name()) = 'Alex'
    when '03-Sex-Parameter' then Patient.name() is null
    else true
  end

/*
 * Deceased
 */

// 02 has deceasedBoolean true, 03 has deceasedDateTime, 01 has no deceased element
define TestIsDeceased:
  case "Case"
    when '01-Birth-Date' then not Patient.isDeceased()
    when '02-Birth-Time' then Patient.isDeceased()
    when '03-Sex-Parameter' then Patient.isDeceased() and not (Patient.deceased is true)
    else true
  end

/*
 * Sex parameter for clinical use
 */

define TestSexParameterForClinicalUse:
  case "Case"
    when '03-Sex-Parameter' then
      Count("Sex Parameter Codes") = 2
        and "Sex Parameter Codes As Of"(@2015-06-01T00:00:00Z) = { 'female-typical' }
        and First("Sex Parameter Codes As Of"(@2022-06-01T00:00:00Z)) = 'specified'
    when '01-Birth-Date' then not exists "Sex Parameter Codes"
    else true
  end
