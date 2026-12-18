# INEC Casino SEO Investigation

This repository contains Bash scripts developed to support an investigation into casino and gambling content hosted on Nigeria's Independent National Electoral Commission (INEC) website.

The scripts help collect and examine publicly available information about archived URLs, domain history, DNS records, website infrastructure, redirects and web technologies.

## Requirements

- Linux or WSL (Windows Subsystem for Linux)
- Bash
- curl
- jq
- dig
- whois
- openssl

Some scripts may require additional tools, such as Google Chrome or Chromium.

## Scripts

| Script | Purpose |
|---|---|
| `01-archive-enumerate.sh` | Enumerates archived URLs using the Internet Archive CDX API. |
| `02-cert-history.sh` | Checks certificate transparency records. |
| `03-whois-rdap.sh` | Retrieves domain registration and RDAP information. |
| `04-fingerprint.sh` | Examines website HTML, rendered DOM and common technology indicators. |
| `05-funnel-trace.sh` | Traces HTTP redirects. |
| `06-dns-chain.sh` | Examines DNS records and CNAME chains. |

## Usage

Make the scripts executable:

```bash
chmod +x *.sh
```

Run the scripts individually:

```bash
./01-archive-enumerate.sh example.com 'casino|slot|bet'
./02-cert-history.sh example.com
./03-whois-rdap.sh example.com
./04-fingerprint.sh https://example.com/
./05-funnel-trace.sh 'https://example.com/go/' 8
./06-dns-chain.sh track.example.com
```

Replace the example domains and URLs with the targets you are authorised to investigate.

## Methodology

See [investigation_methods.md](investigation_methods.md) for further information about the collection methods and limitations.

## Limitations

These scripts collect publicly accessible technical information. Their output should not be treated as conclusive proof of website ownership, control, attribution or unauthorised access.

Shared hosting, IP addresses, analytics identifiers, DNS records and redirect infrastructure may indicate technical relationships but do not independently establish common ownership.

## Evidence handling

Preserve original evidence securely, record collection dates and retain relevant logs.

Do not upload passwords, cookies, private session identifiers, personal information or other sensitive investigative material to this public repository.

## Licence

See the [LICENSE](LICENSE) file.
