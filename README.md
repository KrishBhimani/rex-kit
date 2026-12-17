# rex-kit: Rex server + iPhone pairing for a Linux workspace

```sh
git clone <this repo> ~/rex-kit && cd ~/rex-kit
./setup.sh                 # install/upgrade Rex, start the server
./pair-iphone.sh open      # shows a QR code (valid 5 min); scan it with the iPhone camera
./pair-iphone.sh status    # check the 6-digit code matches the phone
./pair-iphone.sh confirm   # only if pairing doesn't finish on its own
```

Each workspace is its own Rex server, so each one is paired once and shows up as a separate server in the iOS app.
After a workspace restart, run `./setup.sh` again (it's quick), or just `rex server start`, to bring the server back.
Pairing and sessions' saved state live in `~/.local/state/rex`, so they survive as long as the home directory does.

Tip: add `~/rex-kit/setup.sh` to the workspace's startup script so the server comes back up automatically.
