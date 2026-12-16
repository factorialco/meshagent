# Factorial's copy of MeshAgent

The official [MeshAgent](https://github.com/Ylianst/MeshAgent) release named in
`.github/factorial/upstream.json`, plus one change: scripts can give a WebRTC connection its STUN
servers (`setStunServers`, in `microscript/ILibDuktape_WebRTC.c`). Without it an agent only offers
its private address, so a browser on another network can never reach it directly.

- `factorial` is the branch we build from. `master` mirrors the official one.
- **The guard** (`factorial-upstream-guard.yml`) fails when anything but the allowed files differs
  from the official release. Every Monday it also fails when a newer official release exists.
- **Move to a newer release:** rebase `factorial` onto its tag, then update `tag` and `commit` in
  `upstream.json`.
- **Go back to the official agent:** nothing to do here. Pin the official release again in
  `factorial-it/remote/agents/manifest.json` of factorialco/factorial.
- **End state:** upstream takes the change (Ylianst/MeshAgent issue 324) and this repository goes away.
