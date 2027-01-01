# PR test plan

Run the automated suite from the project root:

```bash
flutter test
```

## Automated coverage

- Model helpers: slugify, English/Hindi notice fill, published notice version, breach plan, JSON round trip
- Store: sample clinic seed, signup checks, login, staff rights, vault CSV, 30-day requests, notice versions, breach/incident, demo reset, persistence, widget snippet
- UI: landing page, pricing, login failure, sample clinic login, signup to onboarding, signed-out dashboard redirect
- Public pages: Hindi notice toggle, request reference number, consent withdrawal, unknown clinic
- Dashboard: vault search, inbox records, score 90 / 100
- PDF: sample clinic scorecard starts with `%PDF`

## Manual checks before merge

1. `flutter run -d chrome`
2. Log in as `nisha@brightsmiles.clinic` / `demo1234`
3. Open `/demo-site.html`, accept or withdraw consent, then refresh the vault
4. Send a public delete request and close it from the inbox
5. Tick the breach checklist and generate the PDF
6. Sign up as a new business and finish onboarding
7. Confirm `build/` and `.dart_tool/` are not committed
