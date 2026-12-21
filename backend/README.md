# Looks AI face agent

The face agent has two halves.

1. **On the phone, free.** Apple Vision finds the face and maps its landmark dots, draws the
   dot-and-triangle mesh, measures balance and proportions, and reads light, skin redness,
   shine, under-eye darkness and brows from the pixels. Nothing leaves the phone for this.
   Code: `LooksAI-iOS/LooksAI/FaceMap.swift`, `FaceMapViews.swift`.
2. **On this server, a few cents.** When the person says yes, the phone sends a square crop of
   the photo and its findings. The server:
   1. checks the photo with Claude Haiku 5.5: exactly one face, clearly an adult, a real photo,
      and notes what is visible (hair, beard, brows, skin, light),
   2. picks only the changes the findings support and writes the image prompt from `prompts/`,
   3. makes the preview with the image model (the one paid step),
   4. checks with Claude Haiku 5.5 that the preview is still the same person, with nothing
      reshaped and the skin not lightened, and drops it if not,
   5. sends back the preview and the list of changes. It saves nothing.

## The prompt

The words the image model gets are in `prompts/`. Edit them there; `npm start`, `npm test`,
`npm run try` and `npm run deploy` copy them into the code by themselves.

- `glowup-base.md`: the frame. `[CHANGES]` is filled from the lists below, `[WEEKS]` with the plan length.
- `glowup-men.md`, `glowup-women.md`: one line per change, with when it is used. Men or women comes
  from the person's own answer ("Show me tips for"), never from the photo.
- `photo-check.md`: the safety gate and what to look for.
- `identity-check.md`: the after-check.

Set `RETURN_PROMPT=1` to get the finished prompt back in each reply while you tune it.

## Try it on your computer

Needs Node 20 or newer.

```
cd backend
npm install
npm test                      # 10 checks, no keys needed
npm run mock                  # a server on http://localhost:8787 with no keys: the "preview" is your photo sent back
```

With real keys:

```
cp .env.example .env          # then fill in APP_TOKEN, ANTHROPIC_API_KEY, OPENAI_API_KEY
npm run try -- me.jpg                         # men's changes, writes out/preview.jpg and out/result.json
npm run try -- me.jpg --women --hair curly --tan --makeup
npm run try -- me.jpg --height 180 --weight 82 --clean-shave
```

Or call a running server with curl:

```
curl -s http://localhost:8787/v1/glowup \
  -H "Authorization: Bearer $APP_TOKEN" -H "Content-Type: application/json" \
  -d "{\"photo\":\"$(base64 < me.jpg | tr -d '\n')\",\"user\":\"test\",\"device\":{\"faceCount\":1},
       \"profile\":{\"tipsFor\":\"men\",\"age\":25,\"hairType\":\"wavy\"},\"choices\":{\"tan\":true}}" \
  | jq '.preview.image |= .[0:40]'
```

## The API

`POST /v1/glowup` with `Authorization: Bearer <APP_TOKEN>` and a JSON body:

| Field | What it is |
|---|---|
| `photo` | Base64 JPEG, a square crop around the face (the app sends 1024 x 1024). Up to 3 MB. |
| `user` | A random id made on the phone and kept in its Keychain (not a name or email). Used only for the one-preview limit; the server stores a hash of it. |
| `preview` | `false` to get only the photo check and tips (no image, no image cost). |
| `device` | The phone's findings: `faceCount`, `roll`, `yaw`, `pitch`, `skin` (list), `brows`, `browsUneven`. |
| `profile` | `tipsFor` (`men` or `women`), `age`, `hairType` (`straight`, `wavy`, `curly`, `coily`), `heightCm`, `weightKg`, `weeks` (4 to 12, default 8). |
| `choices` | `tan`, `makeup`, `hairColour` (true or false), `beard` (`shape`, `clean` or `keep`). |

Answer: `{ ok: true, seen, tips, preview: { image, mime, model }, changes: [{ id, label }] }`, or
`{ ok: false, code, message }` with a message the app shows as it is. Codes: `under_18`, `no_face`,
`several_faces`, `not_clearly_adult`, `not_a_photo`, `face_not_clear`, `already_used` (they've
had their one preview), `app_daily_cap` (with `retryAfter`), `not_same_person`, `features_changed`, `skin_lightened`,
`not_realistic`, `image_failed`.

`GET /health` answers `{ ok: true }`.

## What it never does

- No scores, ratings, percentiles or comparisons with other people. Tips that use such words, or
  talk about bone structure, nose, jaw, ethnicity or weight, are dropped before they reach the app.
- Under 18: refused before any paid call (from the app's age answer), and the photo check refuses
  any face that isn't clearly an adult.
- Never lightens skin; the tan is optional and at most one shade.
- The leaner face is left out for anyone whose height and weight answers put them under a BMI of 20.
- Keeps eyes, nose, lips, ears and bone structure. Previews that change them are thrown away.
- One preview per person, ever, free and Plus alike. A preview that fails the identity check
  doesn't use it up. Deleting it in the app doesn't give another one.
- Saves nothing: no database, no files, no logs of photos. The counters store a hashed id and a
  number. OpenAI is called with `store: false`.

Note that Anthropic and OpenAI may keep API requests for a limited time under their own data
policies (for abuse checks). If you need zero retention, ask each of them for it and say so in
the app's privacy policy.

## Put it online for free (Cloudflare Workers)

1. Make a free Cloudflare account, then in `backend/`:
   ```
   npx wrangler login
   npx wrangler kv namespace create LIMITS       # paste the id into wrangler.toml and remove the # signs
   npx wrangler secret put APP_TOKEN             # a long random string: openssl rand -hex 24
   npx wrangler secret put ANTHROPIC_API_KEY
   npx wrangler secret put OPENAI_API_KEY
   npm run deploy
   ```
2. Wrangler prints the address, like `https://looks-ai-face-agent.<you>.workers.dev`.
3. In Xcode, open `LooksAI/FaceAgent.swift` and fill in `defaultURL` and `defaultToken`
   (or set `FACE_AGENT_URL` and `FACE_AGENT_TOKEN` in the scheme's environment).

The free Workers plan allows 100,000 requests a day and 10 ms of CPU per request. The agent
spends almost all its time waiting on the AI services, which doesn't count, so it should fit;
if Cloudflare reports "exceeded CPU", the Workers Paid plan is $5 USD a month. The free KV
store allows 1,000 writes a day, which is about 500 previews a day.

Any Node host works too: `npm start` reads `.env` and listens on `PORT` (default 8787).
In the iOS Simulator, use `http://127.0.0.1:8787`.

## What it costs

Prices checked on the providers' pages on Dec 20, 2026; check again before launch.

| Step | Model | Cost per preview |
|---|---|---|
| Face map | Apple Vision on the phone | $0 |
| Photo check | Claude Haiku 5.5 ($0.10 / $0.50 per million tokens) | about $0.001 |
| Preview | OpenAI `gpt-image-2.6-sunburst`, 1024 x 1024, quality `low` | about $0.025 to $0.035 |
| Identity check | Claude Haiku 5.5 | about $0.001 |
| Hosting | Cloudflare Workers free plan | $0 |
| **Total** | | **about $0.03 to $0.04** |

OpenAI's price is $30 per million image output tokens; a low-quality 1024 x 1024 image is about
800 output tokens (about $0.025) plus the input photo. Medium quality is about $0.045 a picture.
The other option is Google's Gemini image model (`IMAGE_PROVIDER=gemini`): `gemini-3.1-flash-image`
is $0.067 at 1K and $0.045 at 512 px on Google's pricing page. A news report from Dec 12 says
Google's newer Nano Banana 2.1 and 3 cost $0.034 at 1K; set `GEMINI_IMAGE_MODEL` to that id if
Google's pricing page confirms it.

Each person gets one preview, once, so the cost is per new person, not per month:

- About $0.03 to $0.04 per person, one time.
- 1,000 new people who all make their preview: about $30 to $40, once.
- People who never make one cost nothing; the face map on the phone is free.
- `MAX_PREVIEWS_PER_DAY` (default 200) caps the whole app at about $6 to $8 a day, whatever happens.

To spend less: keep `OPENAI_IMAGE_QUALITY=low`, and only if you must, set `IDENTITY_CHECK=off`
to save the second check (not advised: it's what stops a preview that no longer looks like the person).

## What you need to set up

- An Anthropic API key (console.anthropic.com), pay as you go.
- An OpenAI API key (platform.openai.com), pay as you go. OpenAI may ask you to verify your
  organisation before its image models work.
- A free Cloudflare account for hosting.
- Before the App Store: a privacy policy that says the photo crop goes to Anthropic and OpenAI for
  the preview, and the matching answers in App Store Connect's privacy section.

Known limits: the shared `APP_TOKEN` is inside the app, so a determined person could find it, and
the one-preview limit follows the phone's Keychain id, so someone who erases their phone or
calls the server by hand could get another. The daily cap protects the bill either way. Apple's
App Attest would close both later.
