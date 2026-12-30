# Factorial's copy of MeshAgent

The official [MeshAgent](https://github.com/Ylianst/MeshAgent) release named in
`.github/factorial/upstream.json`, plus one feature: scripts can give a WebRTC connection its STUN
servers (`setStunServers`, in `microscript/ILibDuktape_WebRTC.c`). Without it an agent only offers
its private address, so a browser on another network can never reach it directly. Using STUN also
needed fixes in `microstack/`: use the IPv4 address of a STUN server whose name also has an IPv6
one (the request was silently dropped), ask again for each connection (the first answer was kept until
the agent restarted), forget a pending query when its connection closes or the module goes away (it used freed memory), and
use a certificate browsers accept (Chrome rejects the agent's root certificate, so WebRTC never
connected on Linux and macOS, not even on one network).

- `main` is the official release plus our patch, and the branch we build from. It is protected: changes go
  through a pull request with the guard and the builds green. `master` is only a copy of the official one.
- **The guard** (`factorial-upstream-guard.yml`) fails when anything but the allowed files differs
  from the official release. Every Monday it also fails when a newer official release exists.
- **Move to a newer release:** in a branch, merge its tag and update `tag` and `commit` in
  `upstream.json`. Merge that pull request with a merge commit, never squash (allow merge commits in the
  repository settings for it; they are off): the guard checks that `main`
  is built on the official tag.
- **Go back to the official agent:** nothing to do here. Pin the official release again in
  `factorial-it/remote/agents/manifest.json` of factorialco/factorial.
- **End state:** upstream takes the change (Ylianst/MeshAgent issue 324) and this repository goes away.
