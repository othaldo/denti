# Report-Server einrichten (Cloudflare Worker + R2)

Einmalig, etwa 15 Minuten. Kostenlos im Free-Tarif (R2: 10 GB, Worker: 100 000
Anfragen pro Tag). Voraussetzung: Node.js (für `npx wrangler`).

## 1. Konto und R2

1. Auf <https://dash.cloudflare.com/sign-up> ein Konto anlegen und die E-Mail bestätigen.
2. Im Dashboard links **R2 Object Storage** öffnen und R2 aktivieren. Cloudflare
   verlangt dafür eine Zahlungsmethode, berechnet im Free-Tarif aber nichts.
   Optional ein Budget-Alarm unter **Manage Account → Billing**.

## 2. Worker deployen

In PowerShell im Projektordner:

```powershell
cd tools/report_server
npx wrangler login
npx wrangler r2 bucket create denti-run-reports
npx wrangler deploy
```

`wrangler login` öffnet den Browser zur Freigabe. `deploy` gibt am Ende die
Adresse aus, z. B. `https://denti-reports.<name>.workers.dev`.

## 3. Lese-Schlüssel setzen

Ein Zufallspasswort erzeugen, lokal ablegen (nicht im Repo, `.godot/` ist
ignoriert) und anzeigen:

```powershell
$token = -join ((48..57) + (97..122) | Get-Random -Count 36 | ForEach-Object {[char]$_})
@{ url = "https://denti-reports.<name>.workers.dev"; token = $token } | ConvertTo-Json | Set-Content -Encoding utf8 ..\..\.godot\report_server.json
$token
```

Dann als Secret setzen. Den Wert bei der Abfrage **einfügen** statt ihn per
Pipe zu übergeben – PowerShell hängt sonst unsichtbare Zeichen an:

```powershell
npx wrangler secret put READ_TOKEN
```

## 4. Spiel verbinden

In `project.godot` unter `[denti]`:

```
playtest/report_url="https://denti-reports.<name>.workers.dev"
```

Erst dann erscheint unter **Einstellungen → Bedienung** der Schalter
**Run-Daten teilen** (standardmäßig aus). Committen und pushen; der nächste
Pages-/Windows-Build sendet.

Testen: `https://denti-reports.<name>.workers.dev/` muss `{"ok":true,...}` zeigen.

## 5. Abholen und auswerten

```powershell
python tools/fetch_reports.py
python tools/summarize_runs.py .godot/fetched_reports --difficulty hell
```

## Datenschutz

Gesendet wird nur der Run-Bericht mit einer zufälligen Spieler-ID. Der Worker
speichert keine IP-Adressen. Ausschalten löscht noch nicht gesendete Berichte.
Bereits gespeicherte Berichte lassen sich im Cloudflare-Dashboard unter R2 →
`denti-run-reports` löschen (Ordner = Spieler-ID). Tester sollten vorher wissen,
dass der Schalter existiert und was er sendet.
