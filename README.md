# SGW Cup Auction

A mobile-friendly cricket player auction dashboard for the SGW Cup. Viewers can follow team squads, remaining purses, auction activity and player availability. Authorized administrators can run the auction.

**Website:** [sgw-cup-auction.vercel.app](https://sgw-cup-auction.vercel.app/)

## Tech Stack

| Area | Technology |
| --- | --- |
| Frontend | HTML, CSS and vanilla JavaScript; no frontend framework or build step. |
| Database | Supabase PostgreSQL with Row Level Security (RLS). |
| Live updates | Supabase Realtime for auction changes and Presence for connected browser sessions; periodic polling also refreshes auction state. |
| Authentication | Supabase Auth with Google OAuth and email sign-in links. |
| Local demo | Browser `localStorage`; data stays on the device. |
| Hosting and source | Vercel for static hosting and GitHub for source control. |
| Client library | Supabase JavaScript client v2, loaded from a CDN. |

## Features

- Live auction spotlight, shared sold/unsold announcements, player pool, team squads, purse comparison and activity history.
- Sold and unsold actions, bid validation, undo for the current browser session, and auction reset.
- JSON backup export, local-demo backup import, and printable squad cards.
- Supabase Realtime updates plus polling every 12 seconds. The live connection count represents browser sessions, not unique visitors.
- Public read access and administrator-only writes when Supabase and its policies are configured correctly.
- Local demo mode when Supabase is not configured. Demo changes are stored in the browser and are not shared across devices.

## Auction Rules

- Four teams, each with a captain and nine auction players, for a total of 40 players.
- Each team starts with 200 points; its captain costs 5 points, leaving 195 points for the auction.
- Bids must be whole numbers from 5 to 155 points.
- Teams can have at most nine auction players and must reserve at least 5 points for each remaining slot.
- A team's maximum bid is its remaining purse minus 5 points for each slot left after the current purchase, capped at 155 points. For example, with nine open slots, 40 points must be reserved for the other eight players.

| Team | Captain |
| --- | --- |
| SGW Gladiators | Anshuman |
| SGW Spartans | Sumit da |
| SGW Strikers | Abhishek gp |
| SGW Warriors | Ram |

## Project Files

| File | Purpose |
| --- | --- |
| `index.html` | Page, styling, auction logic and Supabase client integration. |
| `config.js` | Supabase project URL and public publishable or legacy anon key. |
| `setup.sql` | Database tables, initial state, RLS policies and Realtime publication. |
| `ipl-trophy.png` | Header trophy image. |
| `README.md` | Project setup and operating guide. |
| `LICENSE` | MIT license for the project's software and documentation. |

The site is static and has no build step. It loads the Supabase JavaScript client from a CDN, so cloud mode requires an internet connection.

## Run Locally

From the repository root, start a static server:

```bash
python3 -m http.server 8000
```

Open `http://localhost:8000/`. Stop the server with `Ctrl+C`.

For local demo mode, leave both configuration values empty. Anyone using the demo browser can open auction control; demo mode is not secured or synchronized. Do not use demo mode to run the shared auction.

## Configure Supabase

1. Create a Supabase project and open its SQL Editor.
2. In `setup.sql`, replace `YOUR_EMAIL@example.com` with the actual administrator email, then run the script. It creates the initial auction row and enables RLS and Realtime.
3. Ensure the API roles have the following table privileges. RLS policies still decide which rows can be read or updated:

	```sql
	grant select on public.auction_state to anon, authenticated;
	grant update on public.auction_state to authenticated;
	grant select on public.auction_admins to authenticated;
	```

4. In Supabase Authentication URL Configuration, set the site URL to `https://sgw-cup-auction.vercel.app` and allow `https://sgw-cup-auction.vercel.app/` as a redirect URL. Add a local URL separately if testing authentication locally.
5. Set the project base URL and public publishable or legacy anon key in `config.js`:

	```js
	window.SGW_CONFIG = {
	  supabaseUrl: 'https://YOUR_PROJECT_REF.supabase.co',
	  supabaseAnonKey: 'YOUR_PUBLIC_PUBLISHABLE_OR_ANON_KEY'
	};
	```

	Use the base URL, without `/rest/v1`. The key and URL are visible to website visitors. **Never place a service-role key, secret key, OAuth client secret or database password in this file or any frontend code.**

6. Deploy the updated configuration, then open the website and check that it is no longer in demo mode. A connection error indicates that the database, grants, policies or configuration need attention.

`setup.sql` is intended for initial setup. Although its table and insert statements are guarded, the policy and publication statements are not fully repeatable. Check existing policies and Realtime publication membership before rerunning it on an existing project. Do not reset or replace live auction data during setup.

## Administrator Sign-In

The website supports **Google sign-in** and **email sign-in links** through Supabase Auth. Open **Auction control** and choose **Sign in with Google**, or enter an authorized administrator email and request a link. After returning to the site, the control panel should show **Signed in as auction admin**. A signed-in user whose email is not in `auction_admins` remains a viewer. Google sign-in is unavailable in local demo mode.

Supabase's built-in email service is intended for testing and currently permits two authentication emails per hour per project. It also restricts recipients to authorized project-team addresses. For production email delivery, configure custom SMTP in Supabase; do not put SMTP credentials in the repository. See [Supabase SMTP documentation](https://supabase.com/docs/guides/auth/auth-smtp).

### Google Sign-In Setup

Google sign-in uses the existing Supabase database and admin allowlist:

1. Configure a Google OAuth consent screen and web application client in Google Cloud. If the app is in testing mode, add administrator Google accounts as test users.
2. Add `https://sgw-cup-auction.vercel.app` as an authorized JavaScript origin and use the callback URL shown in Supabase's Google provider settings as the authorized redirect URI.
3. Enable Google under Supabase Authentication providers and enter the Google client ID and secret directly in Supabase. Never commit the secret.
4. Keep each administrator's verified email in `auction_admins`, then test Google sign-in, authorization and RLS before relying on it.

See [Supabase Google sign-in documentation](https://supabase.com/docs/guides/auth/social-login/auth-google).

## Deploy to Vercel

Import the GitHub repository into Vercel as a static project. Select **Other** as the framework, use the repository root, and leave the build command empty. Push changes to the connected branch to trigger a deployment, then check the production URL and Supabase redirect configuration.

## Test Before the Auction

Use a separate test project or a dedicated test window before the real auction. Do not reset an active auction. Export a backup before making test changes.

1. Open the production site on two devices. Confirm both show the same auction state and the page works on mobile.
2. Sign in as an authorized admin on one device; leave the second device as a viewer.
3. Select a test player, sell them for a valid bid, and verify the other device updates. Check the squad, purse, slots and activity history. Updates may take up to the polling interval if Realtime is unavailable.
4. Check invalid bids, including bids below 5, above 155 and above the team's affordable maximum. Confirm they do not change the auction.
5. Use undo in the same admin browser session to revert the sale, then undo the player selection to restore the previous spotlight. Verify both devices. Do not use undo while another admin is making changes.
6. Check that unauthenticated and signed-in non-admin users cannot update auction data, including through the Supabase API. Test admin writes and RLS against the actual configured database, not just disabled buttons.
7. Test sign-out, backup export and printable squads. Import is available only in demo mode.

For a quick syntax check:

```bash
node --check config.js
node -e 'const fs=require("fs");for(const m of fs.readFileSync("index.html","utf8").matchAll(/<script(?:\s[^>]*)?>([\s\S]*?)<\/script>/gi))if(m[1])new Function(m[1]);console.log("Inline scripts valid")'
```

## Contributing

Contributions are welcome through GitHub issues and pull requests.

1. Fork the [repository](https://github.com/kishan-patro/sgw-cup-auction) and clone your fork.
2. Create a branch for your change, then make and test the update locally.
3. Push your branch to your fork and open a pull request against `main` in the original repository.
4. Describe the change and how you tested it. For interface changes, include screenshots when useful.

Never include secret keys, passwords, OAuth credentials or production auction data in an issue, pull request or commit. Keep changes focused and preserve the auction rules and security policies.

## License

The project's software and documentation are licensed under the [MIT License](LICENSE).

The supplied `ipl-trophy.png` image is excluded from the MIT License and may be subject to separate copyright and trademark rights. Obtain the necessary permission before reusing it.

## Security and Limitations

- RLS and table grants must be configured and tested in the Supabase project; hiding controls in the browser is not authorization.
- Bid and squad rules are checked in the browser, not independently enforced by the database. An authorized admin using the API can bypass those checks.
- The app writes the complete auction state as a single row. Concurrent administrator changes can overwrite one another; use one active auction administrator at a time.
- Undo history is local to the current browser session. Backups should be exported before significant changes.
- Browser session counts are approximate, can include multiple tabs from one person, and are unavailable without a working Realtime connection.
