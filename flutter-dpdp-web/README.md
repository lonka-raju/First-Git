# DPDP Compliance (Flutter web)

Copyright (c) 2027 Lonka. Original application source, consent script, sample pages, and icons in this project are Lonka copyright. See `LICENSE`.

Version-1 web app for Indian small businesses. It covers consent proof, a privacy notice in English and Hindi, delete/correct requests, a breach plan, and a PDF scorecard.

This build is Flutter **web only**. Data stays in the browser. There is no database, email sender, or payment provider.

Open-source packages and Noto fonts keep their own licenses. See `THIRD_PARTY_NOTICES.md` and `assets/fonts/OFL.txt`. Generated cache folders such as `build/` and `.dart_tool/` are not part of the source.

## Run

```bash
flutter run -d chrome
```

Then open the URL Chrome shows.

## Sample clinic

- Owner: `nisha@brightsmiles.clinic`
- Staff: `reception@brightsmiles.clinic`
- Password: `demo1234`

Or sign up with a new business and walk through onboarding.

## What to try

1. Sign up or log in as the sample clinic.
2. Finish onboarding if you created a new account.
3. Add a consent record in the vault, or open `/demo-site.html` and use the real banner.
4. Send a public data request, or log one in the inbox, then close it.
5. Tick the breach checklist.
6. Generate the compliance PDF.

Public pages for the sample clinic:

- `/#/p/bright-smiles-dental/notice`
- `/#/p/bright-smiles-dental/request`

## Test

```bash
flutter test
```

The PR checklist is in `TEST_PLAN.md`.

## Build

```bash
flutter build web
```

The static site is written to `build/web`.
