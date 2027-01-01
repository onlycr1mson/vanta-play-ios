# Vanta Play for iOS

Unofficial YouTube app for iPhone, iOS 17 and up. Liquid Glass needs iOS 26, older versions get a blurred bar.

## Get the IPA
1. Push this folder to the `main` branch of a public GitHub repo.
2. Open the Actions tab and wait for "Build IPA" to finish.
3. Download `VantaPlay.ipa` from the Releases page. `/releases/latest/download/VantaPlay.ipa` on the repo link always gets the newest one.

## Install from Windows
1. Install Sideloadly and plug in the iPhone.
2. Drop in `VantaPlay.ipa`, enter your Apple ID and press Start.
3. On the iPhone, trust your Apple ID in Settings > General > VPN & Device Management.
4. Turn on Settings > Privacy & Security > Developer Mode and restart.

A free Apple ID install lasts 7 days, then it needs a refresh.

## Files
- `App` app start, saved settings, queue and moments, update check
- `UI` glass bar, border, loading screen; `Home` top bar, topics, search; `Player` video controls and mini player; `Settings`
- `Web` one web page per tab, the player page, links
- `Web/Page` the CSS and JS added to YouTube. `player.js` only runs on the player page
- `Assets.xcassets/Icons` icons from [Phosphor](https://phosphoricons.com) (MIT)
- `project.yml` app name, version, bundle ID
