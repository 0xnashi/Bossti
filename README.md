# Bossti — Web CTF (JWT → eval → SSTI → RCE)

A deliberately vulnerable Flask application built for a Capture-the-Flag event.
It chains three independent flaws into full server-side code execution.

> ⚠️ **Intentionally vulnerable.** Run only in a throwaway / isolated environment.
> Do **not** expose this to the internet or deploy it anywhere you care about.

| | |
|---|---|
| **Category** | Web |
| **Difficulty** | Easy / Beginner |
| **Flag format** | `CDHC{...}` |
| **Author** | 0xnashi |

## Overview

The player lands on a login page that only accepts a **JWT**. The server never issues a
valid token, so the first job is to *forge* one. From there, two server-side bugs turn an
authentication bypass into **Remote Code Execution** and leak the flag.

## The bugs

1. **Empty JWT signing secret** — tokens are signed/verified with `secret = ''`, so anyone
   can mint a token claiming to be the `boss` (user_id `1`).
2. **`eval()` on user input** — `/boss` and `/admin` run `eval()` directly on the `data`
   query parameter, so the dict is fully attacker-controlled (and no valid JWT is even needed).
3. **Server-Side Template Injection** — the attacker-controlled `hack` field is passed through
   `render_template_string()`, giving Jinja2 SSTI → RCE.

Full exploitation walkthrough: **[WRITEUP.md](WRITEUP.md)**.

## Running

### Docker (recommended)

```bash
docker build -t bossti .
docker run --rm -p 8080:5000 bossti
```

Then open <http://localhost:8080/>.

> `-p 8080:5000` maps host port **8080** to the container's internal port 5000, so always reach
> the app at `http://localhost:8080/`. Ignore the `http://172.17.0.2:5000/` line Flask prints —
> that is the container-internal address and is not reachable from the host. (Host port 5000 is
> avoided because macOS AirPlay Receiver commonly occupies it.)

### Local (Python 3.11)

```bash
python3.11 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
FLASK_APP=ctf.py flask run --port 8080
```

Then open <http://localhost:8080/>.

> Use **Python 3.11** — the pinned dependencies ship prebuilt wheels for it. Newer runtimes
> (e.g. 3.14) have no matching `cffi` / `cryptography` wheels, so pip falls back to compiling
> from source and the install fails.

## Project layout

```
ctf.py             # Flask app (challenge logic)
login.html         # Entry page (JWT login form)
boss.html          # Boss view
admin.html         # Admin view
Flag.txt           # The flag (read via the SSTI RCE)
requirements.txt   # Pinned dependencies
Dockerfile         # Container build
WRITEUP.md         # Full solution
```

## Dependency note

`requirements.txt` originally pinned `Flask==2.0.3` but left **Werkzeug** unpinned. Werkzeug
2.1+ removed `werkzeug.urls.url_quote`, which Flask 2.0.3 imports, so a fresh install would
crash on startup with:

```
ImportError: cannot import name 'url_quote' from 'werkzeug.urls'
```

This repo pins `Werkzeug==2.0.3` to keep the challenge reproducible.

## Disclaimer

For education and CTF practice only. The techniques shown here target an application the author
owns and controls. Do not use them against systems you are not authorized to test.
