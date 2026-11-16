# Testing and Verification

## Current automated checks

The GameMaker client runs self-tests when `obj_game` is created. They construct every supported player/team-size combination and check pack definitions and rarity caps, basic attacks, shields, unblockable behavior, bot target priority, and Axle's living-opponent-pet Multistrike scaling. A successful startup writes `BATTLEPETS SELF-TESTS PASSED` to the GameMaker output log.

The pack checks also verify that Epic packs give Bailly and Jack a 10% chance each and Legendary packs give Axle and Porcha & Mercadies a fixed 1.5% chance each per draw. Once ordinary Legendary pets exist, repeated Epic-to-Legendary Trade Ups should preserve the same 1.5% chance for each rare Legendary and distribute the remaining outcomes among ordinary Legendaries.

The TypeScript service has four battle reducer tests. Run:

```powershell
Set-Location server
npm test
npm run build
npm run db:generate
```

Authentication integration tests run when PostgreSQL is available:

The test suite deletes all account data in its target database and refuses to run unless the database name ends in `_test`. Never point it at the development or production database.

```powershell
$env:DATABASE_URL='postgresql://battlepets:local-password@localhost:5432/battlepets_test'
$env:RUN_DATABASE_TESTS='true'
npm run db:deploy
npm test
```

GitHub CI provisions an isolated PostgreSQL 16 service and runs these integration tests automatically for pull requests into `staging` and `main`.

Build the dashboard with:

```powershell
Set-Location admin
npm run build
```

## Local smoke test

1. Copy `.env.example` to the ignored root `.env`, choose a database password, and set `POSTGRES_PORT=5433` if Windows already has PostgreSQL on port 5432. Use that same port in `server/.env`'s `DATABASE_URL`.
2. Start PostgreSQL and Mailpit with `docker compose up -d postgres mailpit`, then run `npm run db:deploy` and `npm run build` in `server/`.
3. Start the server with `npm start` in `server/`. Mailpit displays local-only verification messages at `http://127.0.0.1:8025`.
4. For an installed local test client, copy `tools/battlepets_local_server.ini.example` to `%LOCALAPPDATA%\battlepets\battlepets_local_server.ini`. GameMaker's file sandbox reads this save folder rather than the executable folder. Without that file, the client safely keeps its staging URL.
5. Create single-use invitations only after building the server: `npm run invite:create -- 7 owner` reserves the username `Glitch`; `npm run invite:create -- 7 tester` creates an ordinary test invite. Never publish either code.
6. After the Glitch account is email-verified, run `npm run owner:lookup -- guardian-email@example.com`, copy the emitted UUID into ignored `server/.env` as `OWNER_ACCOUNT_ID`, and restart the server. Trusted developer UUIDs may be added to `DEVELOPER_ACCOUNT_IDS` as a comma-separated list. Only those exact account IDs receive verified badges.
7. Request `http://localhost:3000/health` and confirm an `ok` response.
8. Choose Offline and confirm the profile name is `Guest`, the starting balance is 0 Battle Coins, and there is no verified badge. Change coins, inventory, or setup selections, close the game, reopen Offline, and confirm none of those guest-session changes were saved. Confirm an online login still saves its session normally.
9. Create a new online account and confirm it starts with 0 Battle Coins and no owned Battlepets. Confirm Bot and Local modes show the owned-pet requirement instead of starting or crashing. Add progress to one test account, log into a different account, and confirm neither account inherits the other's coins, pets, or setup selections.
10. Log into verified test accounts once with their email and once with their unique username using different capitalization. Confirm display names cannot be used to log in unless they also match the unique username.
11. Log into an online account, close Battle Pets without logging out, reopen it, and confirm the account restores automatically without asking for the password. Repeat once while the server is temporarily unavailable, then restart the server and reopen the game; confirm the saved session was preserved and restores. Finally choose Log Out and confirm the next launch shows the login screen.
4. Start the dashboard with `npm run dev` in `admin/` and confirm its API indicator becomes green.
5. Run the GameMaker Windows target and confirm its self-test message.
6. On the main menu, click `FULLSCREEN` and confirm true fullscreen mode opens and the button changes to `WINDOWED`; confirm the button is hidden on every other screen, returning to the main menu restores access to it, and the 1600x900 GUI layout remains intact. Repeat the mode toggle with `F11` and `Alt+Enter`.
7. Confirm Windows builds and installed Desktop shortcuts display the white icon with centered gold `BP` lettering at small and large icon sizes.
8. Open Play and confirm Settings appears on the left with a coming-soon label, game modes are centered, and green Trading appears on the right. Verify `S` and clicking Settings show its coming-soon message. Use `T` and a left click to open Trading's dark-green submenu; verify left/right, Enter, and mouse selection for Trade Up and Player Trading, Escape returning to Play, and the separate main-hub Shop remaining available.
9. Open Trading and confirm Trade Up has no M4 label. In Trade Up, verify choosing Basic, Uncommon, or Epic opens the matching collection; left click/Space adds an available copy, right click/R removes one, exactly three chosen copies are required, and confirmation can be cancelled. Confirm a trade consumes only the selected copies, awards one random next-rarity pet on a white result screen, persists after restart, and removes depleted pets from saved lineups. Verify Legendary cannot be selected as a source tier.
10. Log two test accounts into separate clients and open the dark-green Player Trading submenu. Enter the second account's unique username, confirm its client receives a 30-second Accept/Decline prompt, and accept it. Confirm the selection panel transitions upward from the bottom, the mouse wheel scrolls through every owned tradable pet, and either or both clients may offer one non-Exalted pet. Confirm a one-sided gift is allowed, an empty-for-empty trade is blocked, changing an offer clears readiness, and the exchange completes only after both press Trade. Confirm each completion screen shows the received pet or clearly states that no pet was received. Dismiss the result on both clients and immediately start another trade; confirm the previous reward does not reappear. Confirm declining, timeout, cancellation, unknown usernames, self-trades, busy players, and offline players return clear results without changing either inventory.
10. Complete the title, hub, Play, setup, Local roster, collection, shuffle, handoff, pause, result, Shop, Inventory, Trading, and Trade Up flows using the mouse; confirm every visible action can be activated with left click while keyboard controls remain available.
11. Confirm Ghost Axle is restored to at least one owned copy and appears first in choose-pets screens as Exalted with a black-outlined white/light-blue treatment, 150 health, 50-damage InvisiCrunch, and 70-damage Ghostability against any opposing pet. Confirm it never appears in packs, Trade Up rewards, or random bot teams. Before Ghostability, verify hostile damage connects normally; after Ghostability, verify Ghost Axle remains targetable and repeated hostile damage attempts phase through at the configured 70% rate while successful attacks connect at 30%.
12. Confirm Ghost Axle displays a 1,400 Battle Coin value while showing `EXALTED - NOT SELLABLE`. No Exalted Battlepet may be sold, including duplicate copies.
13. Confirm the title and main hub display `Glitch` with a blue checkmark. Naming a local battle player Glitch must not display an account verification badge.
14. Confirm the sharp gold BATTLEPETS logo spans most of the main-menu width without blur or overlap with the profile name, Play control, or Tutorial control.
15. Confirm the installed application and Desktop shortcut show the slightly softened bright-gold BP letters with a complete black outline and a thicker square black frame directly against the outside edge. Check that the multi-resolution icon remains sharp at small, medium, and large Desktop sizes.
12. Populate enough pets to exceed the visible rows, then verify the mouse wheel scrolls Inventory and every choose-pets collection screen while clicks and keyboard focus map to the correct scrolled card.

## Required manual battle matrix

Test team sizes 2, 3, and 4 at participant counts 2 through 8. For each supported mode, verify setup, turn rotation, legal/illegal targets, every pet acting, basic attacks, one-use supers, every specialty effect, knockout, revive, elimination, final result, pass-and-play concealment, and each AI level. Automated state-construction coverage does not replace this hands-on matrix.

## Known coverage gaps

- Pack purchase, save/reload, mouse input, confirmation dialogs, and duplicate-sale flows require manual UI testing.

- No automated client UI/input tests or full 2–8 player gameplay simulations.
- Offline and TypeScript engines do not yet share generated cross-language fixtures.
- Authentication endpoints have PostgreSQL integration coverage, but the Windows account screens still require packaged-build testing. No admin CRUD, lobby, reconnect, economy, moderation, or end-to-end online battle tests exist yet.
- No production load, penetration, accessibility, deletion/retention, consent, payment, or voice testing.

Record the command, date, environment, result, and relevant log whenever a milestone is marked verified in `PROGRESS.md`.
- Sign into a brand-new account and confirm the Starter Battlepet Pack awards exactly one of Rocko, Sid, or Goldy, then the next reward screen adds exactly 20 Battle Coins. Restart and confirm neither reward can be claimed again.
- Confirm an account with one owned Battlepet can start a one-pet Bot or Local battle, while larger team sizes still require enough different pets.
