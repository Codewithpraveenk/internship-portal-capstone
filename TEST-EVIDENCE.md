# Test evidence

| Area | Result |
| --- | --- |
| HTTP regression | 3 tests passed under Node.js 24. Covered listing pagination, application persistence, invalid input, duplicate rejection, health routes, and request-ID headers. |
| Browser regression | Edge verified the 360 px portal, loading and retry, combined search and mode filter, role details, form validation, and successful submission to SQLite. |
| Accessibility | axe-core reported zero violations for the checked WCAG 2.0 and 2.1 A/AA rules on desktop, mobile, and the open dialog. Keyboard checks covered expanding role details, opening and dismissing the form, restoring focus, and focusing confirmation. The 360 px page had no horizontal overflow. |
| Performance | 18.4 KiB (18800 bytes) uncompressed across HTML, CSS, JavaScript, and the first listings response. This passed the 40 KiB budget. First listings rendered in 300 ms in one local desktop run. Hosted and cold-start timings may differ. |
| Security | The production npm audit reported zero known vulnerabilities at test time. Tests verified CSP, MIME-sniffing protection, private logs, rejection of cross-site writes and invalid URLs, and request throttling. |

Run `npm test` to reproduce the HTTP checks and `npm audit --omit=dev` to refresh the production dependency audit.

<img src="mobile-application.png" width="360" alt="Application form on the 360-pixel mobile viewport used for browser verification">
