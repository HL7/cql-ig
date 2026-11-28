{:toc}

{: #capabilities}

This implementation guide defines capability statements to describe the behavior expected of a FHIR service that supports CQL evaluation:
{:.modified-content}

[**CQL Evaluation Service**](CapabilityStatement-cql-evaluation-service.html): A service that supports the evaluation of CQL expressions using the [$cql](OperationDefinition-cql-cql.html) operation, as well as the evaluation of CQL libraries using the [Library/$evaluate](OperationDefinition-cql-library-evaluate.html) operation, together with the ability to read and search the libraries available on the server.
{:.modified-content}

[**CQL Expression Evaluation Service**](CapabilityStatement-cql-expression-evaluation-service.html): A service that supports only the evaluation of CQL expressions using the [$cql](OperationDefinition-cql-cql.html) operation. This is a subset of the CQL Evaluation Service, for services that need to support the evaluation of CQL expressions, but not CQL libraries. Any libraries included by an expression are resolved by canonical URL, either from the server, or using the `artifactEndpointConfiguration` parameter of the operation.
{:.new-content}

[**CQL Cohort Evaluation Service**](CapabilityStatement-cql-cohort-evaluation-service.html): A service that supports the evaluation of cohort definitions (Group resources that use CQL to define membership criteria) using the [Group/$evaluate](OperationDefinition-cql-group-evaluate.html) operation, together with the ability to read the cohort definitions available on the server. See [Cohort Definitions](cohort-definitions.html) for more information.
{:.new-content}

