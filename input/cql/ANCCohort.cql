/*
@description: Example cohort definition logic for antenatal care
@comment: Used by the ANC Cohort Definition example, and by the end-to-end [Worked Example](worked-example.html).
*/
library ANCCohort version '3.0.0'

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2' called FHIRHelpers
include FHIRCommon version '3.0.0' called FHIRCommon
include ObservationCommon version '3.0.0' called ObservationCommon

codesystem "ANCM Concept Codes": 'http://hl7.org/fhir/uv/cql/CodeSystem/example'

code "Pregnancy Confirmed": 'ANC.B4.DE1' from "ANCM Concept Codes" display 'Pregnancy Confirmed'

parameter "Measurement Period" Interval<DateTime>
  default Interval[@2013-01-01T00:00:00.000Z, @2014-01-01T00:00:00.000Z)

context Patient

define "Is Antenatal Care Applicable":
  "Is Pregnancy Confirmed" is true

/*
@description: Observations confirming pregnancy that are effective during the measurement period
*/
define "Pregnancy Confirmation Observations":
  [Observation: "Pregnancy Confirmed"] O
    where O.effective.toInterval() overlaps "Measurement Period"

/* Copied from ANCMContactDataElements */
/*
  @dataElement: ANC.B4.DE1 Pregnancy Confirmed
  @activity: ANC.B4 Confirm pregnancy
  @description: Pregnancy has been confirmed
*/
define "Is Pregnancy Confirmed":
  "Pregnancy Confirmation Observations".resulted().mostRecent().value as boolean
