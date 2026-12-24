# Apple Music Rich Presence

Show what you're listening to on Apple Music on your Discord profile.

## Requirements

- macOS
- The Discord desktop app
- Apple's command line tools: `xcode-select --install`

## Install

Clone the repository

```bash
git clone https://github.com/D3ller/discord-am-rich-present.git
cd discord-am-rich-present
```

Build the program

```bash
clang -fobjc-arc -Wall -framework Foundation -framework AppKit am-richpresent/am-richpresent/*.m -o discord-am-richpresent
```

Move it to `/usr/local/bin`

```bash
sudo mkdir -p /usr/local/bin
sudo cp discord-am-richpresent /usr/local/bin/discord-am-richpresent
```

Add it to launchd, so it starts when you log in

```bash
mkdir -p ~/Library/LaunchAgents
cp moe.molly.am-richpresent.plist ~/Library/LaunchAgents/
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/moe.molly.am-richpresent.plist
```

On first launch, macOS asks to let the program control Music: allow it, so it can read what you're playing.

Logs are written to `/tmp/am-richpresent.log`.

## Use your own application (optional)

The program comes with a default Discord application. To use yours, create one on the [Developer Portal](https://discord.com/developers/home).

![Create new application](./assets/new-app.png)

Copy its client ID, save it, then restart the program

```bash
defaults write moe.molly.am-richpresent CLIENT_ID <your_client_id>
launchctl kickstart -k gui/$(id -u)/moe.molly.am-richpresent
```

## Update

Pull the latest changes, build and copy the program again, then restart it

```bash
launchctl kickstart -k gui/$(id -u)/moe.molly.am-richpresent
```

## Uninstall

```bash
launchctl bootout gui/$(id -u)/moe.molly.am-richpresent
rm ~/Library/LaunchAgents/moe.molly.am-richpresent.plist
sudo rm /usr/local/bin/discord-am-richpresent
```

## License

[GPL-3.0-or-later](./LICENSE)
