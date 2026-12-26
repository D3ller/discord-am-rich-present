# Apple Music Rich Presence

Show what you're listening to on Apple Music on your Discord profile.

![Preview](./assets/preview.png)

## Requirements

- macOS
- The Discord desktop app
- [Homebrew](https://brew.sh)

## Install

```bash
brew trust --tap d3ller/tap
brew install d3ller/tap/discord-am-richpresent
brew services start discord-am-richpresent
```

The program now starts when you log in. On first launch, macOS asks to let it control Music: allow it, so it can read what you're playing.

Logs are written to `$(brew --prefix)/var/log/discord-am-richpresent.log`.

## Use your own application (optional)

The program comes with a default Discord application. To use yours, create one on the [Developer Portal](https://discord.com/developers/home).

![Create new application](./assets/new-app.png)

Copy its client ID, save it, then restart the program

```bash
defaults write moe.molly.am-richpresent CLIENT_ID <your_client_id>
brew services restart discord-am-richpresent
```

## Disable the button (optional)

To hide the GitHub button, run:

```bash
defaults write moe.molly.am-richpresent buttonEnabled -bool NO
brew services restart discord-am-richpresent
```

## Update

```bash
brew update && brew upgrade discord-am-richpresent
brew services restart discord-am-richpresent
```

## Uninstall

```bash
brew services stop discord-am-richpresent
brew uninstall discord-am-richpresent
```

## Build from source

You need Apple's command line tools: `xcode-select --install`.

```bash
git clone https://github.com/D3ller/discord-am-rich-present.git
cd discord-am-rich-present
clang -fobjc-arc -Wall -framework Foundation -framework AppKit am-richpresent/am-richpresent/*.m -o discord-am-richpresent
./discord-am-richpresent
```

To start it at login without Homebrew, copy it to `/usr/local/bin` and load the launch agent

```bash
sudo mkdir -p /usr/local/bin
sudo cp discord-am-richpresent /usr/local/bin/discord-am-richpresent
mkdir -p ~/Library/LaunchAgents
cp moe.molly.am-richpresent.plist ~/Library/LaunchAgents/
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/moe.molly.am-richpresent.plist
```

This agent writes its logs to `/tmp/am-richpresent.log`. To remove it:

```bash
launchctl bootout gui/$(id -u)/moe.molly.am-richpresent
rm ~/Library/LaunchAgents/moe.molly.am-richpresent.plist
sudo rm /usr/local/bin/discord-am-richpresent
```

## License

[GPL-3.0-or-later](./LICENSE)