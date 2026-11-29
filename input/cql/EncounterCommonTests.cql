/*
@description: Tests for the EncounterCommon library
@comment: Each test expression is named `Test...` and evaluates to `true` when the test passes.

The test data is in `input/tests/library/EncounterCommonTests/<patient id>/`, one folder per patient, and each
patient id is the label of the test case it represents (e.g. `01-Hospitalization`). See the README there for what
each case contains. Every expression is evaluated once per case, so case tests list the expected result for each
case they cover, and are `true` for any other case. So every test must be `true` on every case: `false` or `null` is
a failure.
*/
library EncounterCommonTests

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2'
include FHIRCommon version '3.0.0'
include EncounterCommon version '3.0.0'

codesystem "RoleCode": 'http://terminology.hl7.org/CodeSystem/v3-RoleCode'
codesystem "Diagnosis Role": 'http://terminology.hl7.org/CodeSystem/diagnosis-role'

context Patient

// The case is the test case label, which is the patient id (and the name of the test case folder)
define "Case": Patient.id.value

define function "Encounter"(id String):
  singleton from ([Encounter] E where E.id = id)

define function "Condition"(id String):
  singleton from ([Condition] C where C.id = id)

define function "Ids"(encounters List<FHIR.Encounter>):
  encounters E return E.id.value

define function "Location Ids"(locations List<FHIR.Encounter.Location>):
  locations L return L.location.reference.value

define "Finished Encounters":
  [Encounter] E where E.status = 'finished'

define "Inpatient": "Encounter"('inp-1')

/*
 * Code declarations
 */

define TestCodeDeclarations:
  EncounterCommon."ER" ~ Code 'ER' from "RoleCode"
    and EncounterCommon."ETU" ~ Code 'ETU' from "RoleCode"
    and EncounterCommon."ICU" ~ Code 'ICU' from "RoleCode"
    and EncounterCommon."AD" ~ Code 'AD' from "Diagnosis Role"
    and EncounterCommon."billing" ~ Code 'billing' from "Diagnosis Role"
    and EncounterCommon."Billing" ~ EncounterCommon."billing"

/*
 * Temporal accessors and length of stay
 */

define TestRelevantPeriod:
  case "Case"
    when '01-Hospitalization' then
      "Inpatient".relevantPeriod() = Interval[@2024-01-11T10:30:00Z, @2024-01-15T09:00:00Z]
    when '02-In-Progress' then
      start of "Encounter"('inp-2').relevantPeriod() = @2024-02-01T08:00:00Z
    else true
  end

define TestLengthInDays:
  Interval[@2024-01-01T23:00:00Z, @2024-01-02T01:00:00Z].lengthInDays() = 1
    and Interval[@2024-01-01T01:00:00Z, @2024-01-01T23:00:00Z].lengthInDays() = 0

define TestLengthOfStay:
  case "Case"
    when '01-Hospitalization' then "Inpatient".lengthOfStay() = 4
    // An encounter with no end is ongoing, so its length of stay runs to the maximum DateTime
    when '02-In-Progress' then
      end of "Encounter"('inp-2').relevantPeriod() = maximum DateTime
        and "Encounter"('inp-2').lengthOfStay() = difference in days between @2024-02-01T08:00:00Z and maximum DateTime
    else true
  end

/*
 * Reasons and diagnoses
 */

define TestIsReasonForVisit:
  case "Case"
    when '01-Hospitalization' then
      "Condition"('cond-reason').isReasonForVisit("Inpatient")
        and not "Condition"('cond-principal').isReasonForVisit("Inpatient")
    else true
  end

define TestIsDiagnosisFor:
  case "Case"
    when '01-Hospitalization' then
      // Referenced by a diagnosis of the encounter
      "Condition"('cond-principal').isDiagnosisFor("Inpatient")
        // References the encounter
        and "Condition"('cond-other').isDiagnosisFor("Inpatient")
        // A reason for the visit, but not a diagnosis
        and not "Condition"('cond-reason').isDiagnosisFor("Inpatient")
        and not "Condition"('cond-principal').isDiagnosisFor("Encounter"('ed-1'))
    else true
  end

define TestDiagnoses:
  case "Case"
    when '01-Hospitalization' then
      (("Inpatient".diagnoses([Condition], EncounterCommon."AD")) C return C.id.value)
        = { 'cond-admit' }
    else true
  end

define TestPrincipalDiagnosis:
  case "Case"
    when '01-Hospitalization' then
      "Inpatient".principalDiagnosis([Condition]).id = 'cond-principal'
        and "Encounter"('ed-1').principalDiagnosis([Condition]) is null
    else true
  end

define TestPrincipalProcedure:
  case "Case"
    when '01-Hospitalization' then
      "Inpatient".principalProcedure([Procedure]).id = 'proc-1'
    else true
  end

/*
 * Locations
 */

define TestLocationsOfType:
  case "Case"
    when '01-Hospitalization' then
      "Location Ids"("Inpatient".locationsOfType([Location], EncounterCommon."ICU")) = { 'Location/icu' }
        and start of First("Encounter"('ed-1').locationsOfType([Location], EncounterCommon."ER")).period
          = @2024-01-10T20:05:00Z
        and not exists "Inpatient".locationsOfType([Location], EncounterCommon."ER")
    else true
  end

/*
 * Hospitalization
 */

define TestHospitalizationPeriods:
  case "Case"
    when '01-Hospitalization' then
      EncounterCommon.hospitalizationPeriods("Finished Encounters") = {
        Interval[@2024-01-10T20:00:00Z, @2024-01-15T09:00:00Z],
        Interval[@2024-03-01T09:00:00Z, @2024-03-01T09:30:00Z],
        Interval[@2024-06-01T12:00:00Z, @2024-06-01T15:00:00Z],
        Interval[@2024-06-01T16:30:00Z, @2024-06-01T17:00:00Z]
      }
    else true
  end

define TestHospitalization:
  case "Case"
    when '01-Hospitalization' then
      "Inpatient".hospitalization("Finished Encounters") = Interval[@2024-01-10T20:00:00Z, @2024-01-15T09:00:00Z]
        // Only the encounters given are considered
        and "Inpatient".hospitalization({ "Inpatient" }) = Interval[@2024-01-11T10:30:00Z, @2024-01-15T09:00:00Z]
        // The given encounter is considered even if it is not in the list
        and "Inpatient".hospitalization({ "Encounter"('obs-1') }) = Interval[@2024-01-10T23:30:00Z, @2024-01-15T09:00:00Z]
    else true
  end

define TestHospitalizationEncounters:
  case "Case"
    when '01-Hospitalization' then
      "Ids"("Inpatient".hospitalizationEncounters("Finished Encounters")) = { 'ed-1', 'obs-1', 'inp-1' }
        and "Ids"("Encounter"('ed-2').hospitalizationEncounters("Finished Encounters")) = { 'ed-2' }
    else true
  end

define TestHospitalizationLengthOfStay:
  case "Case"
    when '01-Hospitalization' then "Inpatient".hospitalizationLengthOfStay("Finished Encounters") = 5
    else true
  end

/*
 * Hospital days
 */

// A hospitalization from the evening of January 10 to the morning of January 15: 6 hospital days, length of stay 5
define "Hospital Stay": Interval[@2024-01-10T20:00:00.000Z, @2024-01-15T09:00:00.000Z]

// The same hospitalization recorded with a -05:00 offset, so that hospital days start at midnight -05:00
define "Offset Hospital Stay": Interval[@2024-01-10T20:00:00.000-05:00, @2024-01-15T09:00:00.000-05:00]

define TestHospitalDayNumber:
  "Hospital Stay".hospitalDayNumber(@2024-01-10T20:00:00.000Z) = 1
    and "Hospital Stay".hospitalDayNumber(@2024-01-10T23:59:59.999Z) = 1
    and "Hospital Stay".hospitalDayNumber(@2024-01-11T00:00:00.000Z) = 2
    and "Hospital Stay".hospitalDayNumber(@2024-01-13T08:00:00.000Z) = 4
    // The number of hospital days is the day number of the end, one more than the length of stay
    and "Hospital Stay".hospitalDayNumber(end of "Hospital Stay") = 6
    and "Hospital Stay".lengthInDays() = 5

define TestHospitalDayNumberBeforeStart:
  // The date before the hospitalization starts is day 0, even within 24 hours of the start
  "Hospital Stay".hospitalDayNumber(@2024-01-10T08:00:00.000Z) = 1
    and "Hospital Stay".hospitalDayNumber(@2024-01-09T23:00:00.000Z) = 0
    and "Hospital Stay".hospitalDayNumber(@2024-01-08T12:00:00.000Z) = -1

define TestHospitalDayNumberOffset:
  "Offset Hospital Stay".hospitalDayNumber(@2024-01-10T23:00:00.000-05:00) = 1
    and "Offset Hospital Stay".hospitalDayNumber(@2024-01-11T00:00:00.000-05:00) = 2
    // At day precision, each date is taken in the offset of its own value (no normalization), so 03:00Z on
    // January 11 is day 2, although it falls within hospital day 1 at -05:00
    and "Offset Hospital Stay".hospitalDayNumber(@2024-01-11T03:00:00.000Z) = 2
    and @2024-01-11T03:00:00.000Z during "Offset Hospital Stay".hospitalDay(1)

define TestHospitalDays:
  // Day 1 starts at the start of the hospitalization, not at midnight
  "Hospital Stay".hospitalDays(1, 3) = Interval[@2024-01-10T20:00:00.000Z, @2024-01-13T00:00:00.000Z)
    // A null end day means through the end of the hospitalization
    and "Hospital Stay".hospitalDays(4, null) = Interval[@2024-01-13T00:00:00.000Z, @2024-01-15T09:00:00.000Z]
    // The last day ends at the end of the hospitalization
    and "Hospital Stay".hospitalDays(5, 10) = Interval[@2024-01-14T00:00:00.000Z, @2024-01-15T09:00:00.000Z]
    // A day that starts after the hospitalization ends
    and "Hospital Stay".hospitalDays(7, null) is null
    and "Offset Hospital Stay".hospitalDays(2, 2)
      = Interval[@2024-01-11T00:00:00.000-05:00, @2024-01-12T00:00:00.000-05:00)

define TestHospitalDay:
  "Hospital Stay".hospitalDay(1) = Interval[@2024-01-10T20:00:00.000Z, @2024-01-11T00:00:00.000Z)
    and "Hospital Stay".hospitalDay(2) = Interval[@2024-01-11T00:00:00.000Z, @2024-01-12T00:00:00.000Z)
    and "Hospital Stay".hospitalDay(6) = Interval[@2024-01-15T00:00:00.000Z, @2024-01-15T09:00:00.000Z]
    and "Hospital Stay".hospitalDay(7) is null

define TestHospitalDaysPrecision:
  // Midnight takes the precision of the start of the hospitalization, so comparisons are certain
  Interval[@2024-01-10T20:00Z, @2024-01-12T10:00Z].hospitalDay(2) = Interval[@2024-01-11T00:00Z, @2024-01-12T00:00Z)
    and Interval[@2024-01-10T20:00Z, @2024-01-12T10:00Z].hospitalDayNumber(@2024-01-11T00:00Z) = 2

define TestHospitalDaysOfHospitalization:
  case "Case"
    when '01-Hospitalization' then
      "Inpatient".hospitalization("Finished Encounters").hospitalDays(4, null)
        = Interval[@2024-01-13T00:00:00Z, @2024-01-15T09:00:00Z]
        and "Inpatient".hospitalization("Finished Encounters").hospitalDayNumber(@2024-01-11T10:30:00Z) = 2
    else true
  end
