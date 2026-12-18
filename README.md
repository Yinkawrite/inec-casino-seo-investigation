# INEC Casino SEO Investigation: OSINT Scripts

A collection of command-line scripts for examining archived web pages, domain records, certificate history, DNS, website fingerprints and HTTP redirect chains.

The scripts were prepared to document technical methods relevant to the investigation published by the Foundation for Investigative Journalism:

**How Casinos Used Nigeria's Electoral Commission Website to Woo Gamblers**  
https://fij.ng/article/how-casinos-used-nigerias-electoral-commission-website-to-woo-gamblers/

## Scope and limitations

These scripts query publicly accessible services and public-facing websites. They do not attempt to log in, bypass access controls, exploit vulnerabilities or modify remote systems.

The scripts support technical observation. Their output does **not**, by itself, establish:

- who owns or operates a domain, website, affiliate account or tracking service;
- who uploaded content to a website or how it was published;
- that two domains have the same owner because they share an IP address, nameserver, registrar, analytics identifier or hosting provider;
- that a redirect destination is the legal operator of a gambling brand;
- that a certificate issuance proves a domain was newly registered, re-registered or "drop-caught";
- that archived URLs represent pages published simultaneously or the total number of pages that ever existed.

Treat each result as one piece of evidence. Corroborate important findings with independent records and preserve the date, time, request URL, response status and relevant output.

## Repository contents

| Script | Purpose | Important limitation |
|---|---|---|
| `01-archive-enumerate.sh` | Queries the Internet Archive CDX API for archived URLs matching a keyword filter. | Archive coverage is incomplete; URL counts depend on query parameters and filters. |
| `02-cert-history.sh` | Retrieves certificate records indexed by crt.sh. | Certificate dates are not domain-registration dates and do not prove ownership or operation. |
| `03-whois-rdap.sh` | Retrieves current domain RDAP/WHOIS information and looks up resolved IP addresses. | Privacy redaction and registry differences may limit available information; IP allocation is not proof of site ownership. |
| `04-fingerprint.sh` | Fetches raw HTML and, where available, a browser-rendered DOM to identify visible fingerprints. | Shared code or analytics identifiers may indicate shared tooling, but do not establish common ownership. |
| `05-funnel-trace.sh` | Records HTTP redirect responses one hop at a time. | It does not execute JavaScript, preserve browser cookies or reproduce every geo-/session-dependent route. |
| `06-dns-chain.sh` | Displays DNS CNAME, A and AAAA answers. | Shared DNS infrastructure does not establish a corporate or operational relationship. |

## Requirements

- Bash
- `curl`
- `dig` (usually provided by the `dnsutils` or `bind-utils` package)
- `whois` (for the WHOIS portion of script 03)
- Python 3
- Google Chrome or Chromium (optional, for the rendered-DOM portion of script 04)

`jq` is optional and is not required by the scripts.

## Usage

Clone or download the repository, then make the scripts executable:

```bash
chmod +x scripts/*.sh
```

Run a script with a domain or URL:

```bash
./scripts/01-archive-enumerate.sh inecnigeria.org 'casino|slot|instant|france'
./scripts/02-cert-history.sh artofdanube.org
./scripts/03-whois-rdap.sh heroaff.com
./scripts/04-fingerprint.sh https://example.com/
./scripts/05-funnel-trace.sh 'https://example.com/go/' 8
./scripts/06-dns-chain.sh track.example.com
```

Use domains and URLs that you are authorised to investigate. Do not include passwords, private tokens, personal session URLs or other sensitive identifiers in public issue reports or commits.

## Reproducibility notes

- Public web infrastructure changes. Running the same command at a later date may produce different results.
- Redirects may vary by location, browser, cookies, referrer, time or other request properties. A command-line request may not reproduce a browser session.
- The scripts print observations; they do not automatically decide what those observations mean.
- Keep original outputs and record the date/time and environment used. Before publishing raw outputs, review them for personal information, session identifiers and other sensitive data.
- The scripts are reproducible research tools. Do not describe them as the exact commands used during the original investigation unless you have checked them against your original command history or notes.

## False positives and attribution

A technical match is not automatically an ownership match. For example, two unrelated websites may use the same analytics vendor, CDN, registrar, hosting provider or redirect platform. A stronger attribution assessment combines multiple independent signals with documentary evidence and responses from the relevant parties.

## License

MIT. See [LICENSE](LICENSE).
