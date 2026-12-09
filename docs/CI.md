# LawLink — CI/CD and quality gates

Every push to `main` and every pull request runs [`.github/workflows/ci.yml`](../.github/workflows/ci.yml). A PR can only be merged when all four jobs are green.

| Job (required check) | What it proves | Run the same thing locally |
|---|---|---|
| `flutter` | Dependencies match `pubspec.lock`; code is formatted; no analyzer errors or warnings; all tests pass. Coverage summary is shown in the run. | `flutter pub get --enforce-lockfile && dart format --output=none --set-exit-if-changed lib test && flutter analyze --no-fatal-infos --fatal-warnings && flutter test --coverage` |
| `database` | Every migration applies cleanly to a fresh database; RLS/RPC pgTAP tests pass; no errors in SQL functions. | `supabase start && supabase test db && supabase db lint --level error` |
| `edge-functions` | `supabase/functions` type-checks, lints and passes its unit tests. | `cd supabase/functions && deno check --config notify/deno.json notify/index.ts && deno lint --config notify/deno.json notify _shared && deno test --allow-env=ALLOWED_ORIGINS --config notify/deno.json _shared` |
| `web-build` | The release web build succeeds through the same script Netlify uses. | `USE_SYSTEM_FLUTTER=1 SUPABASE_URL=https://x.supabase.co SUPABASE_PUBLISHABLE_KEY=x bash scripts/netlify_build.sh` |

**No secrets in CI.** The web build uses placeholder values: the app only needs non-empty config to compile, and CI never contacts a real backend. The database job uses a throwaway local Supabase stack. The only optional secret is `CODECOV_TOKEN`, used to publish coverage on codecov.io.

**Analyzer infos** (style hints) are allowed. Warnings and errors fail the build.

**Pin Flutter.** Set `FLUTTER_VERSION` at the top of `ci.yml` to the version from `flutter --version` on your machine (for example `3.38.3`). Set Netlify's `FLUTTER_VERSION` environment variable to the same value. This keeps formatting, analysis, `pubspec.lock` and builds identical locally, in CI and on Netlify. When you upgrade Flutter, upgrade all three together.

**Dependabot** opens weekly PRs (Mondays, Asia/Karachi). Minor and patch updates are grouped; major updates come one per PR. CI checks each one like any other PR.

---

## Branch protection on `main` (GitHub ruleset)

Do this **after the first CI run has finished**, because GitHub only offers check names it has already seen.

> Rulesets on a **private** repository require GitHub Pro, Team or Enterprise. On the Free plan they work on **public** repositories.

1. Open the repository on GitHub → **Settings** → **Rules** → **Rulesets** → **New ruleset** → **New branch ruleset**.
2. **Ruleset name:** `Protect main`. **Enforcement status:** `Active`.
3. **Bypass list:** leave empty for strict protection. If you work alone and want an emergency override, add **Repository admin**, then choose **For pull requests only**.
4. **Target branches** → **Add target** → **Include default branch** (`main`).
5. Under **Branch rules**, tick:
   - **Restrict deletions**
   - **Require linear history** (keeps history clean with squash merges)
   - **Require a pull request before merging**:
     - **Required approvals:** `0` if you are the only developer. GitHub doesn't let you approve your own PR, so `1` would block you. Raise it when collaborators join.
     - Tick **Dismiss stale pull request approvals when new commits are pushed** and **Require conversation resolution before merging**.
   - **Require status checks to pass**:
     - Tick **Require branches to be up to date before merging**.
     - **Add checks**, type and select each of: `flutter`, `database`, `edge-functions`, `web-build` (source: GitHub Actions).
     - Optional, after step 2 of the Netlify section: also add the Netlify deploy-preview check (named like `netlify/<site-name>/deploy-preview`).
   - **Block force pushes**
6. Click **Create**.

Recommended repository settings:

- **Settings → General → Pull Requests:** allow **squash merging** only, and tick **Automatically delete head branches**.
- **Settings → Advanced Security** (named **Code security** on some accounts): turn on **Dependabot alerts**, **Dependabot security updates**, **Secret scanning** and **Push protection**.

From now on, work on a branch:

```bash
git switch -c feat/phase-5-routes
# …commit…
git push -u origin feat/phase-5-routes
# open a PR on GitHub → CI + deploy preview run → squash-merge when green
```

---

## Netlify deploy previews

Each PR gets its own preview URL (`https://deploy-preview-<PR number>--<site-name>.netlify.app`). Netlify posts it on the PR as a check.

1. **Link the repo:** Netlify → your site → **Site configuration** → **Build & deploy** → **Continuous deployment**.
   - **Repository** must show your GitHub repo.
   - If it doesn't, use **Link repository** and allow the **Netlify GitHub App** access to the repo. The app is what posts PR checks and comments.
2. **Branches and deploy contexts** → **Configure**:
   - **Production branch:** `main`
   - **Deploy Previews:** *Any pull request against your production branch / branch deploy branches*
   - **Branch deploys:** *Deploy only the production branch*
   - Save.
3. **Environment variables** (Site configuration → **Environment variables**):
   - Make sure `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `FCM_VAPID_KEY` and `FLUTTER_VERSION` are available to the **Deploy Previews** context, not only Production. Edit each variable → **Scopes / deploy contexts** → include *Deploy Previews*.
   - Until the Phase 6 staging project exists, previews use the **production** Supabase project. Test with test accounts only.
4. **Supabase Auth:** Dashboard → **Authentication** → **URL Configuration** → **Redirect URLs** → add `https://deploy-preview-*--<site-name>.netlify.app/**`. Sign-up confirmation and password-reset links then work from previews.
5. **Edge function CORS:** the `notify` function now accepts `*` in `ALLOWED_ORIGINS` for one hostname label. Add the preview pattern to the existing secret, keeping your current origins, then redeploy:

   ```bash
   # supabase/functions/.env  (local file, never committed)
   ALLOWED_ORIGINS=http://localhost:3000,https://<site-name>.netlify.app,https://deploy-preview-*--<site-name>.netlify.app

   supabase secrets set --env-file supabase/functions/.env
   supabase functions deploy notify
   ```

6. **Optional:** add the Netlify deploy-preview check to the ruleset (step 5 of the branch protection section).

**Build minutes:** each preview is a full Flutter web build (about 3–6 minutes), counted against your Netlify build-minute allowance. Pushing to an open PR rebuilds its preview. In Netlify you can cancel stale builds, or **Stop builds** for a while.
