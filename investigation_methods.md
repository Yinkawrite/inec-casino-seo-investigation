# Methodology notes

This repository contains scripts for collecting selected public technical observations. The scripts are not a substitute for preserving original evidence or documenting the full investigative process.

## Recommended evidence log

For each test, record:

- date and time, including timezone;
- exact input domain or URL;
- tool and version;
- request method and relevant headers;
- HTTP status and redirect `Location` values, where applicable;
- DNS resolver and returned records;
- output filename and a SHA-256 hash of the saved output;
- limitations, including failed requests and differences between browser and command-line results.

## Interpreting common technical signals

| Signal | What it can show | What it cannot show on its own |
|---|---|---|
| Archived URL | The archive captured a URL at a recorded time. | Exact publication time, total number of pages ever published, or simultaneous availability. |
| Certificate Transparency record | A certificate was logged with the listed names and dates. | Domain registration, beneficial ownership or who controlled the website. |
| RDAP/WHOIS record | Registry or registrar information returned at query time. | The identity of a person hidden behind a privacy service, or the actual day-to-day operator. |
| Shared IP address | Domains resolved to the same IP at the time checked. | Common ownership; many sites use shared hosting or CDNs. |
| Shared analytics identifier | Pages may send data to the same analytics property or configuration. | Common ownership or a direct business relationship. |
| HTTP redirect | A server returned a redirect response to another URL. | The identity of the party controlling every domain in the chain or the commercial terms. |
| DNS CNAME | A hostname aliases another DNS name. | The legal relationship between the organisations operating the services. |
| Browser network request | A browser made a request with the observed URL, method and payload. | Who owns the endpoint or how collected data is used, unless corroborated. |

## Responsible publication

Before committing outputs, remove passwords, access tokens, private session identifiers, personal information and any data not necessary to reproduce the technical finding. Keep sensitive raw evidence in secure storage rather than in a public repository.
