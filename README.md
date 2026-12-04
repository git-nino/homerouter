# Gateway Monitor

A mobile-first, Netdata-style dashboard for FTTH ONU/gateways. Connector profiles
select the authentication and collection flow; the dashboard only consumes the
normalized `UniversalModel`. Runs locally on **port 7000**.

## Run

```bash
chmod +x run.sh
./run.sh
```

Then open <http://localhost:7000> on your phone or computer.

First run creates `~/.venvs/gwmon` and installs `flask`, `requests`,
`cryptography` and `speedtest-cli` from `requirements.txt`.

## Use

1. On load the app detects the gateway IP and runs **unauthenticated**
   identification requests internally. The login screen stays simple: gateway
   address, username, password visibility toggle and **Connect**. No connector
   details, manufacturer information or discovery evidence are shown.
2. Gateway, username and password are pre-filled from the configured credential
   suggestion (retaining the previous dashboard's editable defaults) and can all
   be changed. Nothing authenticates until **Connect** is pressed; the backend
   then selects the connector internally and uses its authentication flow.
3. If the gateway cannot be identified, the app shows: "Unsupported or
   unidentified gateway. This device does not yet have a compatible connector
   profile." It does not try random authentication methods.
4. The previous dashboard presentation is restored: Speedtest panel, six summary
   tiles, VoIP/Telephony card, Internet/WAN and Optical panels, System/LAN/WiFi
   panels, Connected devices, and the 5-second auto-refresh footer. Missing
   readings show an explicit state instead of `0`; a failed refresh keeps the
   last valid values and marks the footer as stale.
5. The Call button appears only when a validated phone number is available and
   opens your phone's dialer after a tap; the app never places a call itself.
6. Tap **Speedtest by Ookla** to run a local download / upload / latency test
   (uses `speedtest-cli`; results are injected into the `speed_test` domain of
   the universal model).
7. **Disconnect** clears the local session and sends the selected connector's
   logout endpoint when one is defined.

## One-command install (Termux or Ubuntu)

The installer detects the platform and works straight from the repository — no
need to clone manually:

```bash
curl -fsSL https://raw.githubusercontent.com/git-nino/homerouter/main/install.sh | bash
```

Or, from a local checkout: `bash install.sh`.

If `raw.githubusercontent.com` serves a stale copy after an update, fetch the
current file through the GitHub API instead:

```bash
curl -fsSL "https://api.github.com/repos/git-nino/homerouter/contents/install.sh?t=$(date +%s)" \
  | python3 -c "import sys,json,base64;sys.stdout.write(base64.b64decode(json.load(sys.stdin)['content']).decode())" \
  | bash
```

It detects **Termux** (Android) vs **Ubuntu/Debian**, updates/upgrades packages,
creates `~/.venvs/gwmon`, installs dependencies, registers a service, and starts
the app on port 7000. The project lands in `~/projects/homerouter` by default
(`APP_DIR=/some/path` overrides this).

Platform details:

| | Termux (Android) | Ubuntu / Debian |
|---|---|---|
| Packages | `pkg` + native `python-cryptography` | `apt-get` |
| Python deps | `requirements-termux.txt` (system cryptography) | `requirements.txt` |
| Service | `termux-services` (`gwmon`, autostart) | `systemd` (`gwmon.service`, autostart) |
| Controls | `svc-*` or `sv-*` commands, or runit's `sv status/up/down gwmon` + `sv-disable gwmon` (depends on Termux release) | `systemctl status gwmon`, `systemctl stop gwmon`, `systemctl start gwmon`, `systemctl disable gwmon`, `journalctl -u gwmon -f` |
| Logs | `logcat`/`logger -t gwmon` | `journalctl -u gwmon -f` |

If no service manager is available (e.g. WSL without systemd, or a container),
or a Termux release uses the older `sv-*` commands, the installer falls back
automatically to a `start.sh` launcher writing `gwmon.log` in the app directory.

### Safe uninstall

Stop/disable only the `gwmon` service, then remove only the application
directory, virtualenv and service definition. Preserve any user data you want
to keep (for example `infos.txt`, `random_topic.txt` or a customized `config/`
directory) before deleting the application directory.

Termux:

```bash
svc-stop gwmon 2>/dev/null || sv down gwmon 2>/dev/null || true
svc-disable gwmon 2>/dev/null || sv-disable gwmon 2>/dev/null || true
rm -rf "$HOME/projects/homerouter" "$HOME/.venvs/gwmon" \
       "$PREFIX/var/service/gwmon"
```

Ubuntu/Debian with systemd:

```bash
sudo systemctl disable --now gwmon
sudo rm -f /etc/systemd/system/gwmon.service
sudo systemctl daemon-reload
rm -rf "$HOME/projects/homerouter" "$HOME/.venvs/gwmon"
```

These uninstall steps never remove Termux itself, SSH configuration, keys,
other packages, or other applications.

## PWA (install without HTTPS)

Open **http://localhost:7000** in Chrome on the phone and use the browser's
*Add to Home screen* menu. There is no in-app install button. Browsers treat
`localhost` as a secure context, so the service worker and PWA installation
work without a certificate. Opening the app via `http://<phone-ip>:7000` will
show the dashboard, but PWA installation will not be offered — use `localhost`
for that.

## Current architecture

The live path is:

```
gateway detection → device identification → ConnectorManager → connectors.json
→ ConnectorExecutor → trusted auth handlers + HTTP → profile extraction
→ UniversalModel → unified dashboard
```

Connector profiles are declarative JSON in `config/connectors.json`, validated
against `config/connector.schema.json`; editable credential pre-fills live in
`config/default_credentials.json`. `auth_handlers.py` contains a fixed registry
of trusted Python handlers. The FiberHome handlers delegate AES encryption to
`gateway.fhencrypt` / `gateway.fhencrypt_asp`; the Huawei handler performs its
token form flow. Profile JSON never evaluates code. `legacy_view.py` is kept
only for physical-equivalence comparison and is not imported by `app.py`.

### Shipped connector profiles

| Connector ID | Device | Catalog status | Evidence | Physical compatibility |
|---|---|---|---|---|
| `fiberhome.hg6145f1` | FiberHome HG6145F1 | `observed` | `evidence.verified: true`; redacted HTTP responses from one physical gateway | Not evaluated |
| `fiberhome.hg6243c` | FiberHome HG6243C | `observed` | `evidence.verified: true`; sanitized ASP/HAR pages from a local management interface | Not evaluated |
| `huawei.hg8145x6` | Huawei HG8145X6-10 | `observed` | `evidence.verified: true`; sanitized ASP pages from a local management interface | Not evaluated |

`observed` is the current highest shipped profile status. The separate
`evidence.verified: true` flag means the captured, sanitized device evidence was
reviewed; it does not promote a profile to `verified` or prove compatibility.
No profile has `verified` status yet, because that requires normalized-output
comparison on the physical device.

Authoritative contracts and status are documented in
`docs/ARCHITECTURE.md`, `docs/DATA_MODEL.md`,
`docs/CONNECTOR_PROFILE_SPEC.md`, `docs/AUTHENTICATION_SPEC.md`,
`docs/DISCOVERY_SPEC.md`, `docs/PROFILE_BUILDER_SPEC.md`, and
`docs/MIGRATION_PLAN.md`.

Current limitations: schema validation is an in-house subset; all three shipped
profiles are `observed` and none is `verified`; physical-device equivalence is
not evaluated for any profile. The Profile Builder supports an offline,
credential-free dry run against sanitized fixtures. The manufacturer selector
constrains discovery to associated enabled profiles, while requests that omit
it retain legacy all-profile discovery. FiberHome has two linked profiles,
Huawei has one, and no ZTE profile is shipped.

## Restored dashboard and internal connector selection

The dashboard UI is the actual pre-universal implementation from Git commit
`3bd1d55` (the last UI commit before the runtime change). The template and
stylesheet were restored byte-for-byte, except that the obsolete authentication
mode selector and generic-data panel were removed. Only the JavaScript data
binding changed: every widget now reads canonical `UniversalModel` metric IDs
and availability states.

Connector identification is backend-only. `/api/login-defaults` performs
unauthenticated discovery, resolves a connector internally, and returns only the
gateway address and editable credential defaults. The browser never sends or
displays a profile ID. `/api/data` strips internal `profile_id` and compatibility
details from the public payload.

## Connector catalog (Phase 3)

Connector definitions live in `config/connectors.json`. They describe only
endpoints, fields, and transformations observed on real devices. The catalog is
validated by `connector_manager.py`, which deliberately reports two separate
results: **structural validity** and **device compatibility**. A structurally
valid profile is not a compatibility claim; physical-device comparison is still
required.

```bash
# Inspect the catalog and its separate compatibility status
python -m tools.connector_builder list
python -m tools.connector_builder validate

# Print a secret-free draft scaffold, or append one to a catalog file
python -m tools.connector_builder create --id vendor.model --display-name "Vendor Model"
python -m tools.connector_builder create --id vendor.model --display-name "Vendor Model" \
  --output config/connectors.json

# Validate a standalone draft; import only after explicit review
python -m tools.connector_builder validate-draft output/vendor.model.json
python -m tools.connector_builder import-draft output/vendor.model.json --approve

# Inspect observed field paths and run a redacted offline test
python -m tools.connector_builder manufacturers --json
python -m tools.connector_builder metrics --json
python -m tools.connector_builder inspect output/vendor.model.json \
  --fixture output/vendor.model.fixture.json --json
python -m tools.connector_builder test output/vendor.model.json \
  --fixture output/vendor.model.fixture.json --json

# Register a reviewed profile and its manufacturer association
python -m tools.connector_builder register output/vendor.model.json \
  --manufacturer vendor --model Model --approve
```

`inspect` and `test` are fixture-only: no network, no credentials, and no router
changes. Reports redact sensitive values and always report
`device_compatibility: not_evaluated`. Registration requires explicit approval
and a normal service reload. See `docs/PROFILE_BUILDER_SPEC.md`.

`config/default_credentials.json` contains the editable pre-fill values retained
from the previous dashboard and their provenance. The FiberHome suggestion has
one pre-fill username and password; no fallback credential is configured or
attempted. Unsupported gateways receive empty fields, so FiberHome credentials
are never copied to other manufacturers. These are convenience defaults, not
stored secrets; no values are copied into connector profiles, logs or success
messages. No network authentication happens automatically after discovery.

## Tests

```bash
python3 -m unittest discover -s tests -v
```

## Files

- `app.py` — Flask server, discovery/connect/data APIs, speedtest worker; no vendor-specific normalization
- `gateway.py` — gateway detection, legacy FiberHome client, and AES helpers used by the controlled auth handlers and regression tests
- `models/` — universal normalized FTTH model (seven domains, explicit availability states, safe dialer actions)
- `connector_manager.py` — catalog loading, validation, identification scoring, credential suggestions
- `connector_executor.py` — profile-driven endpoint execution, extraction, validation, collections, sessions and errors
- `auth_handlers.py` — controlled auth registry; no profile text is executed as code
- `legacy_view.py` — legacy comparison builder only; never used by the live app
- `config/connectors.json`, `config/connector.schema.json` — connector profiles and their JSON schema
- `config/default_credentials.json` — editable credential pre-fill values and provenance
- `tools/connector_builder.py` — profile authoring, validation, offline inspect/test, and registration CLI
- `profile_safety.py` — shared method/path/gateway/redirect/response-size safety boundary
- `tests/` — model, phone, connector, executor, API and UI tests, including a second synthetic manufacturer profile and `tests/test_phase2_contracts.py` frozen API/model/auth/discovery contracts
- `templates/index.html`, `static/*` — responsive dashboard UI consuming only `UniversalModel` metric IDs
- `requirements.txt`, `requirements-termux.txt` — dependencies
- `run.sh` — simple desktop launcher
- `install.sh` — universal Termux/Ubuntu installer + service setup (works via `curl | bash`)
- `.gitignore` — keeps caches, venvs and logs out of git
- `static/manifest.webmanifest`, `static/sw.js`, `static/icon-*.png`, `static/favicon.png`, `static/dashboard-icons-router.svg` — locally served PWA assets from Dashboard Icons `router` (see `docs/ICON_ATTRIBUTION.md`)
- `docs/ARCHITECTURE.md`, `docs/DATA_MODEL.md`, `docs/CONNECTOR_PROFILE_SPEC.md`, `docs/AUTHENTICATION_SPEC.md`, `docs/DISCOVERY_SPEC.md`, `docs/PROFILE_BUILDER_SPEC.md`, `docs/MIGRATION_PLAN.md` — authoritative current contracts and milestone status
- `docs/AUDIT_PHASE1.md`, `docs/AUDIT_PHASE2.md`, `docs/PHASE3_1_HARDENING_REPORT.md` — historical records; may contain stale proposals or test counts
- `docs/ICON_ATTRIBUTION.md` — selected Dashboard Icons asset, source URL and license
