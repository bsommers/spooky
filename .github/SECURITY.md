# Security policy

## Reporting a vulnerability

Report security problems privately through GitHub's
[private vulnerability reporting](https://github.com/bsommers/spooky/security/advisories/new)
(Security tab, "Report a vulnerability"). Do not open a public issue,
pull request, or discussion for an unpublished vulnerability.

Include what you can of:

- the affected version or commit,
- the surface involved (CLI, HTTP API, MCP server, web UI, or a filter),
- steps to reproduce, and
- the impact you expect.

## Supported versions

Only the latest commit on the default branch receives fixes.

## Scope

In scope: secret leakage through the confidentiality filter, authentication
bypass on the local HTTP API or MCP server, script injection in the web UI,
and path traversal in ingest or static serving.

Out of scope: problems that need an attacker who already controls the local
machine or its configuration files, and content an LLM provider returns.
