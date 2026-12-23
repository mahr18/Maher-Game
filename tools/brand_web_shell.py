#!/usr/bin/env python3
"""Brand the exported Godot web shell with Maher's own art.

Run after every web export:  python3 tools/brand_web_shell.py <web_dir>

- his boot art becomes a full-bleed background that covers any viewport
- his logo sits on top, sized in vh/vw so it never becomes a pasted box
- progress bar + percentage stay tied to the logo, not the window edge
- visible failure state with a retry button (engine error, or a 25s stall)
Idempotent: strips any earlier branding before re-applying.
"""
import pathlib
import shutil
import sys

MARK = "<!-- BUZZ WAR shell brand -->"
START = "/*BW-START*/"
END = "/*BW-END*/"
JSTART = "//BW-JS-START"
JEND = "//BW-JS-END"

HERE = pathlib.Path(__file__).resolve().parent
LOGO_SRC = HERE.parent / "assets" / "ui" / "logo.png"
LOGO_NAME = "bw_logo.png"

CSS = START + """
    /* --- BUZZ WAR branded shell --- */
    #status { background-color: #0B1230; overflow: hidden; }

    /* his boot art, full-bleed, cropped to cover whatever the viewport is */
    /* his art, blurred and zoomed: full-bleed colour field, no second wordmark */
    #status-splash {
        position: fixed; left: -16%; top: -16%; width: 132%; height: 132%;
        max-width: none; max-height: none; margin: 0;
        object-fit: cover; object-position: center;
        filter: blur(16px) brightness(0.55) saturate(1.15);
        transform: scale(1.04);
        z-index: 0;
    }
    #status-splash.fullsize--true { width: 132%; height: 132%; }

    /* darkening veil so the logo and text always read */
    #bw-veil {
        position: fixed; inset: 0; z-index: 1; pointer-events: none;
        background:
            radial-gradient(120% 90% at 50% 42%, rgba(11,18,48,0.25) 0%, rgba(11,18,48,0.72) 62%, rgba(11,18,48,0.92) 100%),
            linear-gradient(180deg, rgba(11,18,48,0.55) 0%, rgba(11,18,48,0.15) 35%, rgba(11,18,48,0.85) 100%);
    }

    /* everything else lives in one centred column, tied together */
    #bw-stack {
        position: relative; z-index: 2;
        display: flex; flex-direction: column; align-items: center;
        gap: clamp(10px, 2.2vh, 22px);
        padding: 0 6vw; width: 100%; max-width: 720px;
    }
    #bw-logo {
        display: block; width: auto;
        height: clamp(76px, 27vh, 250px);
        max-width: 78vw;
        filter: drop-shadow(0 8px 26px rgba(0,0,0,0.55));
    }

    #status-progress {
        position: relative; left: auto; right: auto; top: auto; bottom: auto;
        width: clamp(180px, 42vw, 360px); height: 7px;
        border: 0; border-radius: 999px; overflow: hidden;
        background: rgba(255,255,255,0.14);
        -webkit-appearance: none; appearance: none;
    }
    #status-progress::-webkit-progress-bar { background: rgba(255,255,255,0.14); border-radius: 999px; }
    #status-progress::-webkit-progress-value {
        border-radius: 999px;
        background: linear-gradient(90deg, #2FD4C4 0%, #FFC42E 100%);
    }
    #status-progress::-moz-progress-bar {
        border-radius: 999px;
        background: linear-gradient(90deg, #2FD4C4 0%, #FFC42E 100%);
    }
    #bw-pct {
        font: 700 12px/1 system-ui, -apple-system, "Segoe UI", sans-serif;
        letter-spacing: 0.22em; color: rgba(255,255,255,0.78);
        text-transform: uppercase;
    }

    #status-notice {
        color: #FF9AA6; font: 500 12px/1.5 system-ui, sans-serif;
        max-width: 62vw; text-align: center; opacity: 0.75;
    }

    /* failure / retry */
    #bw-fail {
        display: none; flex-direction: column; align-items: center; gap: 12px;
        margin-top: 4px; padding: 16px 20px; border-radius: 14px;
        background: rgba(255,255,255,0.05);
        border: 1px solid rgba(255,154,166,0.32);
        max-width: min(74vw, 420px); text-align: center;
    }
    #bw-fail.show { display: flex; }
    #bw-fail-msg { color: #FFE3E7; font: 700 14px/1.5 system-ui, sans-serif; }
    #bw-fail-sub { color: rgba(255,255,255,0.62); font: 400 12px/1.7 system-ui, sans-serif; direction: rtl; }
    #bw-retry {
        appearance: none; border: 0; cursor: pointer;
        padding: 10px 24px; border-radius: 999px;
        background: #FFC42E; color: #0B1230;
        font: 700 13px/1 system-ui, sans-serif; letter-spacing: 0.06em;
    }
    #bw-retry:active { transform: scale(0.97); }
    """ + END

JS = JSTART + """
    (function () {
        var status = document.getElementById('status');
        if (!status) { return; }

        var splash = document.getElementById('status-splash');
        var bar = document.getElementById('status-progress');
        var notice = document.getElementById('status-notice');
        if (!bar) { return; }

        // veil over his full-bleed art
        var veil = document.createElement('div');
        veil.id = 'bw-veil';
        status.appendChild(veil);

        // one centred column: logo, bar, percentage, failure
        var stack = document.createElement('div');
        stack.id = 'bw-stack';

        var logo = document.createElement('img');
        logo.id = 'bw-logo';
        logo.alt = 'BUZZ WAR';
        logo.src = '""" + LOGO_NAME + """';
        stack.appendChild(logo);

        var pct = document.createElement('div');
        pct.id = 'bw-pct';
        pct.textContent = 'LOADING 0%';

        var fail = document.createElement('div');
        fail.id = 'bw-fail';
        fail.innerHTML = '<div id="bw-fail-msg">Could not load the game.</div>' +
            '<div id="bw-fail-sub">\\u062a\\u0639\\u0630\\u0631 \\u062a\\u062d\\u0645\\u064a\\u0644 \\u0627\\u0644\\u0644\\u0639\\u0628\\u0629. \\u062d\\u0627\\u0648\\u0644 \\u0645\\u0631\\u0629 \\u0623\\u062e\\u0631\\u0649.</div>' +
            '<button id="bw-retry" type="button">TRY AGAIN</button>';

        // move the engine's own progress bar into our column
        if (bar.parentNode) { bar.parentNode.removeChild(bar); }
        stack.appendChild(bar);
        stack.appendChild(pct);
        stack.appendChild(fail);
        if (notice) {
            if (notice.parentNode) { notice.parentNode.removeChild(notice); }
            stack.appendChild(notice);
        }
        status.appendChild(stack);

        var shown = false;
        function showFail() {
            if (shown) { return; }
            shown = true;
            fail.classList.add('show');
            pct.textContent = 'LOADING FAILED';
        }

        var retryBtn = document.getElementById('bw-retry');
        if (retryBtn) {
            retryBtn.addEventListener('click', function () {
                var u = location.href.split('#')[0].split('?')[0];
                location.href = u + '?r=' + Date.now();
            });
        }

        var lastP = -1, lastT = Date.now();
        setInterval(function () {
            var max = bar.max || 1;
            var p = Math.max(0, Math.min(1, bar.value / max));
            if (p !== lastP) { lastP = p; lastT = Date.now(); }
            if (!shown) { pct.textContent = 'LOADING ' + Math.round(p * 100) + '%'; }
            if (!shown && p < 1 && Date.now() - lastT > 25000) { showFail(); }
        }, 120);

        if (notice) {
            var check = function () {
                if (notice.textContent && notice.textContent.trim().length) { showFail(); }
            };
            var mo = new MutationObserver(check);
            mo.observe(notice, { childList: true, characterData: true, subtree: true });
            check();
        }
        if (splash && splash.getAttribute('src')) { logo.style.opacity = '1'; }
    })();
    """ + JEND


def strip(html: str) -> str:
    i, j = html.find(START), html.find(END)
    if i != -1 and j != -1:
        html = html[:i] + html[j + len(END):]
    i, j = html.find(JSTART), html.find(JEND)
    if i != -1 and j != -1:
        html = html[:i] + html[j + len(JEND):]
    html = html.replace(MARK + "\n\t", "").replace(MARK, "")
    return html


def brand(path: pathlib.Path) -> None:
    html = strip(path.read_text(encoding="utf-8"))
    html = html.replace("</style>", CSS + "\n\t\t</style>", 1)
    html = html.replace("</body>", "\t<script>" + JS + "</script>\n\t</body>", 1)
    html = html.replace("<head>", "<head>\n\t" + MARK, 1)
    path.write_text(html, encoding="utf-8")
    print("branded", path)


if __name__ == "__main__":
    target = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else "/workspace/buzzwar/out/web")
    f = target / "index.html"
    if not f.exists():
        print("missing", f, file=sys.stderr)
        sys.exit(1)
    if LOGO_SRC.exists():
        shutil.copy2(LOGO_SRC, target / LOGO_NAME)
        print("logo copied", target / LOGO_NAME)
    else:
        print("WARNING: logo source missing:", LOGO_SRC, file=sys.stderr)
    brand(f)
