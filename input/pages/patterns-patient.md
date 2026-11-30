{:toc}

{: #patterns-patient}

This topic provides patterns for accessing information about the patient in CQL, using the FHIR [Patient](https://hl7.org/fhir/R4/patient.html) resource. In a library with a `Patient` context, the patient is available using the `Patient` expression, which is defined by the data model.

The functions used in the examples below are defined in the [PatientCommon](Library-PatientCommon.html) library (age, name, deceased, and sex parameter for clinical use) and the [FHIRCommon](Library-FHIRCommon.html) library (birth date and time), which content IGs can use by including them:

```cql
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.2' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '3.0.0' called FHIRCommon
include hl7.fhir.uv.cql.PatientCommon version '3.0.0' called PatientCommon
```

|Quick Reference||
|---|---|
|Libraries|[PatientCommon](Library-PatientCommon.html), [FHIRCommon](Library-FHIRCommon.html), using the subset of the [standard include block](patterns.html#standard-include-block) shown above|
|Main functions|PatientCommon: `ageInYears()`, `ageInYearsAt()` (and the days and months forms), `sexParameterForClinicalUse()`, `isDeceased()`, `name()`, `officialName()`, `usualName()`; FHIRCommon: `birthDateTime()`, `birthTime()`, `whenTurned()`, `whenAged()`|
|See also|[Patterns](patterns.html) (including the [Roadmap](patterns.html#roadmap)), [Conventions](conventions.html), [Library Reference](reference.html#shared-library-index)|
{: .grid}

> NOTE: The age and sexParameterForClinicalUse functions were defined in FHIRCommon in previous versions of this implementation guide, and are now defined in PatientCommon. The birthTime, birthDateTime, whenTurned, and whenAged functions remain in FHIRCommon, because the FHIRCommon `toInterval()` function uses them to convert `Age` and `Range` values.

### Modifier Elements
{: #patient-modifier-elements}

The Patient resource defines the following [modifier elements](patterns.html#modifier-elements):

* `active`: Whether the patient record is in active use
* `deceased[x]`: Whether the patient is deceased (see [Deceased](#deceased))
* `link`: Links to other Patient (or RelatedPerson) resources that concern the same individual, such as a record that has been replaced by, or merged with, another record

In general, applications should ensure that these elements are appropriately set for their use case. For many applications, such as decision support invoked within a clinical workflow, the context will already have established that the patient is active and not deceased. Where it has not, logic should consider these elements explicitly, for example:

```cql
define "Patient Is Active":
  Patient.active is not false
```

Note the use of `is not false`, rather than `= true`, because the `active` element is optional, and a patient record without an `active` element is generally assumed to be active (see [Missing Information](patterns.html#missing-information)). Applications should also consider whether their functionality would be impacted by the presence of `link` elements, which may indicate that information about the patient is recorded in more than one Patient resource.

### Birth Date and Time
{: #birth-date-and-time}

Typically, the patient's birth date is represented using the `birthDate` element:

```cql
Patient.birthDate
```

FHIR also defines a [birthTime]({{site.data.fhir.ver.ext}}/StructureDefinition-patient-birthTime.html) extension, and applications that need this level of specificity (for example, for neonatal logic) can make use of it. The FHIRCommon library defines a function for accessing the extension, and a function that returns the birth date as a DateTime, using the birth time if present:

```cql
Patient.birthTime()
Patient.birthDateTime()
```

### Age
{: #age}

CQL provides built-in functions to calculate the age of a patient, either as of now, or as of a particular date. The PatientCommon library defines the following age functions:

|Function|Description|
|----|----|
|`.ageInYears()`|The current age of the patient in whole years, based on the birth date|
|`.ageInYearsAt(asOf)`|The age of the patient in whole years as of the given date, based on the birth date|
|`.ageInMonths()`|The current age of the patient in whole months, using the birth time if known|
|`.ageInMonthsAt(asOf)`|The age of the patient in whole months as of the given date and time, using the birth time if known|
|`.ageInDays()`|The current age of the patient in whole days, using the birth time if known|
|`.ageInDaysAt(asOf)`|The age of the patient in whole days as of the given date and time, using the birth time if known|
{: .grid}

The age in years functions use only the birth date, on the grounds that birth time is almost universally not considered when determining age in years, whereas the age in months and days functions use the birth time, if known.

In logic that is evaluated for a patient at the point of care, such as decision support or a questionnaire, age is typically calculated as of today:

```cql
define "Patient Age Between 50 And 75":
  Patient.ageInYears() between 50 and 75
```

In logic that is evaluated retrospectively, such as a quality measure or a cohort definition, age is typically calculated as of a specific date, such as the start of a measurement period, so that the result does not depend on when the logic is evaluated:

```cql
define "Patient Age Between 50 And 75 At Start Of Measurement Period":
  Patient.ageInYearsAt(date from start of "Measurement Period") between 50 and 75
```

> NOTE: CQL supports age calculations over both `Date` and `DateTime` values. The `DateTime` calculations take the timezone offset into account, which can produce unexpected results when the offset of the as-of value differs from the timezone offset of the evaluation (see [Timezone and Timezone Offset Handling](patterns.html#timezone-and-timezone-offset-handling)). To avoid these edge cases, best practice is to use the `date from` extractor on the as-of value, as above, when calculating age in years. The `ageInYears()` and `ageInYearsAt()` functions already apply this extractor.

To determine when the patient was a given age, the FHIRCommon library also defines the `whenTurned()` and `whenAged()` functions, which return the date the patient turned the given age, and the interval during which the patient was the given age (or range of ages), respectively.

### Gender
{: #gender}

The patient's administrative gender is represented using codes from the [AdministrativeGender](https://hl7.org/fhir/R4/codesystem-administrative-gender.html) code system:

```cql
define "Patient Is Male":
  Patient.gender = 'male'
```

Because the `gender` element has a _required_ binding, only the codes in the bound value set can be used, and so the logic can compare the element to the code value directly (see [code](patterns.html#code)).

> NOTE: Administrative gender is not intended to represent biological sex, or the sex to be used for clinical purposes. For logic that depends on sex for clinical purposes (for example, reference ranges or screening criteria), see [Sex Parameter for Clinical Use](#sex-parameter-for-clinical-use).

### Sex Parameter for Clinical Use
{: #sex-parameter-for-clinical-use}

The [sexParameterForClinicalUse]({{site.data.fhir.ver.ext}}/StructureDefinition-patient-sexParameterForClinicalUse.html) extension records a parameter that can be used for clinical decisions, such as the selection of reference ranges or screening criteria, that would otherwise depend on the sex of the patient. A patient may have more than one such parameter, with different periods of applicability. The PatientCommon library defines two functions for accessing the extension:

* `.sexParameterForClinicalUse()`: Returns all the sex parameters for clinical use for the patient, as tuples with `value`, `period`, `comment`, `supportingInfo`, and `intendedClinicalUse` elements
* `.sexParameterForClinicalUse(asOf)`: Returns the sex parameters for clinical use that apply as of the given date and time (i.e. that either have no period, or have a period that includes the given date and time), most recent first

For example:

```cql
define "Sex Parameter Female Typical At Start Of Measurement Period":
  exists (
    (Patient.sexParameterForClinicalUse(start of "Measurement Period")) SPCU
      where SPCU.value ~ "Female Typical"
  )
```

Realm-specific implementation guides may define additional extensions for recording the sex of a patient (for example, US Core defines extensions for birth sex and individual sex), and the libraries defined by those guides may provide functions for accessing them.

### Deceased
{: #deceased}

The `deceased` element of Patient is a _choice_ of a `boolean` or a `dateTime` (see [Choices](patterns.html#choices)), so a patient may be recorded as deceased either with a value of `true`, or with the date and time of death. Logic can access the element as the type it needs:

```cql
define "Patient Deceased During Measurement Period":
  Patient.deceased during day of "Measurement Period"
```

However, no value conversion takes place between the choices. In particular, `Patient.deceased is true` is `false`, rather than `null`, for a patient whose `deceased` element is a dateTime, so a test that only considers the boolean choice will not identify such a patient as deceased. The PatientCommon `isDeceased()` function considers both choices:

```cql
define "Patient Is Deceased":
  Patient.isDeceased()
```

### Name
{: #name}

Although the name of the patient is typically already known in the context in which logic is evaluated, logic may need to access it, for example to present it to a user. Because FHIR allows a patient to have multiple names, for different uses and different periods of time, the name of a patient is not always straightforward to determine. The PatientCommon library defines the following functions for selecting a name:

* `.officialName()`: The current name with a use of `official`, if present
* `.usualName()`: The current name with a use of `usual`, if present
* `.name()`: The official name if present, otherwise the usual name, otherwise the most recent current name

In each case, a _current_ name is one that either has no period, or has a period that includes today, and the most recent such name (by the start of its period) is returned:

```cql
define "Patient Family Name":
  Patient.name().family
```

These functions return the `HumanName`, rather than a formatted string, because the presentation of a name (for example, the order of the given and family names) is realm-specific. Realm-specific implementation guides may define functions for formatting names according to the conventions of their realm.
