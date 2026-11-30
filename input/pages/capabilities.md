{:toc}

{: #capabilities}

### Capability Statements
{: #capability-statements .new-content}

This implementation guide defines capability statements to describe the behavior expected of a FHIR service that supports CQL evaluation:
{:.modified-content}

[**CQL Evaluation Service**](CapabilityStatement-cql-evaluation-service.html): A service that supports the evaluation of CQL expressions using the [$cql](OperationDefinition-cql-cql.html) operation, as well as the evaluation of CQL libraries using the [Library/$evaluate](OperationDefinition-cql-library-evaluate.html) operation, together with the ability to read and search the libraries available on the server.
{:.modified-content}

[**CQL Expression Evaluation Service**](CapabilityStatement-cql-expression-evaluation-service.html): A service that supports only the evaluation of CQL expressions using the [$cql](OperationDefinition-cql-cql.html) operation. This is a subset of the CQL Evaluation Service, for services that need to support the evaluation of CQL expressions, but not CQL libraries. Any libraries included by an expression are resolved by canonical URL, either from the server, or using the `artifactEndpointConfiguration` parameter of the operation.
{:.new-content}

[**CQL Cohort Evaluation Service**](CapabilityStatement-cql-cohort-evaluation-service.html): A service that supports the evaluation of cohort definitions (Group resources that use CQL to define membership criteria) using the [Group/$evaluate](OperationDefinition-cql-group-evaluate.html) operation, together with the ability to read the cohort definitions available on the server. See [Cohort Definitions](cohort-definitions.html) for more information.
{:.new-content}

These capability statements are requirements statements (`kind` = `requirements`), each of which describes the minimum capabilities of the corresponding kind of service. The following table summarizes the interactions and operations each one includes:
{:.new-content}

|Capability Statement|Resources and Interactions|Operations|
|---|---|---|
|[CQL Evaluation Service](CapabilityStatement-cql-evaluation-service.html)|Library: `read`, `search-type`|[$cql](OperationDefinition-cql-cql.html), [Library/$evaluate](OperationDefinition-cql-library-evaluate.html)|
|[CQL Expression Evaluation Service](CapabilityStatement-cql-expression-evaluation-service.html)|&mdash;|[$cql](OperationDefinition-cql-cql.html)|
|[CQL Cohort Evaluation Service](CapabilityStatement-cql-cohort-evaluation-service.html)|Group: `read`|[Group/$evaluate](OperationDefinition-cql-group-evaluate.html)|
{: .grid .new-content}

The CQL Evaluation Service imports the CQL Expression Evaluation Service, so a service that supports the CQL Evaluation Service also supports the CQL Expression Evaluation Service. The [Parameters](operations.html#parameters) section of the Operations page summarizes the parameters of each operation.
{:.new-content}

A server describes its own capabilities using a CapabilityStatement with a `kind` of `instance`, and can indicate which of these capability statements it supports using the `instantiates` element.
{:.new-content}

### Supported CQL Versions
{: #supported-cql-versions .new-content}

The [CQLCapabilityStatement](StructureDefinition-cql-capabilitystatement.html) profile allows a capability statement to express which versions of CQL the service supports, using the [cqf-supportedCqlVersion]({{site.data.fhir.ver.ext}}/StructureDefinition-cqf-supportedCqlVersion.html) extension on the `rest` element. The extension can repeat, once for each supported version, and its value is a string giving the major and minor version (and optionally the patch version) of a published version of the CQL specification (see [CQL Version](conformance.html#cql-version)).
{:.new-content}

For example, the [Library Evaluation Service Capability Statement Example](CapabilityStatement-cql-evaluation-service-example.html) is an instance capability statement that conforms to the CQLCapabilityStatement profile, instantiates the CQL Evaluation Service capability statement, and indicates support for versions 1.5 and 1.4 of CQL:
{:.new-content}

```xml
<CapabilityStatement xmlns="http://hl7.org/fhir">
  <id value="cql-evaluation-service-example"/>
  <meta>
    <profile value="http://hl7.org/fhir/uv/cql/StructureDefinition/cql-capabilitystatement"/>
  </meta>
  ...
  <kind value="instance"/>
  <instantiates value="http://hl7.org/fhir/uv/cql/CapabilityStatement/cql-evaluation-service"/>
  ...
  <rest>
    <extension url="http://hl7.org/fhir/StructureDefinition/cqf-supportedCqlVersion">
      <valueString value="1.5"/>
    </extension>
    <extension url="http://hl7.org/fhir/StructureDefinition/cqf-supportedCqlVersion">
      <valueString value="1.4"/>
    </extension>
    <mode value="server"/>
    ...
  </rest>
</CapabilityStatement>
```
{:.new-content}

A client can use the supported versions to determine whether a service can evaluate content written using a particular version of CQL, for example, by comparing them with the version given in the media type of the CQL or ELM content of a library (see [Conformance Requirement 4.6](conformance.html#conformance-requirement-4-6)).
{:.new-content}
