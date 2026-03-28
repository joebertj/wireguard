# wireguard

WireGuard client config generator.

## Prerequisites

- `openssl` (available by default on macOS/Linux)
- Hub public key in `configs/.env`:
  ```
  HUB_PUBLIC_KEY=<base64-encoded-key>
  ```

## Usage

```bash
./generate-client.sh <CLIENT_ID>
```

`CLIENT_ID` is a numeric identifier (e.g. `2`, `3`, `10`).  
The script generates an X25519 key pair and renders the config from `wg0.conf.template`.

### Output

```
configs/<CLIENT_ID>/wg0.conf   # ready-to-use WireGuard config (mode 600)
```

The client's public key is printed to stdout — use it to add a `[Peer]` block on the hub server.

### Example

```bash
./generate-client.sh 3
# ✅ Client 3
#    Config saved to:  .../configs/3/wg0.conf
#    Public key:       <base64-encoded-key>
```

### Verify key correctness (requires wg)

```bash
grep PrivateKey configs/3/wg0.conf | awk '{print $3}' | wg pubkey
```

The output should match the public key printed by the script.

## Files

| File | Description |
|---|---|
| `wg0.conf.template` | Config template with `{{CLIENT_ID}}`, `{{CLIENT_PRIVATE_KEY}}`, `{{HUB_PUBLIC_KEY}}` placeholders |
| `generate-client.sh` | Client config generator |
| `configs/.env` | Hub public key (gitignored) |
| `configs/<ID>/wg0.conf` | Generated client configs (gitignored) |
