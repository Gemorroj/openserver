# Manticore Search 29.9 for Open Server Panel 5

Manticore is **not** a native OSP 5 module: OSP 5 has a hard-coded list of
module types and no plugin API. So it lives in `modules/database/` as an
*unmanaged* module: OSP does not show it in the tray menu, but it is started
and stopped together with the server through `userdata/start.tpl.bat` and
`userdata/stop.tpl.bat`.

Only the following files were added on top of the official archive:

* `manticore.cmd` - start / stop / restart / status
* `README.md` - this file

## Layout

| Path | Purpose |
| --- | --- |
| `modules/database/Manticore-29.9-Win64/bin` | `searchd.exe`, DLLs (never modified) |
| `userdata/config/Manticore-29.9-Win64.conf` | the only config, relative paths |
| `userdata/Manticore-29.9-Win64` | `data_dir`: tables, `binlog`, `searchd.pid` |
| `userdata/logs/Manticore-29.9-Win64` | `searchd.log`, `query.log` |
| `userdata/start.tpl.bat`, `userdata/stop.tpl.bat` | OSP hooks |

`searchd` resolves relative paths against its working directory, so
`manticore.cmd` simply switches to `userdata\Manticore-29.9-Win64` before
running it. There are no absolute paths and no generated configs: the folder
can be cloned to any place.

## Endpoints

Loopback only by default:

| Port | Protocol | Use |
| --- | --- | --- |
| 9306 | MySQL | `PDO`, `mysqli`, `mysql.exe`, ORMs |
| 9308 | HTTP / JSON | `manticoresearch-php`, `curl`, `wget` |
| 9312 | Sphinx API | `searchd --status`, legacy clients |

## Control

```
modules\database\Manticore-29.9-Win64\manticore.cmd start
modules\database\Manticore-29.9-Win64\manticore.cmd stop
modules\database\Manticore-29.9-Win64\manticore.cmd restart
modules\database\Manticore-29.9-Win64\manticore.cmd status
```

The same is available in the bookmarks menu under **Manticore**.
`start` / `stop` are called automatically by the OSP start/stop hooks.

## Application integration

Via MySQL protocol (nothing beyond `pdo_mysql` is needed):

```php
$pdo = new PDO('mysql:host=127.0.0.1;port=9306;charset=utf8mb4', '', '');
$pdo->exec("CREATE TABLE IF NOT EXISTS articles (title text, body text)");
$pdo->exec("REPLACE INTO articles (id, title, body) VALUES (1, 'Hello', 'Manticore on Windows')");
$rows = $pdo->query("SELECT id, title FROM articles WHERE MATCH('manticore')")->fetchAll(PDO::FETCH_ASSOC);
```

Via HTTP client:

```
composer require manticoresoftware/manticoresearch-php
```

## Notes

* `searchd.exe` does not detach on Windows, so it is launched with `start /b`
  and its output is redirected; otherwise OSP's `start.bat` would wait for the
  daemon to exit.
* The data directory is the working directory: never start `searchd.exe`
  by hand from another folder.
* Some ORMs check the reported MySQL version (the server says `29.9.0`).
  Uncomment `mysql_version_string` in the config if a client refuses to
  connect.
* The build tries to start Manticore Buddy through Docker and logs three
  `[BUDDY]` warnings when the executor is missing. Harmless for SQL, indexing
  and search. Windows builds of `manticore-buddy` / `manticore-executor` are
  available in the Manticore Windows repository (`release_candidate/x64`),
  but they are not bundled here.
* Upgrading: replace the archive contents, keep `manticore.cmd` and the
  `userdata` folders.
