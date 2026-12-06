/*
@description: Tests for the ObservationCommon library
@comment: Each test expression is named with the number of the test and evaluates to `true` when the test passes.
Tests numbered `_51_` through `_78_` were defined in FHIRCommonTests before the functions moved to ObservationCommon,
and keep their numbers; tests named `Test...` are for functions added in ObservationCommon. The test data is in
`input/tests/library/ObservationCommonTests/example/` (see the README there).
*/
library ObservationCommonTests

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2'
include FHIRCommon version '3.0.0'
include ObservationCommon version '3.0.0'

context Patient

define function GetObservation(id String):
  singleton from ([Observation] O where O.id = id)

define function GetDiagnosticReport(id String):
  singleton from ([DiagnosticReport] D where D.id = id)

//* _51_ define fluent function hasCategory(observation FHIR.Observation, category Code):
define _51_TestHasCategory:
  exists (
    [Observation] O
      where O.id = 'some-day-smoker'
        and O.hasCategory(ObservationCommon."social-history")
  )

//* _52_ define fluent function isSocialHistory(observation FHIR.Observation):
define _52_TestIsSocialHistory:
  exists (
    [Observation] O
      where O.id = 'some-day-smoker'
        and O.isSocialHistory()
  )

//* _53_ define fluent function isVitalSign(observation FHIR.Observation):
define _53_TestIsVitalSign:
  exists (
    [Observation] O
      where O.id = 'temperature'
        and O.isVitalSign()
  )

//* _54_ define fluent function isImaging(observation FHIR.Observation):
define _54_TestIsImaging:
  not exists (
    [Observation] O
      where O.isImaging()
  )

//* _55_ define fluent function isLaboratory(observation FHIR.Observation):
define _55_TestIsLaboratory:
  exists (
    [Observation] O
      where O.id = 'blood-glucose'
        and O.isLaboratory()
  )

//* _56_ define fluent function isProcedure(observation FHIR.Observation):
define _56_TestIsProcedure:
  not exists (
    [Observation] O
      where O.id = 'example'
        and O.isProcedure()
  )

//* _57_ define fluent function isSurvey(observation FHIR.Observation):
define _57_TestIsSurvey:
  not exists (
    [Observation] O
      where O.id = 'example'
        and O.isSurvey()
  )
    
//* _58_ define fluent function isExam(observation FHIR.Observation):
define _58_TestIsExam:
  not exists (
    [Observation] O
      where O.id = 'example'
        and O.isExam()
  )
    
//* _59_ define fluent function isTherapy(observation FHIR.Observation):
define _59_TestIsTherapy:
  not exists (
    [Observation] O
      where O.id = 'example'
        and O.isTherapy()
  )
    
//* _60_ define fluent function isActivity(observation FHIR.Observation):
define _60_TestIsActivity:
  not exists (
    [Observation] O
      where O.id = 'example'
        and O.isActivity()
  )
    
//* _61_ define fluent function isResulted(observation FHIR.Observation):
define _61_TestIsResulted:
  exists (
    [Observation] O
      where O.id = 'example'
        and O.isResulted()
  )    

//* _62_ define fluent function resulted(observations List<FHIR.Observation>):
define _62_TestResulted:
  exists (
    [Observation] O
      where O.id = 'example'
  ).resulted()
    
//* _63_ define fluent function isFinal(observation FHIR.Observation):
define _63_TestIsFinal:
  exists (
    [Observation] O
      where O.id = 'example'
        and O.isFinal()
  )

//* _64_ define fluent function final(observations List<FHIR.Observation>):
define _64_TestFinal:
  exists (
    [Observation] O
      where O.id = 'example'
  ).final()
    
//* _65_ define fluent function isAmended(observation FHIR.Observation):
define _65_TestIsAmended:
  not exists (
    [Observation] O
      where O.id = 'example'
        and O.isAmended()
  )
    
//* _66_ define fluent function amended(observations List<FHIR.Observation>):
define _66_TestAmended:
  not exists (
    [Observation] O
      where O.id = 'example'
  ).amended()
    
//* _67_ define fluent function isCorrected(observation FHIR.Observation):
define _67_TestIsCorrected:
  not exists (
    [Observation] O
      where O.id = 'example'
        and O.isCorrected()
  )
    
//* _68_ define fluent function corrected(observations List<FHIR.Observation>):
define _68_TestCorrected:
  not exists (
    [Observation] O
      where O.id = 'example'
  ).corrected()
    
//* _73_ define fluent function mostRecent(observations List<FHIR.Observation>):
define _73_TestMostRecent:
  ([Observation]).mostRecent().id = 'some-day-smoker'

//* _78_ Temporal accessors: define fluent function relevantPeriod(...) and authorDateTime(...)
define _78B_TestRelevantPeriodObservation:
  (singleton from ([Observation] O where O.id = 'example')).relevantPeriod()
      = Interval[@2013-04-02T10:30:10+01:00, @2013-04-05T10:30:10+01:00]
    and (singleton from ([Observation] O where O.id = 'blood-glucose')).relevantPeriod()
      = Interval[@2005-07-05T, @2005-07-05T]

define _78D_TestRelevantPeriodDiagnosticReport:
  (singleton from ([DiagnosticReport] D where D.id = 'cbc')).relevantPeriod()
    = Interval[@2005-07-05T, @2005-07-05T]

define _78H_TestAuthorDateTime:
  (singleton from ([Observation] O where O.id = 'example')).authorDateTime() = @2013-04-03T15:30:10+01:00
    and (singleton from ([DiagnosticReport] D where D.id = 'cbc')).authorDateTime() = @2005-07-06T11:45:33+11:00

/*
 * Interpretation
 */

define TestHasInterpretation:
  GetObservation('interpretation-positive').hasInterpretation(ObservationCommon."Positive")
    and not GetObservation('interpretation-negative').hasInterpretation(ObservationCommon."Positive")
    // An observation with no interpretation
    and not GetObservation('example').hasInterpretation(ObservationCommon."Positive")

define TestIsPositive:
  GetObservation('interpretation-positive').isPositive()
    and not GetObservation('interpretation-negative').isPositive()

define TestIsNegative:
  GetObservation('interpretation-negative').isNegative()
    and not GetObservation('interpretation-positive').isNegative()

define TestPositive:
  ((([Observation]).positive()) O return O.id.value) = { 'interpretation-positive' }

define TestNegative:
  ((([Observation]).negative()) O return O.id.value) = { 'interpretation-negative' }

/*
 * Components
 */

define TestComponent:
  GetObservation('blood-pressure').component(ObservationCommon."Systolic Blood Pressure").value = 109 'mm[Hg]'
    and GetObservation('blood-pressure').component(ObservationCommon."Blood Pressure") is null

define TestSystolic:
  GetObservation('blood-pressure').systolic().value = 109 'mm[Hg]'
    and GetObservation('blood-glucose').systolic() is null

define TestDiastolic:
  GetObservation('blood-pressure').diastolic().value = 44 'mm[Hg]'

/*
 * DiagnosticReport
 */

define TestDiagnosticReportIsResulted:
  GetDiagnosticReport('cbc').isResulted()
    and not GetDiagnosticReport('preliminary-report').isResulted()

define TestDiagnosticReportResulted:
  not exists ((([DiagnosticReport]).resulted()) D where D.id = 'preliminary-report')
    and exists ((([DiagnosticReport]).resulted()) D where D.id = 'cbc')

define TestDiagnosticReportResults:
  ((GetDiagnosticReport('cbc').results([Observation])) O return O.id.value sort asc)
    = { 'erythrocytes', 'hemoglobin', 'mchc', 'neutrophils' }
    and not exists GetDiagnosticReport('chest-xray-report').results([Observation])
