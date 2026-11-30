/*
@description: Common terminologies and functions used in FHIR-based CQL artifacts to access observations and diagnostic
reports
@comment: Functions for accessing information about the Observation and DiagnosticReport resources, aligned with the
[Observation Patterns](https://hl7.org/fhir/uv/cql/patterns-observation.html) topic of this implementation guide.
The Observation category and status functions and code declarations, the Observation `mostRecent()` function, and
the Observation and DiagnosticReport temporal accessors were defined in FHIRCommon in previous versions of this
implementation guide (see https://jira.hl7.org/browse/FHIR-60026).
*/
library ObservationCommon version '3.0.0'

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2'
include FHIRCommon version '3.0.0'

codesystem "LOINC": 'http://loinc.org'
codesystem "ObservationStatusCodes": 'http://hl7.org/fhir/observation-status'
codesystem "ObservationCategoryCodes": 'http://terminology.hl7.org/CodeSystem/observation-category'
codesystem "ObservationInterpretation": 'http://terminology.hl7.org/CodeSystem/v3-ObservationInterpretation'
codesystem "DiagnosticReportStatusCodes": 'http://hl7.org/fhir/diagnostic-report-status'

// Observation Status Codes
code "observation-registered": 'registered' from "ObservationStatusCodes" display 'Registered'
code "observation-preliminary": 'preliminary' from "ObservationStatusCodes" display 'Preliminary'
code "observation-final": 'final' from "ObservationStatusCodes" display 'Final'
code "observation-amended": 'amended' from "ObservationStatusCodes" display 'Amended'
code "observation-corrected": 'corrected' from "ObservationStatusCodes" display 'Corrected'
code "observation-cancelled": 'cancelled' from "ObservationStatusCodes" display 'Cancelled'
code "observation-entered-in-error": 'entered-in-error' from "ObservationStatusCodes" display 'Entered in Error'
code "observation-unknown": 'unknown' from "ObservationStatusCodes" display 'Unknown'

// DiagnosticReport Status Codes
code "diagnosticreport-final": 'final' from "DiagnosticReportStatusCodes" display 'Final'
code "diagnosticreport-amended": 'amended' from "DiagnosticReportStatusCodes" display 'Amended'
code "diagnosticreport-corrected": 'corrected' from "DiagnosticReportStatusCodes" display 'Corrected'
code "diagnosticreport-appended": 'appended' from "DiagnosticReportStatusCodes" display 'Appended'

// Observation Category Codes
code "social-history": 'social-history' from "ObservationCategoryCodes" display 'Social History'
code "vital-signs": 'vital-signs' from "ObservationCategoryCodes" display 'Vital Signs'
code "imaging": 'imaging' from "ObservationCategoryCodes" display 'Imaging'
code "laboratory": 'laboratory' from "ObservationCategoryCodes" display 'Laboratory'
code "procedure": 'procedure' from "ObservationCategoryCodes" display 'Procedure'
code "survey": 'survey' from "ObservationCategoryCodes" display 'Survey'
code "exam": 'exam' from "ObservationCategoryCodes" display 'Exam'
code "therapy": 'therapy' from "ObservationCategoryCodes" display 'Therapy'
code "activity": 'activity' from "ObservationCategoryCodes" display 'Activity'

// Observation Interpretation Codes
code "Positive": 'POS' from "ObservationInterpretation" display 'Positive'
code "Negative": 'NEG' from "ObservationInterpretation" display 'Negative'

// Blood Pressure Codes (as used by the FHIR Blood Pressure vital signs profile)
code "Blood Pressure": '85354-9' from "LOINC" display 'Blood pressure panel with all children optional'
code "Systolic Blood Pressure": '8480-6' from "LOINC" display 'Systolic blood pressure'
code "Diastolic Blood Pressure": '8462-4' from "LOINC" display 'Diastolic blood pressure'

context Patient

/*
 * Category
 */

/*
@description: Returns true if the given observation has the given category
*/
define fluent function hasCategory(observation FHIR.Observation, category Code):
  exists (observation.category C
    where C ~ category
  )

/*
@description: Returns true if the given observation is a social history observation
*/
define fluent function isSocialHistory(observation FHIR.Observation):
  exists (observation.category C
    where C ~ "social-history"
  )

/*
@description: Returns true if the given observation is a vital sign
*/
define fluent function isVitalSign(observation FHIR.Observation):
  exists (observation.category C
    where C ~ "vital-signs"
  )

/*
@description: Returns true if the given observation is an imaging observation
*/
define fluent function isImaging(observation FHIR.Observation):
  exists (observation.category C
    where C ~ "imaging"
  )

/*
@description: Returns true if the given observation is a laboratory observation
*/
define fluent function isLaboratory(observation FHIR.Observation):
  exists (observation.category C
    where C ~ "laboratory"
  )

/*
@description: Returns true if the given observation is a procedure observation
*/
define fluent function isProcedure(observation FHIR.Observation):
  exists (observation.category C
    where C ~ "procedure"
  )

/*
@description: Returns true if the given observation is a survey observation
*/
define fluent function isSurvey(observation FHIR.Observation):
  exists (observation.category C
    where C ~ "survey"
  )

/*
@description: Returns true if the given observation is an exam observation
*/
define fluent function isExam(observation FHIR.Observation):
  exists (observation.category C
    where C ~ "exam"
  )

/*
@description: Returns true if the given observation is a therapy observation
*/
define fluent function isTherapy(observation FHIR.Observation):
  exists (observation.category C
    where C ~ "therapy"
  )

/*
@description: Returns true if the given observation is an activity observation
*/
define fluent function isActivity(observation FHIR.Observation):
  exists (observation.category C
    where C ~ "activity"
  )

/*
 * Status
 */

/*
@description: Returns true if the given observation has status final, amended, or corrected
*/
define fluent function isResulted(observation FHIR.Observation):
  observation.status ~ "observation-final".code
    or observation.status ~ "observation-amended".code
    or observation.status ~ "observation-corrected".code

/*
@description: Returns observations in the given list with a status of final, amended, or corrected
*/
define fluent function resulted(observations List<FHIR.Observation>):
  observations observation
    where observation.isResulted()

/*
@description: Returns true if the given observation has a status of final
*/
define fluent function isFinal(observation FHIR.Observation):
  observation.status ~ "observation-final".code

/*
@description: Returns observations in the given list with a status of final
*/
define fluent function final(observations List<FHIR.Observation>):
  observations observation
    where observation.isFinal()

/*
@description: Returns true if the given observation has a status of amended
*/
define fluent function isAmended(observation FHIR.Observation):
  observation.status ~ "observation-amended".code

/*
@description: Returns observations in the given list with a status of amended
*/
define fluent function amended(observations List<FHIR.Observation>):
  observations observation
    where observation.isAmended()

/*
@description: Returns true if the given observation has a status of corrected
*/
define fluent function isCorrected(observation FHIR.Observation):
  observation.status ~ "observation-corrected".code

/*
@description: Returns observations in the given list with a status of corrected
*/
define fluent function corrected(observations List<FHIR.Observation>):
  observations observation
    where observation.isCorrected()

/*
 * Temporal accessors
 */

/*
@description: Returns the clinically relevant period for the given observation, i.e. the `effective` element as an interval
@comment: Returns the `effective` element of the observation, normalized to an `Interval<DateTime>` using the `toInterval()`
function.
As with `toInterval()`, a run-time error is raised if the element is a Timing, because a single interval cannot be determined from it.
See the [Temporal Accessors](https://hl7.org/fhir/uv/cql/patterns.html#temporal-accessors) discussion for more
information on the use of temporal accessor functions, and to provide feedback on this pattern.
*/
define fluent function relevantPeriod(observation FHIR.Observation):
  observation.effective.toInterval()

/*
@description: Returns when the given observation was authored, i.e. the `issued` element
@comment: Returns the `issued` element of the observation as a `DateTime`.
See the [Temporal Accessors](https://hl7.org/fhir/uv/cql/patterns.html#temporal-accessors) discussion for more
information on the use of temporal accessor functions, and to provide feedback on this pattern.
*/
define fluent function authorDateTime(observation FHIR.Observation):
  observation.issued.value

/*
@description: Returns the most recent Observation by issued
*/
define fluent function mostRecent(observations List<FHIR.Observation>):
  Last(
    observations O
      sort by issued.value
  )

/*
 * Interpretation
 */

/*
@description: Returns true if the given observation has an interpretation equivalent to the given code
@comment: The `interpretation` element is optional, and may not be coded as expected (e.g. it may use a code system
other than [ObservationInterpretation](http://terminology.hl7.org/CodeSystem/v3-ObservationInterpretation)), so logic
should ensure that data conforms with its expectations before relying on this element.
*/
define fluent function hasInterpretation(observation FHIR.Observation, interpretation Code):
  exists (observation.interpretation I where I ~ interpretation)

/*
@description: Returns true if the given observation has an interpretation of positive (`POS`)
*/
define fluent function isPositive(observation FHIR.Observation):
  observation.hasInterpretation("Positive")

/*
@description: Returns observations in the given list that have an interpretation of positive (`POS`)
*/
define fluent function positive(observations List<FHIR.Observation>):
  observations O
    where O.isPositive()

/*
@description: Returns true if the given observation has an interpretation of negative (`NEG`)
*/
define fluent function isNegative(observation FHIR.Observation):
  observation.hasInterpretation("Negative")

/*
@description: Returns observations in the given list that have an interpretation of negative (`NEG`)
*/
define fluent function negative(observations List<FHIR.Observation>):
  observations O
    where O.isNegative()

/*
 * Components
 */

/*
@description: Returns the component of the given observation with a code equivalent to the given code
@comment: Returns `null` if the observation has no component with the given code, and the first such component (in
the order they appear in the observation) if it has more than one.
*/
define fluent function component(observation FHIR.Observation, code Code):
  First(observation.component C where C.code ~ code)

/*
@description: Returns the systolic blood pressure component of the given blood pressure observation
@comment: Returns the component with a code of `8480-6` (Systolic blood pressure), as defined by the FHIR
[Blood Pressure](https://hl7.org/fhir/R4/bp.html) vital signs profile, or `null` if there is no such component.
*/
define fluent function systolic(bloodPressure FHIR.Observation):
  bloodPressure.component("Systolic Blood Pressure")

/*
@description: Returns the diastolic blood pressure component of the given blood pressure observation
@comment: Returns the component with a code of `8462-4` (Diastolic blood pressure), as defined by the FHIR
[Blood Pressure](https://hl7.org/fhir/R4/bp.html) vital signs profile, or `null` if there is no such component.
*/
define fluent function diastolic(bloodPressure FHIR.Observation):
  bloodPressure.component("Diastolic Blood Pressure")

/*
 * DiagnosticReport
 */

/*
@description: Returns the clinically relevant period for the given diagnostic report, i.e. the `effective` element as an interval
@comment: Returns the `effective` element of the diagnostic report, normalized to an `Interval<DateTime>` using the `toInterval()`
function.
See the [Temporal Accessors](https://hl7.org/fhir/uv/cql/patterns.html#temporal-accessors) discussion for more
information on the use of temporal accessor functions, and to provide feedback on this pattern.
*/
define fluent function relevantPeriod(diagnosticReport FHIR.DiagnosticReport):
  diagnosticReport.effective.toInterval()

/*
@description: Returns when the given diagnostic report was authored, i.e. the `issued` element
@comment: Returns the `issued` element of the diagnostic report as a `DateTime`.
See the [Temporal Accessors](https://hl7.org/fhir/uv/cql/patterns.html#temporal-accessors) discussion for more
information on the use of temporal accessor functions, and to provide feedback on this pattern.
*/
define fluent function authorDateTime(diagnosticReport FHIR.DiagnosticReport):
  diagnosticReport.issued.value

/*
@description: Returns true if the given diagnostic report has a status of final, amended, corrected, or appended
*/
define fluent function isResulted(diagnosticReport FHIR.DiagnosticReport):
  diagnosticReport.status ~ "diagnosticreport-final".code
    or diagnosticReport.status ~ "diagnosticreport-amended".code
    or diagnosticReport.status ~ "diagnosticreport-corrected".code
    or diagnosticReport.status ~ "diagnosticreport-appended".code

/*
@description: Returns diagnostic reports in the given list with a status of final, amended, corrected, or appended
*/
define fluent function resulted(diagnosticReports List<FHIR.DiagnosticReport>):
  diagnosticReports D
    where D.isResulted()

/*
@description: Returns the observations in the given list that are referenced as results of the given diagnostic report
@comment: Returns the observations referenced by the `result` element of the diagnostic report. The observations
to consider are given as an argument, so that the logic retrieving them determines the criteria that apply (e.g.
terminology or status criteria).
*/
define fluent function results(diagnosticReport FHIR.DiagnosticReport, observations List<FHIR.Observation>):
  observations O
    where diagnosticReport.result.references(O)
