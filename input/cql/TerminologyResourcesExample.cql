/*
@description: An example library illustrating the use of a concept map and code system supplements in CQL
@comment: CQL does not define operators for concept maps or for the properties of code system
supplements, so this library retrieves the ConceptMap and CodeSystem resources as data and navigates
their content. Because a retrieve is evaluated by the data provider, not the terminology provider, the
resources must be available to the data provider when the library is evaluated. The resources are
dependencies of the library, in the same way as the code systems and value sets it uses (see
[Terminology Transformations](conformance.html#terminology-transformations)). See
[Concept Maps and Code System Supplements](patterns.html#concept-maps-and-code-system-supplements)
for a discussion of these patterns.
*/
library TerminologyResourcesExample

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2'

codesystem "RxNorm": 'http://www.nlm.nih.gov/research/umls/rxnorm'
codesystem "SNOMEDCT": 'http://snomed.info/sct'

valueset "Emergency Department Visit": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.292'
valueset "Encounter Inpatient": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.307'

code "Abiotrophia": '115161005' from "SNOMEDCT" display 'Abiotrophia'
code "Abiotrophia defectiva": '113714003' from "SNOMEDCT" display 'Abiotrophia defectiva'
code "Abiotrophia species": '372391001' from "SNOMEDCT" display 'Abiotrophia species'
code "Legionnaire's disease": '266186009' from "SNOMEDCT" display '(Legionella) or (Legionnaire\'s disease)'
code "Cholera": '186087007' from "SNOMEDCT" display '(Cholera) or (Vibrio cholerae)'

/*
@description: The canonical URL of the code system supplement that provides the MME conversion factors
@comment: The conversion factors are configuration, so the supplement used is a parameter of the
library, rather than being fixed by the logic. A different set of conversion factors can be used by
supplying the canonical URL of another supplement that defines the same properties.
*/
parameter "MME Conversion Factors" String default 'http://hl7.org/fhir/uv/cql/CodeSystem/mme-conversion-factors-example'

context Patient

/*
 * Concept Map: Encounter Type to Encounter Class
 */

/*
@description: The concept map from encounter type value sets to the expected encounter class
*/
define "Encounter Type to Class Map":
  singleton from (
    [ConceptMap] M
      where M.url = 'http://hl7.org/fhir/uv/cql/ConceptMap/encounter-type-to-class-example'
  )

/*
@description: Returns the canonical URL of the source value set of a concept map element
@comment: R4 does not have the `ConceptMap.group.element.valueSet` element, so the source value
set is given using the cross-version extension for the R5 element.
*/
define fluent function sourceValueSet(element FHIR.ConceptMap.Group.Element):
  singleton from (
    element.extension E
      where E.url = 'http://hl7.org/fhir/5.0/StructureDefinition/extension-ConceptMap.group.element.valueSet'
      return (E.value as FHIR.canonical).value
  )

/*
@description: Returns the target codes the concept map gives for the given source value set
*/
define fluent function targets(map FHIR.ConceptMap, source System.ValueSet):
  flatten (
    (map.group) G
      return flatten (
        (G.element) E
          where E.sourceValueSet() = source.id
          return (E.target) T
            return System.Code { code: T.code.value, system: G.target.value, display: T.display.value }
      )
  )

/*
@description: Returns the encounter classes the encounter type to class concept map gives for the given encounter type value set
*/
define fluent function expectedClasses(encounterType System.ValueSet):
  "Encounter Type to Class Map".targets(encounterType)

/*
@description: Returns true if the class of the encounter is a class the concept map gives for the given encounter type value set
*/
define fluent function hasExpectedClass(encounter FHIR.Encounter, encounterType System.ValueSet):
  exists (
    (encounterType.expectedClasses()) C
      where encounter.class ~ C
  )

define "Expected Class of Inpatient Encounters":
  "Encounter Inpatient".expectedClasses()

define "Expected Class of Emergency Department Visits":
  "Emergency Department Visit".expectedClasses()

define "Inpatient Encounter Has Expected Class":
  (singleton from ([Encounter] E where E.id = 'inpatient'))
    .hasExpectedClass("Encounter Inpatient")

define "Emergency Department Visit Has Expected Class":
  (singleton from ([Encounter] E where E.id = 'emergency'))
    .hasExpectedClass("Emergency Department Visit")

/*
 * Code System Supplement: Additional Information (RxNorm Ingredient Strengths)
 */

/*
@description: The code system supplement that provides the ingredient and strength of RxNorm clinical drugs
*/
define "RxNorm Ingredient Strengths":
  singleton from (
    [CodeSystem] C
      where C.url = 'http://hl7.org/fhir/uv/cql/CodeSystem/rxnorm-ingredient-strengths-example'
        and C.supplements = 'http://www.nlm.nih.gov/research/umls/rxnorm'
  )

/*
@description: Returns the ingredient and strength of the given medication, as given by the RxNorm ingredient strengths supplement
@comment: Returns null if the medication does not have an RxNorm code that is defined in the supplement.
*/
define fluent function ingredientStrength(medication System.Concept):
  singleton from (
    ("RxNorm Ingredient Strengths".concept) C
      where exists (
        medication.codes M
          where M.system = 'http://www.nlm.nih.gov/research/umls/rxnorm'
            and M.code = C.code
      )
      return {
        ingredient: FHIRHelpers.ToCode(singleton from (C.property P where P.code = 'ingredient' return P.value as FHIR.Coding)),
        strength: System.Quantity {
          value: singleton from (C.property P where P.code = 'strength' return (P.value as FHIR.decimal).value),
          unit: singleton from (C.property P where P.code = 'strength-unit' return (P.value as FHIR.string).value)
        }
      }
  )

/*
 * Code System Supplement: Configuration (MME Conversion Factors)
 */

/*
@description: The code system supplement that provides the MME conversion factors, as configured by the "MME Conversion Factors" parameter
*/
define "MME Conversion Factor Supplement":
  singleton from (
    [CodeSystem] C
      where C.url = "MME Conversion Factors"
        and C.supplements = 'http://www.nlm.nih.gov/research/umls/rxnorm'
  )

/*
@description: Converts a bound of a dose range to a Decimal, or null for the wildcard (`*`), which indicates the range has no bound
*/
define function ToDoseRangeBound(bound String):
  if bound = '*' then null else ToDecimal(bound)

/*
@description: Returns the conversion factor given by a dose range conversion factor of the form `<low-value>-<high-value>:<conversion-factor>`, if the daily dose is in the range, null otherwise
@comment: A closed interval with a null boundary has no bound, so the wildcard gives a range with no upper (or lower) bound.
*/
define function DoseRangeConversionFactor(value String, dailyDose Decimal):
  if dailyDose in Interval[
      ToDoseRangeBound(Split(Split(value, ':')[0], '-')[0]),
      ToDoseRangeBound(Split(Split(value, ':')[0], '-')[1])
    ]
    then ToDecimal(Split(value, ':')[1])
  else null

/*
@description: Returns the MME conversion factor for the given ingredient and daily dose (in mg/d), as given by the configured conversion factor supplement
@comment: Uses the conversion factor for the ingredient, if the supplement defines one, otherwise the dose range conversion factor for the daily dose. Dose form conversion factors (e.g. for transdermal fentanyl) are not illustrated in this example.
*/
define function MMEConversionFactor(ingredient System.Code, dailyDose Decimal):
  singleton from (
    ("MME Conversion Factor Supplement".concept) C
      where ingredient.system = 'http://www.nlm.nih.gov/research/umls/rxnorm'
        and ingredient.code = C.code
      return Coalesce(
        singleton from (C.property P where P.code = 'conversion-factor' return (P.value as FHIR.decimal).value),
        singleton from (
          (
            C.property P
              where P.code = 'dose-range-conversion-factor'
              return DoseRangeConversionFactor((P.value as FHIR.string).value, dailyDose)
          ) F
            where F is not null
        )
      )
  )

/*
@description: Returns the daily dose of the ingredient of the medication (in mg/d) for the given strength, dose, and number of doses per day
*/
define function DailyDose(strength System.Quantity, dose Decimal, dosesPerDay Decimal):
  if strength.unit = 'mg' then strength.value * dose * dosesPerDay
  else null

/*
@description: Returns the daily Morphine Milligram Equivalent (MME) for the given medication, dose (in units of the dose form, e.g. tablets), and number of doses per day
@comment: The ingredient and strength of the medication are given by the RxNorm ingredient strengths
supplement, and the conversion factor by the configured conversion factor supplement. This is a
simplified example; see the [CDC Opioid MME](https://fhir.org/guides/cdc/opioid-mme-r4/) implementation
guide for a complete MME calculation.
*/
define function DailyMME(medication System.Concept, dose Decimal, dosesPerDay Decimal):
  (medication.ingredientStrength()) S
    return (DailyDose(S.strength, dose, dosesPerDay)) D
      return D * MMEConversionFactor(S.ingredient, D)

/*
@description: Returns the daily MME for the medication request, using the dose and frequency of its first dosage instruction
@comment: Only dosage instructions with a dose quantity (in units of the dose form, e.g. `{tbl}`) and a frequency per day are illustrated in this example.
*/
define fluent function dailyMME(medicationRequest FHIR.MedicationRequest):
  (First(medicationRequest.dosageInstruction)) D
    let repeat: D.timing.repeat
    return
      if repeat.periodUnit = 'd' then
        DailyMME(
          medicationRequest.medication as FHIR.CodeableConcept,
          (FHIRHelpers.ToValue(First(D.doseAndRate).dose) as System.Quantity).value,
          repeat.frequency.value / repeat.period.value
        )
      else null

define "Oxycodone Daily MME":
  (singleton from ([MedicationRequest] R where R.id = 'oxycodone')).dailyMME()

define "Methadone Daily MME":
  (singleton from ([MedicationRequest] R where R.id = 'methadone')).dailyMME()

/*
 * Code System Supplement: Additional Information (Organism Taxonomy)
 */

/*
@description: The code system supplement that provides the genus and species classification of organisms
*/
define "Organism Taxonomy":
  singleton from (
    [CodeSystem] C
      where C.url = 'http://hl7.org/fhir/uv/cql/CodeSystem/organism-taxonomy-example'
        and C.supplements = 'http://snomed.info/sct'
  )

/*
@description: Returns the code of the concept the organism rolls up to for the given taxonomy property (`roll-up-genus` or `roll-up-species`), as given by the organism taxonomy supplement
@comment: Returns null if the organism is not defined in the supplement, or if the property is not
present (e.g. the species of an organism identified only at the genus level).
*/
define fluent function rollUp(organism System.Code, propertyCode String):
  singleton from (
    ("Organism Taxonomy".concept) C
      where organism.system = 'http://snomed.info/sct'
        and organism.code = C.code
      return singleton from (
        C.property P
          where P.code = propertyCode
          return FHIRHelpers.ToCode(P.value as FHIR.Coding)
      )
  )

/*
@description: Returns the genus the organism rolls up to, as given by the organism taxonomy supplement
*/
define fluent function genus(organism System.Code):
  organism.rollUp('roll-up-genus')

/*
@description: Returns the species the organism rolls up to, as given by the organism taxonomy supplement
*/
define fluent function species(organism System.Code):
  organism.rollUp('roll-up-species')

/*
@description: Returns true if the organisms are the same species or, if neither is identified at the species level, the same genus
*/
define fluent function isSameOrganism(organism System.Code, other System.Code):
  organism ~ other
    or organism.species() ~ other.species()
    or (
      organism.species() is null
        and other.species() is null
        and organism.genus() is not null
        and organism.genus() ~ other.genus()
    )

define "Genus of Abiotrophia defectiva":
  "Abiotrophia defectiva".genus()

define "Species of Abiotrophia defectiva":
  "Abiotrophia defectiva".species()

define "Species of Legionnaire's disease":
  "Legionnaire's disease".species()

define "Abiotrophia species Is Same Organism as Abiotrophia":
  "Abiotrophia species".isSameOrganism("Abiotrophia")

define "Abiotrophia defectiva Is Same Organism as Cholera":
  "Abiotrophia defectiva".isSameOrganism("Cholera")
