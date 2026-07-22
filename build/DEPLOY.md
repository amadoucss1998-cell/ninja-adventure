# Ninja Strike — live deployment

- **Play URL:** https://twilit-wagon-284.higgsfield.gg/
- **Host:** Higgsfield games platform (deployed 2026-07-22)
- **game_id:** `ba91bd6f-451d-40a6-9051-0487e29079d1`
- **Source zip:** `build/ninja-strike-v2.zip` (current live build; v1 kept for history) (index.html + logic.js stub + game.js + style.css + vendored phaser.min.js 3.90.0)

To update the live game: rebuild the zip with the same root layout, upload it
via the Higgsfield media upload flow, and call `deploy_game` passing back the
`game_id` above — the game updates in place and keeps its URL. Never deploy
without the game_id or a second, separate game will be created.

Note: the game source of truth lives in the express-js-on-vercel repo under
`public/ninja-game/` (same branch name); `build/ninja-strike.zip` here is a
packaged artifact of it (with Phaser vendored instead of CDN-loaded).
