This implementation guide includes the model information for the base FHIR specification, [FHIR-ModelInfo](Library-FHIR-ModelInfo.html). The following table lists the available classes for each FHIR resource type, and the primary code path established for each class:

|Class/Resource Type|Primary Code Path|
|---|---|
|[Account]({{site.data.fhir.path}}account.html)|type|
|[ActivityDefinition]({{site.data.fhir.path}}activitydefinition.html)|topic|
|[AdverseEvent]({{site.data.fhir.path}}adverseevent.html)|event|
|[AllergyIntolerance]({{site.data.fhir.path}}allergyintolerance.html)|code|
|[Appointment]({{site.data.fhir.path}}appointment.html)|serviceType|
|[Basic]({{site.data.fhir.path}}basic.html)|code|
|[BodyStructure]({{site.data.fhir.path}}bodystructure.html)|location|
|[CarePlan]({{site.data.fhir.path}}careplan.html)|category|
|[CareTeam]({{site.data.fhir.path}}careteam.html)|category|
|[ChargeItemDefinition]({{site.data.fhir.path}}chargeitemdefinition.html)|code|
|[Claim]({{site.data.fhir.path}}claim.html)|type|
|[ClaimResponse]({{site.data.fhir.path}}claimresponse.html)|type|
|[ClinicalImpression]({{site.data.fhir.path}}clinicalimpression.html)|code|
|[Communication]({{site.data.fhir.path}}communication.html)|category|
|[CommunicationRequest]({{site.data.fhir.path}}communicationrequest.html)|category|
|[Composition]({{site.data.fhir.path}}composition.html)|type|
|[Condition]({{site.data.fhir.path}}condition.html)|code|
|[Consent]({{site.data.fhir.path}}consent.html)|category|
|[Coverage]({{site.data.fhir.path}}coverage.html)|type|
|[DetectedIssue]({{site.data.fhir.path}}detectedissue.html)|code|
|[Device]({{site.data.fhir.path}}device.html)|type|
|[DeviceMetric]({{site.data.fhir.path}}devicemetric.html)|type|
|[DeviceRequest]({{site.data.fhir.path}}devicerequest.html)|code|
|[DeviceUseStatement]({{site.data.fhir.path}}deviceusestatement.html)|device.code|
|[DiagnosticReport]({{site.data.fhir.path}}diagnosticreport.html)|code|
|[Encounter]({{site.data.fhir.path}}encounter.html)|type|
|[EpisodeOfCare]({{site.data.fhir.path}}episodeofcare.html)|type|
|[ExplanationOfBenefit]({{site.data.fhir.path}}explanationofbenefit.html)|type|
|[FamilyMemberHistory]({{site.data.fhir.path}}familymemberhistory.html)|code|
|[Flag]({{site.data.fhir.path}}flag.html)|code|
|[Goal]({{site.data.fhir.path}}goal.html)|category|
|[GuidanceResponse]({{site.data.fhir.path}}guidanceresponse.html)|module|
|[HealthcareService]({{site.data.fhir.path}}healthcareservice.html)|type|
|[ImagingStudy]({{site.data.fhir.path}}imagingstudy.html)|code|
|[Immunization]({{site.data.fhir.path}}immunization.html)|vaccineCode|
|[ImmunizationEvaluation]({{site.data.fhir.path}}immunizationevaluation.html)|vaccineCode|
|[ImmunizationRecommendation]({{site.data.fhir.path}}immunizationrecommendation.html)|vaccineCode|
|[Library]({{site.data.fhir.path}}library.html)|topic|
|[Location]({{site.data.fhir.path}}location.html)|type|
|[Measure]({{site.data.fhir.path}}measure.html)|topic|
|[MeasureReport]({{site.data.fhir.path}}measurereport.html)|measure.topic|
|[Medication]({{site.data.fhir.path}}medication.html)|code|
|[MedicationAdministration]({{site.data.fhir.path}}medicationadministration.html)|medication|
|[MedicationDispense]({{site.data.fhir.path}}medicationdispense.html)|medication|
|[MedicationRequest]({{site.data.fhir.path}}medicationrequest.html)|medication|
|[MedicationStatement]({{site.data.fhir.path}}medicationstatement.html)|medication|
|[MessageDefinition]({{site.data.fhir.path}}messagedefinition.html)|event|
|[NutritionOrder]({{site.data.fhir.path}}nutritionorder.html)|event|
|[Observation]({{site.data.fhir.path}}observation.html)|code|
|[OperationOutcome]({{site.data.fhir.path}}operationoutcome.html)|issue.code|
|[Organization]({{site.data.fhir.path}}organization.html)|N/A|
|[Patient]({{site.data.fhir.path}}patient.html)|N/A|
|[Practitioner]({{site.data.fhir.path}}practitioner.html)|code|
|[PractitionerRole]({{site.data.fhir.path}}practitionerrole.html)|code|
|[Procedure]({{site.data.fhir.path}}procedure.html)|code|
|[Questionnaire]({{site.data.fhir.path}}questionnaire.html)|name|
|[QuestionnaireResponse]({{site.data.fhir.path}}questionnaireresponse.html)|name|
|[RelatedPerson]({{site.data.fhir.path}}relatedperson.html)|relationship|
|[RiskAssessment]({{site.data.fhir.path}}riskassessment.html)|code|
|[SearchParameter]({{site.data.fhir.path}}searchparameter.html)|target|
|[ServiceRequest]({{site.data.fhir.path}}servicerequest.html)|type|
|[Specimen]({{site.data.fhir.path}}specimen.html)|type|
|[Substance]({{site.data.fhir.path}}substance.html)|code|
|[SupplyDelivery]({{site.data.fhir.path}}supplydelivery.html)|type|
|[SupplyRequest]({{site.data.fhir.path}}supplyrequest.html)|category|
|[Task]({{site.data.fhir.path}}task.html)|code|
{: .grid}


For previous versions of FHIR ModelInfo, refer to the [FHIR ModelInfo](https://github.com/cqframework/clinical_quality_language/wiki/FHIRModelInfo) CQFramework wiki page.