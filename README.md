# Apple Music Rich Present

Sync your Apple Music music on your Discord profile.

## How to use ?

You need to create an **App** on [Developper portal](https://discord.com/developers/home)

![Create new application](./assets/new-app.png)

Once your app has been created copy the Client id and run

```applescript
defaults write moe.molly.am-richpresent CLIENT_ID <your_client_id>
```

On first launch, macOS asks to let the program control Music: allow it. The program can now read your music. 

## Build & Install

Build the program

```bash
clang -fobjc-arc -Wall -framework Foundation -framework AppKit am-richpresent/am-richpresent/*.m -o discord-am-richpresent
```

Move to /usr/local/bin
```bash
sudo cp discord-am-richpresent /usr/local/bin/discord-am-richpresent
```

Add to launchd
```bash
cp moe.molly.am-richpresent.plist ~/Library/LaunchAgents/
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/moe.molly.am-richpresent.plist
```

## Update

Build and copy the program again, then restart the agent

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