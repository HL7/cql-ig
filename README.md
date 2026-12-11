# Using CQL

This repository contains the source for the HL7 FHIR Implementation Guide: Using CQL, published at http://hl7.org/fhir/uv/cql

Continuous Integration Build: http://build.fhir.org/ig/HL7/cql-ig 

This implementation guide is being developed as part of the Canonical Resource Management Infrastructure project:

HL7 Project Confluence Page: https://confluence.hl7.org/display/CDS/CRMI+-+Canonical+Resource+Management+Infrastructure+IG


## Source checks

> **Note:** The `scripts` folder contains Python scripts that facilitate building content in the IG (such as the Library Reference page) and checking the CQL examples in the pages. They are only for editors of the IG, are not run by the IG Publisher, and are not needed to build the IG. Only run them with a full understanding of their contents.

- `python scripts/gen_library_reference.py scripts/reference-config.json --root .` regenerates the Library Reference page (`input/pages/reference.md`) from the CQL libraries; add `--check` to fail if the page is out of date.
- `python scripts/extract_page_cql.py --root . --out temp/page-cql --report` extracts the fenced CQL examples from the pages into libraries (one harness library per page, with stub declarations for illustrative value sets and codes). Copy the libraries from `input/cql` (and `cql-options.json` and the FHIR ModelInfo) into the output folder and validate them with the CQL tooling (for example the vscode-cql extension) to check that the examples compile against the IG's libraries.

The GitHub workflow in `.github/workflows/checks.yml` runs the reference check and the extraction on every push and pull request.
