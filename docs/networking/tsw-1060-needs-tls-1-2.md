# The TSW-1060 needs TLS 1.2, and its firmware cannot fix that

Recorded 2026-12-20.

The Crestron TSW-1060 wall panel at `192.168.4.187` cannot connect to `hass.ehlke.net` when Caddy
accepts only TLS 1.3. Its browser engine cannot negotiate TLS 1.3, and no firmware newer than the
one it runs is available. Caddy has to keep accepting TLS 1.2 for as long as this panel is in
service.

## What happened

Caddy was changed to accept TLS 1.3 only. From then on the panel could not load Home Assistant,
and the panel's syslog showed:

```
E/chromium(12398): [ERROR:ssl_client_socket_impl.cc(976)] handshake failed; returned -1, SSL error code 1, net_error -113
```

`net_error -113` is Chromium's `ERR_SSL_VERSION_OR_CIPHER_MISMATCH`: client and server found no
protocol version and cipher they both support. Caddy's log showed nothing from `192.168.4.187`.
That is probably because Caddy logs failed handshakes only at debug level, but this was not
checked.

From the Mac, while Caddy was TLS 1.3 only, `openssl s_client -tls1_2` against `hass.ehlke.net`
was refused with alert 70, `protocol version`. That is the same refusal the panel got. pde then
confirmed the panel works only when TLS 1.2 is allowed.

## Current state

Checked from the Mac on 2026-12-20, after the change: `hass.ehlke.net`, `mass.ehlke.net` and
`jellyfin.ehlke.net` all complete a TLS 1.2 handshake, negotiating
`ECDHE-ECDSA-AES128-GCM-SHA256`. TLS 1.2 is allowed globally, on all three Caddy sites, because
the panel reaches Music Assistant and Jellyfin through Home Assistant as well (see below). TLS 1.3
is still offered and is what modern clients negotiate.

## The firmware cannot be upgraded past this

The panel runs TSW-x60 firmware `3.002.1071`. Nothing newer is publicly available:

- Crestron's public firmware list,
  [touchscreen.txt](https://crestrondevicefiles.blob.core.windows.net/tsx-firmware/touchscreen.txt),
  offers `tsw-xx60_3.002.1061.001.puf` to the TSW-1060, and
  [tss-version.txt](https://crestrondevicefiles.blob.core.windows.net/tsx-firmware/tss-version.txt)
  reads `3.002.1061.001`. That is older than what the panel already runs.
- On Crestron's download host, `devicefiles.crestron.io/firmware/`, the `3.002.1061` file returns
  `200`. Likely names for newer builds (`3.002.1081` through `3.002.1111`, `3.003.x`) all return
  `404`. So does `3.002.1071` itself, so the installed build came from the dealer-only channel. A
  newer dealer-only build could exist and could not be seen from here.
- The newest TSW-x60 release notes found were for
  [3.002.0039](https://www.crestron.com/release_notes/tsw-xx60_3.002.0039.001_release_notes.pdf).
  No Crestron source found says any TSW-x60 release adds TLS 1.3.

If a newer build ever appears, the
[Home Assistant community thread on the TSW-1060](https://community.home-assistant.io/t/crestron-tsw-1060-poe-ha-dash-for-30-firmware/708369)
documents the install: upload the `.puf` in the panel's web UI, or copy it over SFTP and run `puf`
over SSH, which takes 20 to 30 minutes.

## Rejected explanations and options

- **The new certificate chain.** The certificate had also changed, to an ECDSA certificate from
  Let's Encrypt's `YE2` issuer chaining through `ISRG Root YE` and a cross-sign from
  `ISRG Root X2` to `ISRG Root X1`. An old trust store rejecting that chain was a real alternative
  cause until the syslog arrived. Chromium reports certificate rejections as `ERR_CERT_*` errors in
  the -200 range after the handshake has agreed on a version, and `-113` fails before that point.
- **Upgrading the panel's firmware.** Nothing newer than the installed build is available, as
  above.
- **Allowing TLS 1.2 on `hass.ehlke.net` only**, with a `tls { protocols tls1.2 tls1.3 }` block in
  that one site, was proposed so the other sites would stay TLS 1.3 only. It was rejected because
  Home Assistant passes through to Music Assistant and Jellyfin. A page the panel loads from
  `hass.ehlke.net` also pulls from `mass.ehlke.net` and `jellyfin.ehlke.net`, so those requests
  would fail the same way. TLS 1.2 is allowed on all three sites on purpose.

## Not verified

- The panel's Chromium version was never read. "Too old for TLS 1.3" is inferred from
  `net_error -113` and from TLS 1.2 fixing it. Chromium has supported TLS 1.3 since version 70.
- The cipher suites Caddy offers over TLS 1.2 were not enumerated. Only the one negotiated by
  OpenSSL on the Mac was observed.

## Before going back to TLS 1.3 only

Retire or replace the TSW-1060 first, or confirm a firmware build exists that negotiates TLS 1.3.
Otherwise the panel loses Home Assistant again, with nothing in Caddy's log to show why. See
[caddy-reverse-proxy.md](./caddy-reverse-proxy.md) for the proxy itself.
