/*
@description: Common functions and declarations for the FHIR Patient resource
@comment: This library defines functions for patient age, sex parameters for clinical use, and related declarations,
for use in FHIR-based CQL artifacts. See [Patient Patterns](https://hl7.org/fhir/uv/cql/patterns-patient.html) for
patterns that make use of this library.

The age functions and the sexParameterForClinicalUse functions, and the Birthdate and Dead code declarations, were
previously defined in FHIRCommon, and are now defined only in this library, with the same signatures and meaning (see
https://jira.hl7.org/browse/FHIR-60026). The birthTime, birthDateTime, whenTurned, and whenAged functions remain in
FHIRCommon, because the FHIRCommon toInterval function uses them to convert Age and Range values.
*/
library PatientCommon version '3.0.0'

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2'
include FHIRCommon version '3.0.0'

codesystem "LOINC": 'http://loinc.org'
codesystem "SNOMEDCT": 'http://snomed.info/sct'

code "Birthdate": '21112-8' from "LOINC" display 'Birth date'
code "Dead": '419099009' from "SNOMEDCT" display 'Dead'

context Patient

/*
@description: Returns the age in days of the patient as of the given date, using birth time if known
@comment: This function returns the number of whole days between the patient birth date 
and the asOf date. If the patient has a birthTime, the calculation is performed using the 
birthDateTime, and the time component of the asOf parameter is considered. Note that when 
the birth time is known, timezone offset normalization will be used.
*/
define fluent function ageInDaysAt(patient FHIR.Patient, asOf System.DateTime):
  if patient.birthTime() is not null then
    CalculateAgeInDaysAt(patient.birthDateTime(), asOf)
  else
    CalculateAgeInDaysAt(patient.birthDate, date from asOf)

/*
@description: Returns the current age in days of the patient, using birth time if known
@comment: This function returns the number of whole days between the patient birth date 
and the current date. If the patient has a birthTime, the calculation is performed using the 
birthDateTime and Now(), otherwise the calculation is performed using Today(). Note that when 
the birth time is known, timezone offset normalization will be used.
*/
define fluent function ageInDays(patient FHIR.Patient):
  if patient.birthTime() is not null then
    CalculateAgeInDaysAt(patient.birthDateTime(), Now())
  else
    CalculateAgeInDaysAt(patient.birthDate, Today())

/*
@description: Returns the age in months of the patient as of the given date, using birth time if known
@comment: This function returns the number of whole calendar months between the patient birth date 
and the asOf date. If the patient has a birthTime, the calculation is performed using the 
birthDateTime, and the time component of the asOf parameter is considered. Note that when 
the birth time is known, timezone offset normalization will be used.
*/
define fluent function ageInMonthsAt(patient FHIR.Patient, asOf System.DateTime):
  if patient.birthTime() is not null then
    CalculateAgeInMonthsAt(patient.birthDateTime(), asOf)
  else
    CalculateAgeInMonthsAt(patient.birthDate, date from asOf)

/*
@description: Returns the current age in months of the patient, using birth time if known
@comment: This function returns the number of whole calendar months between the patient birth date 
and the current date. If the patient has a birthTime, the calculation is performed using the 
birthDateTime and Now(), otherwise the calculation is performed using Today(). Note that when 
the birth time is known, timezone offset normalization will be used.
*/
define fluent function ageInMonths(patient FHIR.Patient):
  if patient.birthTime() is not null then
    CalculateAgeInMonthsAt(patient.birthDateTime(), Now())
  else
    CalculateAgeInMonthsAt(patient.birthDate, Today())

/*
@description: Returns the age in years of the patient, as of the given date
@comment: This function returns the number of whole calendar years between the patient birth 
date and the given date. Regardless of whether the patient has a birthTime, the calculation is
performed using only the birth date. If the given date has a time component, it is ignored, on 
the grounds that birth time is almost universally not considered when determining age in years.
*/
define fluent function ageInYearsAt(patient FHIR.Patient, asOf System.DateTime):
  CalculateAgeInYearsAt(patient.birthDate, date from asOf)

/*
@description: Returns the current age in years of the patient
@comment: This function returns the number of whole calendar years between the patient birth 
date and the current date. Regardless of whether the patient has a birthTime, the calculation is
performed using only the birth date and Today(), on the grounds that birth time is almost universally 
not considered when determining age in years.
*/
define fluent function ageInYears(patient FHIR.Patient):
  CalculateAgeInYearsAt(patient.birthDate, Today())

/*
@description: Returns all [sexParameterForClinicalUse](https://hl7.org/fhir/extensions/StructureDefinition-patient-sexParameterForClinicalUse.html) elements for the patient
*/
define fluent function sexParameterForClinicalUse(patient FHIR.Patient):
  (patient.exts('http://hl7.org/fhir/StructureDefinition/patient-sexParameterForClinicalUse')) E
    return {
      value: E.ext('value').value as FHIR.CodeableConcept,
      period: E.ext('period').value as FHIR.Period,
      comment: E.ext('comment').value as FHIR.string,
      supportingInfo: (E.exts('supportingInfo')) SI return SI.value as Choice<FHIR.CodeableConcept, FHIR.Reference>,
      intendedClinicalUse: (E.exts('intendedClinicalUse')) CU return CU.value as Choice<FHIR.CodeableConcept, FHIR.Reference>
    }

/*
@description: Returns all [sexParameterForClinicalUse](https://hl7.org/fhir/extensions/StructureDefinition-patient-sexParameterForClinicalUse.html) 
elements for the patient applicable as of the given date and time
@comment: Returns sexParameterForClinicalUse elements defined for the patient that either have no period specified, or have a period that includes 
the specified asOf. Elements are returned in descending chronological order by the start of the period element (so the most recent element is first).
*/
define fluent function sexParameterForClinicalUse(patient FHIR.Patient, asOf System.DateTime):
  (patient.sexParameterForClinicalUse()) SPCU
    where asOf is null or SPCU.period is null or asOf during SPCU.period
    sort by start of period desc

/*
@description: Returns the current official name of the patient, if present
@comment: Returns the most recent name with a use of `official` that either has no period, or has a period that
includes today.
*/
define fluent function officialName(patient FHIR.Patient):
  First(
    patient.name N
      where N.use ~ 'official'
        and (N.period is null or N.period includes Today())
      sort by start of period desc
  )

/*
@description: Returns the current usual name of the patient, if present
@comment: Returns the most recent name with a use of `usual` that either has no period, or has a period that
includes today.
*/
define fluent function usualName(patient FHIR.Patient):
  First(
    patient.name N
      where N.use ~ 'usual'
        and (N.period is null or N.period includes Today())
      sort by start of period desc
  )

/*
@description: Returns the current name of the patient
@comment: Returns the official name of the patient if present, otherwise the usual name, otherwise the most recent
name that either has no period, or has a period that includes today. Note that the presentation of a name (e.g. the
order of the given and family names) is realm-specific, so this function returns the HumanName, rather than a string.
*/
define fluent function name(patient FHIR.Patient):
  Coalesce(
    patient.officialName(),
    patient.usualName(),
    First(
      patient.name N
        where N.period is null or N.period includes Today()
        sort by start of period desc
    )
  )

/*
@description: Returns true if the patient is deceased, whether the deceased element is a boolean or a dateTime
@comment: The deceased element of Patient is a choice of a boolean or a dateTime. Testing `Patient.deceased is true`
returns false (not null) for a patient whose deceased element is a dateTime, so this function tests for both: the
result is true if the deceased element is `true`, or is a dateTime, and false otherwise.
*/
define fluent function isDeceased(patient FHIR.Patient):
  patient.deceased is true
    or patient.deceased is FHIR.dateTime
