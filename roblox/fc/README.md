# FC Fifa on Roblox (the full 11 v 11 game)

The website's own code, translated to Luau. Open `../copy-paste/FCFifa-Faces.rbxlx` in Roblox Studio and press Play.

- `game/`: made from `../../src` by `node ../port/build.mjs <folder with acorn and js2luau.mjs> fc/game`. Don't edit by hand.
- `client/`: stadium and players (`View`), menus and match display (`Gui`), keys and the frame loop (`Main`). Sound ids go in `SOUNDS` in `Main`.
- `server/`: `Save` keeps each player's club, cards, tokens and tournaments; `Save` also hands over Robux purchases; `Online` opens rooms and passes messages between two players.
- `client/Online`: takes the place of PeerJS for "Play a friend" and "Head to Head". Both players must be in the same Roblox server. To try it alone in Studio: Test, Clients and Servers, 2 players.
- `../fc.project.json`: the Rojo project.
- `../port/fakeroblox.luau` and `fakerun.py`: run the whole project outside Studio, using Roblox's public API list.
- `shared/Products`: the Robux items. The shop is switched off for now, and the Ballon d'Or draft is shown as "Not open yet"; set `ON = true` there and build again to bring both back. Put your Developer Product ids there. The shop screen is `../port/robux-shop.js`.
- First Person mode: rules, camera and aiming in `../port/first-person.js`; mouse, touch and the ball arrow in `client/FirstPerson`.
- Tokens, shards, cards and ranks are kept by `server/Bank`, which runs the game's own card code. `client/Bank` only asks. The places in the game that ask it are listed under `BANK` in `../port/build.mjs`; the checks are in `../port/bank-draft.js` and `../port/bank-club.js`.
- A trophy's prize needs 5 matches you played yourself since the last one. Match results can't be checked, only their time and amounts, because matches run in the player's game.
- Secret codes: the box at the bottom of the Draft page. `../port/codes.js` is the screen and the rewards; `server/Bank` checks the code (one try a second). The scrambled codes are in `server/Codes`, made by the build from `../../src/modes/draft.js`, so they never reach a player's game. Codes work every time, for anyone who knows them.
- Player pictures: Roblox only shows images uploaded to it, so the website's pictures in `public/cards` can't be used. `client/Face` draws each player from his skin, hair, beard and extras in `../../src/data/player-looks.js`.
