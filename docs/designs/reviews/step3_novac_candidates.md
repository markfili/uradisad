# Step 3, stage 2: budget and procurement candidates (`novac` batch)

*   **Researched:** 2026-11-26, by the worker session. Links were checked with curl and the data.gov.hr CKAN API.
*   **Status:** drafts for the `novac` batch. Not yet reviewed by the curator.

## Findings

1.  **EOJN RH.**
    *   **Page:** https://eojn.hr/ returns 200.
    *   **Data:** OCDS contract download as JSON, XLSX or CSV, at https://eojn.nn.hr/SPIN/application/ipn/Oglasnik/PreuzimanjeUgovoraOCD.aspx. It is registered at data.open-contracting.org/en/publication/80, last retrieved in March 2025.
    *   **Not verified:** who to put in `by`. Narodne novine operates the portal; the Ministry of Economy runs the procurement system.
2.  **State budget (MFIN).**
    *   **Page:** https://mfin.gov.hr/proracun-86/86 returns 200.
    *   **Data:** mostly PDF and XLSX, no API.
    *   **Payment summaries:** XLSX files on https://mfin.gov.hr/istaknute-teme/drzavna-riznica/transparentnost-3642/3642.
3.  **Court registry.**
    *   **Page:** https://sudreg.pravosudje.hr/ returns 200.
    *   **Data:** a REST API at https://sudreg-data.gov.hr/ that returns JSON.
    *   **Access:** free registration for OAuth credentials. The rate limit is about 6 requests per minute, according to a third-party README.
4.  **City of Zagreb budget.**
    *   **Page:** https://www.zagreb.hr/proracun/113894 returns 200. The older address zagreb.hr/proracun-grada-zagreba/ returns 404.
    *   **Data:** CSV and XLSX on data.gov.hr, in the datasets `proracun-grada-zagreba-2026` and `proracun` (2022–2025).
5.  **Extra: treasury payments search.**
    *   **Page:** https://www.drzavna-riznica.hr/trosenje_sredstava_DP/ returns 200.
    *   **Data:** a search page only. An export option could not be confirmed.
    *   **Ranking:** rated above the MFIN budget page for the `watch` use.
6.  **ZG LegalBot.** sggz.augument.hr still does not respond.

## Draft entries

```yaml
- id: eojn
  title: EOJN RH – Elektronički oglasnik javne nabave
  url: https://eojn.hr/
  by: {name: Ministarstvo gospodarstva, url: https://mingo.gov.hr/}
  description: "Službeni portal javne nabave: pretražuješ natječaje, odluke i sklopljene ugovore te preuzimaš podatke o ugovorima."
  kind: data
  region: croatia
  domains: [novac, vlast]
  ways: [watch, inform]
- id: drzavni-proracun
  title: Državni proračun – Ministarstvo financija
  url: https://mfin.gov.hr/proracun-86/86
  by: {name: Ministarstvo financija, url: https://mfin.gov.hr/}
  description: "Državni proračun, njegove izmjene i izvještaji o izvršenju na jednom mjestu, za praćenje kako država planira i troši novac."
  kind: reading
  region: croatia
  domains: [novac, vlast]
  ways: [inform, learn]
- id: sudski-registar
  title: Sudski registar
  url: https://sudreg.pravosudje.hr/
  by: {name: Ministarstvo pravosuđa, uprave i digitalne transformacije, url: https://mpudt.gov.hr/}
  description: "Javni registar trgovačkih društava: provjeravaš osnivače, zastupnike i promjene u tvrtkama, uz otvoreni API za podatke."
  kind: data
  region: croatia
  domains: [novac]
  ways: [watch, build]
- id: proracun-zagreb
  title: Proračun Grada Zagreba
  url: https://www.zagreb.hr/proracun/113894
  by: {name: Grad Zagreb, url: https://www.zagreb.hr/}
  description: "Proračun Grada Zagreba s vodičima za građane i izvještajima o izvršenju, uz tablice za preuzimanje na portalu otvorenih podataka."
  kind: data
  region: zagreb
  domains: [novac, vlast]
  ways: [inform, watch]
- id: isplate-drzavnog-proracuna   # extra
  title: Isplate iz državnog proračuna
  url: https://www.drzavna-riznica.hr/trosenje_sredstava_DP/
  by: {name: Ministarstvo financija, url: https://mfin.gov.hr/}
  description: "Pretraga isplata iz državnog proračuna po primatelju i proračunskom korisniku, za praćenje komu država plaća i koliko."
  kind: tool
  region: croatia
  domains: [novac, vlast]
  ways: [watch]
```
