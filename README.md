# `seqcli` [![CI](https://github.com/datalust/seqcli/actions/workflows/ci.yml/badge.svg?branch=dev&event=push)](https://github.com/datalust/seqcli/actions/workflows/ci.yml) [![GitHub release](https://img.shields.io/github/release/datalust/seqcli.svg)](https://github.com/datalust/seqcli/releases)

The [Seq](https://datalust.co/seq) command-line interface for Seq users and AI agents. 

Supports logging (`seqcli log`), searching (`search`), tailing (`tail`), querying (`query`) and [JSON or plain-text log file](https://github.com/serilog/serilog-formatting-compact) ingestion (`ingest`), and [much more](https://github.com/datalust/seqcli#commands).

![SeqCli Screenshot](https://raw.githubusercontent.com/datalust/seqcli/dev/asset/SeqCli.png)

## Getting started

The Seq installer for Windows includes `seqcli`. Otherwise, download the [release for your operating system](https://github.com/datalust/seqcli/releases). Or, if you have `dotnet` installed, `seqcli` can be installed as a global tool using:

```
dotnet tool install --global seqcli
```

With Node.js installed, `seqcli` can be installed from npm using:

```
npm install -g @datalust/seqcli
```

On Windows, if the Seq installation directory is on your `PATH`, the `seqcli` bundled with Seq may take precedence over the npm-installed copy; `where seqcli` shows the resolution order, and `npx @datalust/seqcli <command>` always runs the npm version.

To set a default server URL and API key, run:

```
seqcli config set -k connection.serverUrl -v https://your-seq-server
seqcli config set -k connection.apiKey -v your-api-key
```

The API key will be stored in your `SeqCli.json` configuration file; on Windows, this is encrypted using DPAPI; on Mac/Linux the key is stored in
plain text unless an encryptor is defined in `encryption.encryptor`. As an alternative to storing the server URL and API key in configuration, 
they can be passed to each command via the `--server=` and `--apikey=` arguments, or in the `SEQCLI_CONNECTION_SERVERURL` and 
`SEQCLI_CONNECTION_APIKEY` environment variables.

`seqcli` is also available as a Docker container under [`datalust/seqcli`](https://store.docker.com/community/images/datalust/seqcli):

```
docker run --rm datalust/seqcli:latest <command> [<args>]
```

To connect to Seq in a docker container on the local machine use the machine's IP address (not localhost) or specify [docker host networking](https://docs.docker.com/network/host/) with `--net host`.

Use Docker networks and volumes to make local files and other containers accessible to `seqcli` within its container.

### Environment variable overrides

Each setting value can be overridden at runtime by specifying an environment variable of the form `SEQCLI_<setting path>`, where <setting path> contains one element for each dotted segment of the setting name, separated by underscores.

For example the setting `connection.serverUrl` can overridden with the `SEQCLI_CONNECTION_SERVERURL` variable.

### Connecting without an API key

If you're automating Seq setup, chances are you won't have an API key yet for `seqcli` to use. During the initial Seq server configuration, you can specify `firstRun.adminUsername` and `firstRun.adminPasswordHash` (or the equivalent environment variables `SEQ_FIRSTRUN_ADMINUSERNAME` and `SEQ_FIRSTRUN_ADMINPASSWORDHASH`) to set an initial username and password for the administrator account. You can use these to create an API key, and then use the API key token with the remaining `seqcli` commands.

The `seqcli apikey create` command accepts `--connect-username` and `--connect-password-stdin`, and prints the new API key token to `STDOUT` (PowerShell syntax is used below):

```
$user = "admin"
$pw = "thepassword"
$token = (
  echo $pw |
  seqcli apikey create `
    -t CLI `
    --permissions="Read,Write,Project,Organization,System" `
    --connect-username $user --connect-password-stdin
)
```

### MCP and agent skills

AI agents use `seqcli` to access Seq. Installing the `seqcli` skills and MCP server makes AI agents faster, more successful and more efficient.

For skill installation:

```
seqcli skills install --agent <agent> [--global]
```

For local MCP server installation:

```
seqcli mcp install --agent <agent> [--profile <profile>] [--global]
```

Credentials are set using configuration and environment variables as described above.

Upon running the AI agent verify that the skills and MCP server have been detected. If not, consult the agent's documentation for skill and MCP server installation. 

## Contributing

See `CONTRIBUTING.md`.

## Permissions

When connecting with an API key the allowed operations are determined by the [permissions assigned to that API key](https://docs.datalust.co/docs/api-keys#api-keys-and-permissions).

To determine the permission required for a command check the 'Permission demand' column of the [equivalent server API operation](https://docs.datalust.co/docs/server-http-api). For example, the command `apikey create` uses the [`POST api/apikeys` endpoint](https://docs.datalust.co/docs/server-http-api#apiapikeys), which requires the `Write` permission.

## Usage

All `seqcli` commands follow the same pattern:

```
seqcli <command> [<args>]
```

### Command help

The complete list of supported commands can be viewed by running:

```
seqcli help
```

To show usage information for a specific command, run `seqcli help <command>`, for example:

```
seqcli help apikey create
```

This also works for command groups; to list all `apikey` sub-commands, run:

```
seqcli help apikey
```

Available commands:

 - `alert`
   - [`alert create`](#alert-create) &mdash; Create an alert.
   - [`alert disable`](#alert-disable) &mdash; Disable one or more alerts.
   - [`alert enable`](#alert-enable) &mdash; Enable one or more alerts.
   - [`alert list`](#alert-list) &mdash; List alerts.
   - [`alert remove`](#alert-remove) &mdash; Remove an alert from the server.
   - [`alert update`](#alert-update) &mdash; Update an existing alert.
 - `apikey`
   - [`apikey create`](#apikey-create) &mdash; Create an API key for automation or ingestion.
   - [`apikey list`](#apikey-list) &mdash; List available API keys.
   - [`apikey remove`](#apikey-remove) &mdash; Remove an API key from the server.
   - [`apikey update`](#apikey-update) &mdash; Update an existing API key.
 - `app`
   - [`app define`](#app-define) &mdash; Generate an app definition for a .NET `[SeqApp]` plug-in.
   - [`app install`](#app-install) &mdash; Install an app package.
   - [`app list`](#app-list) &mdash; List installed app packages.
   - [`app run`](#app-run) &mdash; Host a .NET `[SeqApp]` plug-in.
   - [`app uninstall`](#app-uninstall) &mdash; Uninstall an app package.
   - [`app update`](#app-update) &mdash; Update an installed app package.
 - `appinstance`
   - [`appinstance create`](#appinstance-create) &mdash; Create an instance of an installed app.
   - [`appinstance list`](#appinstance-list) &mdash; List instances of installed apps.
   - [`appinstance remove`](#appinstance-remove) &mdash; Remove an app instance from the server.
   - [`appinstance update`](#appinstance-update) &mdash; Update an existing app instance.
 - [`bench`](#bench) &mdash; Measure query performance.
 - [`cluster health`](#cluster-health) &mdash; Probe a Seq node's `/health/cluster` endpoint, and print the returned status. This command can also be used to wait on a timeout until the cluster is healthy..
 - `config`
   - [`config clear`](#config-clear) &mdash; Clear fields in the `SeqCli.json` file.
   - [`config get`](#config-get) &mdash; View a field from the `SeqCli.json` file.
   - [`config list`](#config-list) &mdash; View all fields in the `SeqCli.json` file.
   - [`config set`](#config-set) &mdash; Set a field in the `SeqCli.json` file.
 - `dashboard`
   - [`dashboard list`](#dashboard-list) &mdash; List dashboards.
   - [`dashboard remove`](#dashboard-remove) &mdash; Remove a dashboard from the server.
   - [`dashboard render`](#dashboard-render) &mdash; Produce a CSV or JSON result set from a dashboard chart.
 - [`diagnostics ingestionlog`](#diagnostics-ingestionlog) &mdash; Retrieve the ingestion log.
 - [`events delete`](#events-delete) &mdash; Delete log events that match a given date range or filter.
 - `expressionindex`
   - [`expressionindex create`](#expressionindex-create) &mdash; Create an expression index.
   - [`expressionindex list`](#expressionindex-list) &mdash; List expression indexes.
   - [`expressionindex remove`](#expressionindex-remove) &mdash; Remove an expression index from the server.
 - `feed`
   - [`feed create`](#feed-create) &mdash; Create a NuGet feed.
   - [`feed list`](#feed-list) &mdash; List NuGet feeds.
   - [`feed remove`](#feed-remove) &mdash; Remove a NuGet feed from the server.
   - [`feed update`](#feed-update) &mdash; Update an existing NuGet feed.
 - `forwarder`
   - [`forwarder install`](#forwarder-install) &mdash; Install the forwarder as a Windows service.
   - [`forwarder restart`](#forwarder-restart) &mdash; Restart the forwarder Windows service.
   - [`forwarder run`](#forwarder-run) &mdash; Listen on an HTTP endpoint and forward ingested logs to Seq.
   - [`forwarder start`](#forwarder-start) &mdash; Start the forwarder Windows service.
   - [`forwarder status`](#forwarder-status) &mdash; Show the status of the forwarder Windows service.
   - [`forwarder stop`](#forwarder-stop) &mdash; Stop the forwarder Windows service.
   - [`forwarder truncate`](#forwarder-truncate) &mdash; Empty the forwarder's persistent log buffer.
   - [`forwarder uninstall`](#forwarder-uninstall) &mdash; Uninstall the forwarder Windows service.
 - [`help`](#help) &mdash; Show information about available commands.
 - `index`
   - [`index list`](#index-list) &mdash; List indexes.
   - [`index suppress`](#index-suppress) &mdash; Suppress an index.
 - [`ingest`](#ingest) &mdash; Send log events from a file or `STDIN`.
 - `license`
   - [`license apply`](#license-apply) &mdash; Apply a license to the Seq server.
   - [`license show`](#license-show) &mdash; Shows license applied to the Seq server.
 - [`log`](#log) &mdash; Send a structured log event to the server.
 - `mcp`
   - [`mcp install`](#mcp-install) &mdash; Install or update the Seq MCP server for an agent.
   - [`mcp run`](#mcp-run) &mdash; Run an MCP (Model Context Protocol) server on STDIO.
 - `metrics`
   - [`metrics dimensions`](#metrics-dimensions) &mdash; List the dimensions associated with a given metric.
   - [`metrics dimensionvalues`](#metrics-dimensionvalues) &mdash; List distinct values for a metric dimension.
   - [`metrics search`](#metrics-search) &mdash; List available metric definitions.
 - `node`
   - [`node health`](#node-health) &mdash; Probe a Seq node's `/health` endpoint, and print the returned HTTP status code, or 'Unreachable' if the endpoint could not be queried; note that no API key is required.
   - [`node list`](#node-list) &mdash; List nodes in the Seq cluster.
 - [`print`](#print) &mdash; Pretty-print events in CLEF/JSON format, from a file or `STDIN`.
 - `profile`
   - [`profile create`](#profile-create) &mdash; Create or replace a connection profile.
   - [`profile list`](#profile-list) &mdash; List connection profiles.
   - [`profile remove`](#profile-remove) &mdash; Remove a connection profile.
 - [`query`](#query) &mdash; Execute a query and receive results in CSV, JSON, or native format.
 - `retention`
   - [`retention create`](#retention-create) &mdash; Create a retention policy.
   - [`retention list`](#retention-list) &mdash; List retention policies.
   - [`retention remove`](#retention-remove) &mdash; Remove a retention policy from the server.
   - [`retention update`](#retention-update) &mdash; Update an existing retention policy.
 - `sample`
   - [`sample ingest`](#sample-ingest) &mdash; Log sample events into a Seq instance.
   - [`sample setup`](#sample-setup) &mdash; Configure a Seq instance with sample dashboards, signals, users, and so on.
 - [`search`](#search) &mdash; Retrieve log events that match a given filter.
 - `setting`
   - [`setting apply`](#setting-apply) &mdash; Change a batch of runtime-configurable server settings together.
   - [`setting clear`](#setting-clear) &mdash; Clear a runtime-configurable server setting.
   - [`setting names`](#setting-names) &mdash; Print the names of all supported settings.
   - [`setting set`](#setting-set) &mdash; Change a runtime-configurable server setting.
   - [`setting show`](#setting-show) &mdash; Print the current value of a runtime-configurable server setting.
 - `signal`
   - [`signal create`](#signal-create) &mdash; Create a signal.
   - [`signal import`](#signal-import) &mdash; Import signals in newline-delimited JSON format.
   - [`signal list`](#signal-list) &mdash; List available signals.
   - [`signal remove`](#signal-remove) &mdash; Remove a signal from the server.
   - [`signal update`](#signal-update) &mdash; Update an existing signal.
 - [`skills install`](#skills-install) &mdash; Install or update Seq agent skills.
 - [`tail`](#tail) &mdash; Stream log events matching a filter.
 - `template`
   - [`template export`](#template-export) &mdash; Export entities into template files.
   - [`template import`](#template-import) &mdash; Import entities from template files.
 - [`trace`](#trace) &mdash; Display a trace as a tree of spans.
 - `user`
   - [`user create`](#user-create) &mdash; Create a user.
   - [`user list`](#user-list) &mdash; List users.
   - [`user remove`](#user-remove) &mdash; Remove a user from the server.
   - [`user update`](#user-update) &mdash; Update an existing user.
 - [`version`](#version) &mdash; Print the current executable version.
 - `view`
   - [`view create`](#view-create) &mdash; Create a metrics view.
   - [`view list`](#view-list) &mdash; List available metrics views.
   - [`view remove`](#view-remove) &mdash; Remove a metrics view from the server.
   - [`view update`](#view-update) &mdash; Update an existing metrics view.
 - `workspace`
   - [`workspace create`](#workspace-create) &mdash; Create a workspace.
   - [`workspace list`](#workspace-list) &mdash; List available workspaces.
   - [`workspace remove`](#workspace-remove) &mdash; Remove a workspace from the server.
   - [`workspace update`](#workspace-update) &mdash; Update an existing workspace.

### `alert create`

Create an alert.

Example:

```
seqcli alert create -t 'Too many errors' --select "count(*) as errors" --from stream --signal signal-m33302 --where "@Level = 'Error'" --window 5m --having "errors > 10" --notification-level Error --suppression-time 10m
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | A title for the alert |
|       `--description=VALUE` | A description for the alert |
|       `--from=VALUE` | The data source the alert queries; either `stream` (the default) or `series` |
|       `--signal=VALUE` | A signal expression limiting the alert's input, for example `signal-1` or `signal-1,signal-2` |
|       `--lateral=VALUE` | A lateral join over a set-valued function applied to the data source, in the form `<setFunctionCall> as <alias>`, for example `unnest(http.server.request.duration.buckets) as bucket`; this argument can be used multiple times |
|       `--where=VALUE` | A predicate that selects the events the alert will consider |
|       `--select=VALUE` | A measurement the alert condition will test, for example `count(*) as errors`; this argument can be used multiple times |
|       `--group-by=VALUE` | An expression to group measurements by, for example `ServiceName` or `ServiceName ci as service`; the `ci` modifier makes the grouping case-insensitive; this argument can be used multiple times |
|       `--window=VALUE` | The measurement window over which the alert condition is evaluated, as a duration, for example `1m` or `1h` |
|       `--having=VALUE` | The alert condition; a predicate over the grouped measurements, for example `errors > 10` |
|       `--notification-level=VALUE` | The level of the notifications raised by the alert, for example `Warning` or `Error`; the default is `Error` |
|       `--suppression-time=VALUE` | A duration for which notifications are suppressed after the alert triggers, for example `10m` or `1h` |
|       `--notification-app=VALUE` | The id of an app instance that will be notified when the alert triggers; this argument can be used multiple times |
|       `--protected` | Specify that the alert is editable only by administrators |
|       `--disabled` | Create the alert in a disabled state; disabled alerts are not processed and do not send notifications |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `alert disable`

Disable one or more alerts.

Example:

```
seqcli alert disable -t 'Too many errors'
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | The title of the alert(s) to disable |
| `-i`, `--id=VALUE` | The id of a single alert to disable |
| `-o`, `--owner=VALUE` | The id of the user to disable alerts for; by default, shared alerts are disabled |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `alert enable`

Enable one or more alerts.

Example:

```
seqcli alert enable -t 'Too many errors'
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | The title of the alert(s) to enable |
| `-i`, `--id=VALUE` | The id of a single alert to enable |
| `-o`, `--owner=VALUE` | The id of the user to enable alerts for; by default, shared alerts are enabled |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `alert list`

List alerts.

Example:

```
seqcli alert list
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | The title of the alert(s) to list |
| `-i`, `--id=VALUE` | The id of a single alert to list |
| `-o`, `--owner=VALUE` | The id of the user to list alerts for; by default, shared alerts are listed |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `alert remove`

Remove an alert from the server.

Example:

```
seqcli alert remove -t 'Too many errors'
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | The title of the alert(s) to remove |
| `-i`, `--id=VALUE` | The id of a single alert to remove |
| `-o`, `--owner=VALUE` | The id of the user to remove alerts for; by default, shared alerts are removed |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `alert update`

Update an existing alert.

Example:

```
seqcli alert update --json '{...}'
```

| Option | Description |
| ------ | ----------- |
|       `--json=VALUE` | The updated alert in JSON format; this can be produced using `seqcli alert list --json` |
|       `--json-stdin` | Read the updated alert as JSON from `STDIN` |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `apikey create`

Create an API key for automation or ingestion.

Example:

```
seqcli apikey create -t 'Test API Key' -p Environment=Test
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | A title for the API key |
|       `--token=VALUE` | A pre-allocated API key token; by default, a new token will be generated and written to `STDOUT` |
| `-p`, `--property=NAME=VALUE` | Specify name/value properties, e.g. `-p Customer=C123 -p Environment=Production` |
|       `--filter=VALUE` | A filter to apply to incoming events |
|       `--minimum-level=VALUE` | The minimum event level/severity to accept; the default is to accept all events |
|       `--use-server-timestamps` | Discard client-supplied timestamps and use server clock values |
|       `--permissions=VALUE` | A comma-separated list of permissions to delegate to the API key; valid permissions are `Ingest` (default), `Read`, `Write`, `Project`, `Organization`, and `System` |
|       `--connect-username=VALUE` | A username to connect with, useful primarily when setting up the first API key; servers with an 'Individual' subscription only allow one simultaneous request with this option |
|       `--connect-password=VALUE` | When `connect-username` is specified, a corresponding password |
|       `--connect-password-stdin` | When `connect-username` is specified, read the corresponding password from `STDIN` |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `apikey list`

List available API keys.

Example:

```
seqcli apikey list
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | The title of the API key(s) to list |
| `-i`, `--id=VALUE` | The id of a single API key to list |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `apikey remove`

Remove an API key from the server.

Example:

```
seqcli apikey remove -t 'Test API Key'
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | The title of the API key(s) to remove |
| `-i`, `--id=VALUE` | The id of a single API key to remove |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `apikey update`

Update an existing API key.

Example:

```
seqcli apikey update --json '{...}'
```

| Option | Description |
| ------ | ----------- |
|       `--json=VALUE` | The updated API key in JSON format; this can be produced using `seqcli apikey list --json` |
|       `--json-stdin` | Read the updated API key as JSON from `STDIN` |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `app define`

Generate an app definition for a .NET `[SeqApp]` plug-in.

Example:

```
seqcli app define -d "./bin/Debug/netstandard2.2"
```

| Option | Description |
| ------ | ----------- |
| `-d`, `--directory=VALUE` | The directory containing .NET Standard assemblies; defaults to the current directory |
|       `--type=VALUE` | The `[SeqApp]` plug-in type name; defaults to scanning assemblies for a single type marked with this attribute |
|       `--indented` | Format the definition over multiple lines with indentation |

### `app install`

Install an app package.

Example:

```
seqcli app install --package-id 'Seq.App.JsonArchive'
```

| Option | Description |
| ------ | ----------- |
|       `--package-id=VALUE` | The package id of the app to install |
|       `--version=VALUE` | The package version to install; the default is to install the latest version |
|       `--feed-id=VALUE` | The id of the NuGet feed to install the package from; may be omitted if only one feed is configured |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `app list`

List installed app packages.

Example:

```
seqcli app list
```

| Option | Description |
| ------ | ----------- |
|       `--package-id=VALUE` | The package id of the app(s) to list |
| `-i`, `--id=VALUE` | The id of a single app to list |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `app run`

Host a .NET `[SeqApp]` plug-in.

Example:

```
seqcli tail --json | seqcli app run -d "./bin/Debug/netstandard2.2" -p ToAddress=example@example.com
```

| Option | Description |
| ------ | ----------- |
| `-d`, `--directory=VALUE` | The directory containing .NET Standard assemblies; defaults to the current directory |
|       `--type=VALUE` | The `[SeqApp]` plug-in type name; defaults to scanning assemblies for a single type marked with this attribute |
| `-p`, `--property=NAME=VALUE` | Specify name/value settings for the app, e.g. `-p ToAddress=example@example.com -p Subject="Alert!"` |
|       `--storage=VALUE` | A directory in which app-specific data can be stored; defaults to the current directory |
| `-s`, `--server=VALUE` | The URL of the Seq server, used only for app configuration (no connection is made to the server); by default the `connection.serverUrl` value will be used |
|       `--server-instance=VALUE` | The instance name of the Seq server, used only for app configuration; defaults to no instance name |
| `-t`, `--title=VALUE` | The app instance title, used only for app configuration; defaults to a placeholder title. |
|       `--id=VALUE` | The app instance id, used only for app configuration; defaults to a placeholder id. |
|       `--read-env` | Read app configuration and settings from environment variables, as specified in https://docs.datalust.co/docs/seq-apps-in-other-languages; ignores all options except --directory and --type |

### `app uninstall`

Uninstall an app package.

Example:

```
seqcli app uninstall --package-id 'Seq.App.JsonArchive'
```

| Option | Description |
| ------ | ----------- |
|       `--package-id=VALUE` | The package id of the app package to uninstall |
| `-i`, `--id=VALUE` | The id of a single app package to uninstall |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `app update`

Update an installed app package.

Example:

```
seqcli app update -n 'HTML Email'
```

| Option | Description |
| ------ | ----------- |
| `-i`, `--id=VALUE` | The id of a single installed app to update |
| `-n`, `--name=VALUE` | The name of the installed app to update |
|       `--all` | Update all installed apps; not compatible with `-i` or `-n` |
|       `--version=VALUE` | The package version to update to; the default is to update to the latest version in the associated feed |
|       `--force` | Update the app even if the target version is already installed |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `appinstance create`

Create an instance of an installed app.

Example:

```
seqcli appinstance create -t 'Email Ops' --app hostedapp-314159 -p To=ops@example.com
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | A title for the app instance |
|       `--app=VALUE` | The id of the installed app package to instantiate |
| `-p`, `--property=NAME=VALUE` | Specify name/value settings for the app, e.g. `-p ToAddress=example@example.com -p Subject="Alert!"` |
|       `--stream[=VALUE]` | Stream incoming events to this app instance as they're ingested; optionally accepts a signal expression limiting which events should be streamed, for example `signal-1,signal-2` |
|       `--overridable=VALUE` | Specify setting names that may be overridden by users when invoking the app |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `appinstance list`

List instances of installed apps.

Example:

```
seqcli appinstance list
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | The title of the app instance(s) to list |
| `-i`, `--id=VALUE` | The id of a single app instance to list |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `appinstance remove`

Remove an app instance from the server.

Example:

```
seqcli appinstance remove -t 'Email Ops'
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | The title of the app instance(s) to remove |
| `-i`, `--id=VALUE` | The id of a single app instance to remove |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `appinstance update`

Update an existing app instance.

Example:

```
seqcli appinstance update --json '{...}'
```

| Option | Description |
| ------ | ----------- |
|       `--json=VALUE` | The updated app instance in JSON format; this can be produced using `seqcli appinstance list --json` |
|       `--json-stdin` | Read the updated app instance as JSON from `STDIN` |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `bench`

Measure query performance.

| Option | Description |
| ------ | ----------- |
| `-r`, `--runs=VALUE` | The number of runs to execute; the default is 10 |
| `-c`, `--cases=VALUE` | A JSON file containing the set of cases to run. Defaults to a standard set of cases. |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--start=VALUE` | ISO 8601 date/time to query from |
|       `--end=VALUE` | ISO 8601 date/time to query to |
|       `--timeout=VALUE` | The execution timeout in milliseconds |
|       `--reporting-server=VALUE` | The address of a Seq server to send bench results to |
|       `--reporting-apikey=VALUE` | The API key to use when connecting to the reporting server |
|       `--description=VALUE` | Optional description of the bench test run |
|       `--with-ingestion` | Should the benchmark include sending events to Seq |
|       `--with-queries` | Should the benchmark include querying Seq |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `cluster health`

Probe a Seq node's `/health/cluster` endpoint, and print the returned status. This command can also be used to wait on a timeout until the cluster is healthy..

Example:

```
seqcli cluster health -s https://seq.example.com --wait-until-healthy
```

| Option | Description |
| ------ | ----------- |
|       `--wait-until-healthy` | Wait until the cluster returns a status of healthy |
|       `--timeout=VALUE` | The execution timeout in milliseconds |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `config clear`

Clear fields in the `SeqCli.json` file.

| Option | Description |
| ------ | ----------- |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-k`, `--key=VALUE` | The field, for example `connection.serverUrl` |

### `config get`

View a field from the `SeqCli.json` file.

| Option | Description |
| ------ | ----------- |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-k`, `--key=VALUE` | The field, for example `connection.serverUrl` |

### `config list`

View all fields in the `SeqCli.json` file.

| Option | Description |
| ------ | ----------- |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `config set`

Set a field in the `SeqCli.json` file.

| Option | Description |
| ------ | ----------- |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-k`, `--key=VALUE` | The field, for example `connection.serverUrl` |
| `-v`, `--value=VALUE` | The field value, comma-separated if multiple values are accepted |
|       `--value-stdin` | Read the value from `STDIN` |

### `dashboard list`

List dashboards.

Example:

```
seqcli dashboard list
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | The title of the dashboard(s) to list |
| `-i`, `--id=VALUE` | The id of a single dashboard to list |
| `-o`, `--owner=VALUE` | The id of the user to list dashboards for; by default, shared dashboards are listed |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `dashboard remove`

Remove a dashboard from the server.

Example:

```
seqcli dashboard remove -i dashboard-159
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | The title of the dashboard(s) to remove |
| `-i`, `--id=VALUE` | The id of a single dashboard to remove |
| `-o`, `--owner=VALUE` | The id of the user to remove dashboards for; by default, shared dashboards are removed |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `dashboard render`

Produce a CSV or JSON result set from a dashboard chart.

Example:

```
seqcli dashboard render -i dashboard-159 -c 'Response Time (ms)' --last 7d --by 1h
```

| Option | Description |
| ------ | ----------- |
| `-i`, `--id=VALUE` | The id of a single dashboard to render |
| `-c`, `--chart=VALUE` | The title of a chart on the dashboard to render |
|       `--last=VALUE` | A duration over which the chart should be rendered, e.g. `7d`; this will be aligned to an interval boundary; either `--last` or `--start` and `--end` must be specified |
|       `--by=VALUE` | The time-slice interval for the chart data, as a duration, e.g. `1h` |
|       `--start=VALUE` | ISO 8601 date/time to query from |
|       `--end=VALUE` | ISO 8601 date/time to query to |
|       `--signal=VALUE` | A signal expression or list of intersected signal ids to apply, for example `signal-1,signal-2` |
|       `--timeout=VALUE` | The execution timeout in milliseconds |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--native` | Print output using Seq's native value syntax (ideal for agent usage) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `diagnostics ingestionlog`

Retrieve the ingestion log.

Example:

```
seqcli diagnostics ingestionlog
```

| Option | Description |
| ------ | ----------- |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `events delete`

Delete log events that match a given date range or filter.

Example:

```
seqcli events delete --start "2026-01-01T00:00:00Z" --end "2026-01-31T23:59:59Z"
```

| Option | Description |
| ------ | ----------- |
| `-f`, `--filter=VALUE` | A filter to apply to deletion, for example `Host = 'xmpweb-01.example.com'` |
|       `--start=VALUE` | ISO 8601 date/time to query from |
|       `--end=VALUE` | ISO 8601 date/time to query to |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
|       `--signal=VALUE` | A signal expression or list of intersected signal ids to apply, for example `signal-1,signal-2` |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `expressionindex create`

Create an expression index.

Example:

```
seqcli expressionindex create --expression "ServerName"
```

| Option | Description |
| ------ | ----------- |
| `-e`, `--expression=VALUE` | The expression to index |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `expressionindex list`

List expression indexes.

Example:

```
seqcli expressionindex list
```

| Option | Description |
| ------ | ----------- |
| `-i`, `--id=VALUE` | The id of a single expression index to list |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `expressionindex remove`

Remove an expression index from the server.

Example:

```
seqcli expressionindex -i expressionindex-2529
```

| Option | Description |
| ------ | ----------- |
| `-i`, `--id=VALUE` | The id of an expression index to remove |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `feed create`

Create a NuGet feed.

Example:

```
seqcli feed create -n 'CI' --location="https://f.feedz.io/example/ci" -u Seq --password-stdin
```

| Option | Description |
| ------ | ----------- |
| `-n`, `--name=VALUE` | A unique name for the feed |
| `-l`, `--location=VALUE` | The feed location; this may be a NuGet v2 or v3 feed URL, or a local filesystem path on the Seq server |
| `-u`, `--username=VALUE` | The username Seq should supply when connecting to the feed, if authentication is required |
| `-p`, `--password=VALUE` | A feed password, if authentication is required; note that `--password-stdin` is more secure |
|       `--password-stdin` | Read the feed password from `STDIN` |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `feed list`

List NuGet feeds.

Example:

```
seqcli feed list
```

| Option | Description |
| ------ | ----------- |
| `-n`, `--name=VALUE` | The name of the feed to list |
| `-i`, `--id=VALUE` | The id of a single feed to list |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `feed remove`

Remove a NuGet feed from the server.

Example:

```
seqcli feed remove -n CI
```

| Option | Description |
| ------ | ----------- |
| `-n`, `--name=VALUE` | The name of the feed to remove |
| `-i`, `--id=VALUE` | The id of a single feed to remove |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `feed update`

Update an existing NuGet feed.

Example:

```
seqcli feed update --json '{...}'
```

| Option | Description |
| ------ | ----------- |
|       `--json=VALUE` | The updated NuGet feed in JSON format; this can be produced using `seqcli feed list --json` |
|       `--json-stdin` | Read the updated NuGet feed as JSON from `STDIN` |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `forwarder install`

> This command is supported on **Windows** platforms only.

Install the forwarder as a Windows service.

| Option | Description |
| ------ | ----------- |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-l`, `--listen=VALUE` | Set the address `seqcli forwarder` will listen at; http://127.0.0.1:15341/ is used by default. |
| `-u`, `--username=VALUE` | The name of a Windows account to run the service under; if not specified the `NT AUTHORITY\LocalService` account will be used |
| `-p`, `--password=VALUE` | The password for the Windows account to run the service under |

### `forwarder restart`

> This command is supported on **Windows** platforms only.

Restart the forwarder Windows service.

### `forwarder run`

Listen on an HTTP endpoint and forward ingested logs to Seq.

| Option | Description |
| ------ | ----------- |
|       `--nologo` |  |
| `-l`, `--listen=VALUE` | Set the address `seqcli forwarder` will listen at; http://127.0.0.1:15341/ is used by default. |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `forwarder start`

> This command is supported on **Windows** platforms only.

Start the forwarder Windows service.

### `forwarder status`

> This command is supported on **Windows** platforms only.

Show the status of the forwarder Windows service.

### `forwarder stop`

> This command is supported on **Windows** platforms only.

Stop the forwarder Windows service.

### `forwarder truncate`

Empty the forwarder's persistent log buffer.

| Option | Description |
| ------ | ----------- |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-y`, `--confirm` | Answer [y]es when prompted to continue |

### `forwarder uninstall`

> This command is supported on **Windows** platforms only.

Uninstall the forwarder Windows service.

### `help`

Show information about available commands.

Example:

```
seqcli help search
```

| Option | Description |
| ------ | ----------- |
|       `--pre` | Show preview commands |
| `-m`, `--markdown` | Generate markdown for use in documentation |

### `index list`

List indexes.

Example:

```
seqcli index list
```

| Option | Description |
| ------ | ----------- |
| `-i`, `--id=VALUE` | The id of a single index to list |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `index suppress`

Suppress an index.

Example:

```
seqcli index suppress -i index-2191448f1d9b4f22bd32c6edef752748
```

| Option | Description |
| ------ | ----------- |
| `-i`, `--id=VALUE` | The id of an index to suppress |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `ingest`

Send log events from a file or `STDIN`.

Example:

```
seqcli ingest -i log-*.txt --json --filter="@Level <> 'Debug'" -p Environment=Test
```

| Option | Description |
| ------ | ----------- |
| `-i`, `--input=VALUE` | File(s) to ingest, including the `*` wildcard; if not specified, `STDIN` will be used |
|       `--invalid-data=VALUE` | Specify how invalid data is handled: `fail` (default) or `ignore` |
| `-p`, `--property=NAME=VALUE` | Specify name/value properties, e.g. `-p Customer=C123 -p Environment=Production` |
| `-x`, `--extract=VALUE` | An extraction pattern to apply to plain-text logs (ignored when `--json` is specified) |
|       `--json` | Read the events as JSON (the default assumes plain text) |
| `-f`, `--filter=VALUE` | Filter expression to select a subset of events |
| `-m`, `--message=VALUE` | A message to associate with the ingested events; https://messagetemplates.org syntax is supported |
| `-l`, `--level=VALUE` | The level or severity to associate with the ingested events; this will override any level information present in the events themselves |
|       `--send-failure=VALUE` | Specify how connection failures are handled: `fail` (default), `retry`, `continue`, or `ignore` |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--batch-size=VALUE` | The maximum number of events to send in each request to the ingestion endpoint; if not specified a value of `100` will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `license apply`

Apply a license to the Seq server.

Example:

```
seqcli license apply --certificate="license.txt"
```

| Option | Description |
| ------ | ----------- |
| `-c`, `--certificate=VALUE` | Certificate file; the file must be UTF-8 text |
|       `--certificate-stdin` | Read the license certificate from `STDIN` |
|       `--automatically-refresh` | If the license is for a subscription, periodically check `datalust.co` and automatically refresh the certificate when the subscription is changed or renewed |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `license show`

Shows license applied to the Seq server.

Example:

```
seqcli license show
```

| Option | Description |
| ------ | ----------- |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `log`

Send a structured log event to the server.

Example:

```
seqcli log -m 'Hello, {Name}!' -p Name=World -p App=Test
```

| Option | Description |
| ------ | ----------- |
| `-m`, `--message=VALUE` | A message to associate with the event (the default is to send no message); https://messagetemplates.org syntax is supported |
| `-l`, `--level=VALUE` | The level or severity of the event (the default is `Information`) |
| `-t`, `--timestamp=VALUE` | The event timestamp as ISO-8601 (the current UTC timestamp will be used by default) |
| `-x`, `--exception=VALUE` | Additional exception or error information to send, if any |
| `-p`, `--property=NAME=VALUE` | Specify name/value properties, e.g. `-p Customer=C123 -p Environment=Production` |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `mcp install`

Install or update the Seq MCP server for an agent.

Example:

```
seqcli mcp install --global --agent claude
```

| Option | Description |
| ------ | ----------- |
| `-g`, `--global` | Install for the current user globally; the default is to install into the current project directory |
| `-a`, `--agent=VALUE` | The agent name to install the MCP server for; the default is the generic name `agents` - known values are: claude, windsurf, vscode, copilot, qwen, gemini, zed, amazonq, and roo |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `mcp run`

Run an MCP (Model Context Protocol) server on STDIO.

| Option | Description |
| ------ | ----------- |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
|       `--debug` | Write diagnostic messages from the MCP server back through the connection |

### `metrics dimensions`

List the dimensions associated with a given metric.

Example:

```
seqcli metrics dimensions -m http.response.status_code
```

| Option | Description |
| ------ | ----------- |
| `-m`, `--metric=VALUE` | A metric name, for example `hats-sold` or `http.request.duration`; omit to list dimensions for all metrics |
| `-c`, `--count=VALUE` | The maximum number of dimensions to retrieve; the default is 30 |
|       `--start=VALUE` | ISO 8601 date/time to query from |
|       `--end=VALUE` | ISO 8601 date/time to query to |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
|       `--trace` | Enable detailed (server-side) query tracing |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `metrics dimensionvalues`

List distinct values for a metric dimension.

Example:

```
seqcli metrics dimensionvalues --accessor @Resource.service.name
```

| Option | Description |
| ------ | ----------- |
| `-d`, `--accessor=VALUE` | The dimension accessor, e.g. `cpu.mode` |
| `-c`, `--count=VALUE` | The maximum number of dimensions to retrieve; the default is 30 |
|       `--start=VALUE` | ISO 8601 date/time to query from |
|       `--end=VALUE` | ISO 8601 date/time to query to |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--native` | Print output using Seq's native value syntax (ideal for agent usage) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
|       `--trace` | Enable detailed (server-side) query tracing |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `metrics search`

List available metric definitions.

Example:

```
seqcli metrics search -f "@Resource.service.name = 'proxy'" -c 512
```

| Option | Description |
| ------ | ----------- |
| `-f`, `--filter=VALUE` | A filter to apply to the search, including metric name/description text in double quotes, for example `"cpu" and Host = 'xmpweb-01.example.com'` |
| `-g`, `--group=VALUE` | Group key for metric definition breakdown; this argument can be used multiple times |
| `-c`, `--count=VALUE` | The maximum number of metric definitions to retrieve; the default is 30 |
|       `--start=VALUE` | ISO 8601 date/time to query from |
|       `--end=VALUE` | ISO 8601 date/time to query to |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
|       `--trace` | Enable detailed (server-side) query tracing |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `node health`

Probe a Seq node's `/health` endpoint, and print the returned HTTP status code, or 'Unreachable' if the endpoint could not be queried; note that no API key is required.

Example:

```
seqcli node health -s https://seq-2.example.com
```

| Option | Description |
| ------ | ----------- |
|       `--wait-until-healthy` | Wait until the node returns a status of healthy |
|       `--timeout=VALUE` | The execution timeout in milliseconds |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `node list`

List nodes in the Seq cluster.

Example:

```
seqcli node list --json
```

| Option | Description |
| ------ | ----------- |
| `-n`, `--name=VALUE` | The name of the cluster node to list |
| `-i`, `--id=VALUE` | The id of a single cluster node to list |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `print`

Pretty-print events in CLEF/JSON format, from a file or `STDIN`.

Example:

```
seqcli print -i log-20201028.clef
```

| Option | Description |
| ------ | ----------- |
| `-i`, `--input=VALUE` | CLEF file to read, including the `*` wildcard; if not specified, `STDIN` will be used |
| `-f`, `--filter=VALUE` | Filter expression to select a subset of events |
|       `--template=VALUE` | Specify an output template to control plain text formatting |
|       `--invalid-data=VALUE` | Specify how invalid data is handled: `fail` (default) or `ignore` |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `profile create`

Create or replace a connection profile.

Example:

```
seqcli profile create -n Production -s https://seq.example.com -a th15ISanAPIk3y
```

| Option | Description |
| ------ | ----------- |
| `-n`, `--name=VALUE` | The name of the connection profile |
| `-s`, `--server=VALUE` | The URL of the Seq server |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server, if required |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `profile list`

List connection profiles.

Example:

```
seqcli profile list
```

| Option | Description |
| ------ | ----------- |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `profile remove`

Remove a connection profile.

Example:

```
seqcli profile remove -n Production
```

| Option | Description |
| ------ | ----------- |
| `-n`, `--name=VALUE` | The name of the connection profile to remove |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `query`

Execute a query and receive results in CSV, JSON, or native format.

Example:

```
seqcli query -q "select count(*) from stream group by @Level" --start="2018-02-28T13:00Z"
```

| Option | Description |
| ------ | ----------- |
| `-q`, `--query=VALUE` | The Seq query to execute |
|       `--start=VALUE` | ISO 8601 date/time to query from |
|       `--end=VALUE` | ISO 8601 date/time to query to |
|       `--signal=VALUE` | A signal expression or list of intersected signal ids to apply, for example `signal-1,signal-2` |
|       `--timeout=VALUE` | The execution timeout in milliseconds |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--native` | Print output using Seq's native value syntax (ideal for agent usage) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
|       `--trace` | Enable detailed (server-side) query tracing |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `retention create`

Create a retention policy.

Example:

```
seqcli retention create --after 30d --data-source stream --delete-all
```

| Option | Description |
| ------ | ----------- |
|       `--after=VALUE` | A duration after which the policy will delete events, e.g. `7d` |
|       `--data-source=VALUE` | The data source to delete records from (`stream` for log events and traces, or `series` for metrics); defaults to `stream` |
|       `--delete-all` | The policy should delete all records in the target data source after the specified duration |
|       `--delete=VALUE` | A signal expression identifying events that should be deleted; not supported by the `series` data source |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `retention list`

List retention policies.

Example:

```
seqcli retention list
```

| Option | Description |
| ------ | ----------- |
| `-i`, `--id=VALUE` | The id of a single retention policy to list |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `retention remove`

Remove a retention policy from the server.

Example:

```
seqcli retention remove -i retentionpolicy-17
```

| Option | Description |
| ------ | ----------- |
| `-i`, `--id=VALUE` | The id of a single retention policy to remove |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `retention update`

Update an existing retention policy.

Example:

```
seqcli retention update --json '{...}'
```

| Option | Description |
| ------ | ----------- |
|       `--json=VALUE` | The updated retention policy in JSON format; this can be produced using `seqcli retention list --json` |
|       `--json-stdin` | Read the updated retention policy as JSON from `STDIN` |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `sample ingest`

Log sample events into a Seq instance.

Example:

```
seqcli sample ingest
```

| Option | Description |
| ------ | ----------- |
| `-y`, `--confirm` | Answer [y]es when prompted to continue |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--quiet` | Don't echo ingested events to `STDOUT` |
|       `--setup` | Configure sample dashboards, signals, users, and so on before starting ingestion |
|       `--simulations=VALUE` | Number of concurrent simulations to run; the default runs a single simulation |
|       `--batch-size=VALUE` | The maximum number of events to send in each request to the ingestion endpoint; if not specified a value of `100` will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `sample setup`

Configure a Seq instance with sample dashboards, signals, users, and so on.

Example:

```
seqcli sample setup
```

| Option | Description |
| ------ | ----------- |
| `-y`, `--confirm` | Answer [y]es when prompted to continue |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `search`

Retrieve log events that match a given filter.

Example:

```
seqcli search -f "@Exception like '%TimeoutException%'" -c 30
```

| Option | Description |
| ------ | ----------- |
| `-f`, `--filter=VALUE` | A filter to apply to the search, for example `Host = 'xmpweb-01.example.com'` |
| `-c`, `--count=VALUE` | The maximum number of events to retrieve; the default is 1 |
|       `--column=VALUE` | A column to display preceding each event's message; any Seq expression can be supplied, for example `OrderId`, `@SpanKind`, or `@Resource.service.name`; this argument can be used multiple times, adding columns in order; applies to plain-text output only |
|       `--no-signal-columns` | Do not show columns associated with the specified signal expression |
|       `--start=VALUE` | ISO 8601 date/time to query from |
|       `--end=VALUE` | ISO 8601 date/time to query to |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--native` | Print output using Seq's native value syntax (ideal for agent usage) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
|       `--signal=VALUE` | A signal expression or list of intersected signal ids to apply, for example `signal-1,signal-2` |
|       `--request-timeout=VALUE` | The time allowed for retrieving each page of events, in milliseconds; the default is 100000 |
|       `--trace` | Enable detailed (server-side) query tracing |
|       `--no-websockets` | Do not use WebSocket-driven streaming searches |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `setting apply`

Change a batch of runtime-configurable server settings together.

Example:

```
seqcli setting apply -p InstanceTitle=Production -f OpenIdConnectClientSecret=secret.txt
```

| Option | Description |
| ------ | ----------- |
| `-p`, `--property=NAME=VALUE` | Specify setting names and values, e.g. `-p InstanceTitle=Production -p BackupsToKeep=3`; an empty value clears the setting |
| `-f`, `--from-file=NAME=VALUE` | Read setting values from UTF-8 text files, e.g. `-f OpenIdConnectClientSecret=secret.txt` |
|       `--from-stdin=VALUE` | Read the value of the named setting from `STDIN`, e.g. `--from-stdin=OpenIdConnectClientSecret` |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `setting clear`

Clear a runtime-configurable server setting.

| Option | Description |
| ------ | ----------- |
| `-n`, `--name=VALUE` | The setting name, for example `OpenIdConnectClientSecret` |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `setting names`

Print the names of all supported settings.

### `setting set`

Change a runtime-configurable server setting.

| Option | Description |
| ------ | ----------- |
| `-n`, `--name=VALUE` | The setting name, for example `OpenIdConnectClientSecret` |
| `-v`, `--value=VALUE` | The setting value, comma-separated if multiple values are accepted |
|       `--value-stdin` | Read the value from `STDIN` |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `setting show`

Print the current value of a runtime-configurable server setting.

| Option | Description |
| ------ | ----------- |
| `-n`, `--name=VALUE` | The setting name, for example `OpenIdConnectClientSecret` |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `signal create`

Create a signal.

Example:

```
seqcli signal create -t 'Exceptions' -f "@Exception is not null"
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | A title for the signal |
|       `--description=VALUE` | A description for the signal |
| `-f`, `--filter=VALUE` | Filter to associate with the signal |
| `-c`, `--column=VALUE` | Column to associate with the signal; this argument can be used multiple times |
|       `--group=VALUE` | An explicit group name to associate with the signal; the default is to infer the group from the filter |
|       `--no-group` | Specify that no group should be inferred; the default is to infer the group from the filter |
|       `--protected` | Specify that the signal is editable only by administrators |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `signal import`

Import signals in newline-delimited JSON format.

Example:

```
seqcli signal import -i ./Exceptions.json
```

| Option | Description |
| ------ | ----------- |
|       `--merge` | Update signals that have ids matching those in the imported data; the default is to always create new signals |
| `-i`, `--input=VALUE` | File to import; if not specified, `STDIN` will be used |
| `-o`, `--owner=VALUE` | The id of the user to import signals for; by default, shared signals are imported |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `signal list`

List available signals.

Example:

```
seqcli signal list
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | The title of the signal(s) to list |
| `-i`, `--id=VALUE` | The id of a single signal to list |
| `-o`, `--owner=VALUE` | The id of the user to list signals for; by default, shared signals are listed |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `signal remove`

Remove a signal from the server.

Example:

```
seqcli signal remove -t 'Test Signal'
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | The title of the signal(s) to remove |
| `-i`, `--id=VALUE` | The id of a single signal to remove |
| `-o`, `--owner=VALUE` | The id of the user to remove signals for; by default, shared signals are removed |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `signal update`

Update an existing signal.

Example:

```
seqcli signal update --json '{...}'
```

| Option | Description |
| ------ | ----------- |
|       `--json=VALUE` | The updated signal in JSON format; this can be produced using `seqcli signal list --json` |
|       `--json-stdin` | Read the updated signal as JSON from `STDIN` |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `skills install`

Install or update Seq agent skills.

Example:

```
seqcli skills install --global --agent claude
```

| Option | Description |
| ------ | ----------- |
| `-g`, `--global` | Install skills to the agent's user-level directory (e.g. `~/.{agent}/skills`); the default is to install locally, in `./.{agent}/skills` |
| `-a`, `--agent=VALUE` | The agent name to install skills for; the default is the generic name `agents` |

### `tail`

Stream log events matching a filter.

| Option | Description |
| ------ | ----------- |
| `-f`, `--filter=VALUE` | An optional server-side filter to apply to the stream, for example `@Level = 'Error'` |
|       `--column=VALUE` | A column to display preceding each event's message; any Seq expression can be supplied, for example `OrderId`, `@SpanKind`, or `@Resource.service.name`; this argument can be used multiple times, adding columns in order; applies to plain-text output only |
|       `--no-signal-columns` | Do not show columns associated with the specified signal expression |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--native` | Print output using Seq's native value syntax (ideal for agent usage) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
|       `--signal=VALUE` | A signal expression or list of intersected signal ids to apply, for example `signal-1,signal-2` |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `template export`

Export entities into template files.

Example:

```
seqcli template export -o ./Templates
```

| Option | Description |
| ------ | ----------- |
| `-o`, `--output=VALUE` | The directory in which to write template files; the directory must exist; any existing files with names matching the exported templates will be overwritten; the default is `.` |
| `-i`, `--include=VALUE` | The id of a signal, dashboard, saved query, workspace, or retention policy to export; this argument may be specified multiple times; the default is to export all shared entities |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `template import`

Import entities from template files.

Example:

```
seqcli template import -i ./Templates
```

| Option | Description |
| ------ | ----------- |
| `-i`, `--input=VALUE` | The directory from which to read the set of `.template` files; the default is `.` |
|       `--state=VALUE` | The path of a file which will persist a mapping of template names to the ids of the created entities on the target server, avoiding duplicates when multiple imports are performed; by default, `import.state` in the input directory will be used |
|       `--merge` | For templates with no entries in the `.state` file, first check for existing entities with matching names or titles; does not support merging of retention policies |
| `-g`, `--arg=NAME=VALUE` | Template arguments, e.g. `-g ownerId=user-314159` |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `trace`

Display a trace as a tree of spans.

Example:

```
seqcli trace -i 7d4dedcc73b18e449e0e4ea08cbe346d --column @SpanId --logs
```

| Option | Description |
| ------ | ----------- |
| `-i`, `--id=VALUE` | The id of the trace to display |
|       `--column=VALUE` | A column to display preceding each event's message; any Seq expression can be supplied, for example `OrderId`, `@SpanKind`, or `@Resource.service.name`; this argument can be used multiple times, adding columns in order |
|       `--logs` | Include log events in the trace, in addition to spans |
|       `--exceptions` | Include exception details, where present |
|       `--span-id=VALUE` | The id of a span within the trace; when specified, only the subtree rooted at this span is shown |
|       `--json` | Print the trace as a single JSON document, with spans and log events nested under their parents (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `user create`

Create a user.

Example:

```
seqcli user create -n alice -d 'Alice Example' -r 'User (read/write)' --password-stdin
```

| Option | Description |
| ------ | ----------- |
| `-n`, `--name=VALUE` | A unique username for the user |
| `-d`, `--display-name=VALUE` | A long-form name to aid in identifying the user |
| `-f`, `--filter=VALUE` | A view filter that limits the events visible to the user |
| `-r`, `--role=VALUE` | The title of a role that grants the user permissions on the server; if not specified, the default new user role will be assigned |
| `-e`, `--email=VALUE` | The user's email address (enables a Gravatar image for the user) |
| `-p`, `--password=VALUE` | An initial password for the user, if username/password authentication is in use; note that `--password-stdin` is more secure |
|       `--password-stdin` | Read the initial password for the user from `STDIN`, if username/password authentication is in use |
|       `--no-password-change` | Don't force the user to change their password at next login |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `user list`

List users.

Example:

```
seqcli user list
```

| Option | Description |
| ------ | ----------- |
| `-n`, `--name=VALUE` | The username of the user(s) to list |
| `-i`, `--id=VALUE` | The id of a single user to list |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `user remove`

Remove a user from the server.

Example:

```
seqcli user remove -n alice
```

| Option | Description |
| ------ | ----------- |
| `-n`, `--name=VALUE` | The username of the user(s) to remove |
| `-i`, `--id=VALUE` | The id of a single user to remove |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `user update`

Update an existing user.

Example:

```
seqcli user update --json '{...}'
```

| Option | Description |
| ------ | ----------- |
|       `--json=VALUE` | The updated user in JSON format; this can be produced using `seqcli user list --json` |
|       `--json-stdin` | Read the updated user as JSON from `STDIN` |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `version`

Print the current executable version.

### `view create`

Create a metrics view.

Example:

```
seqcli view create -t 'API' -g '@Scope.name' -f "@Resource.service.name = 'seq_cafe_web'"
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | A title for the view |
|       `--description=VALUE` | A description for the view |
| `-f`, `--filter=VALUE` | Expression filter to associate with the view |
| `-g`, `--group=VALUE` | Group key expression to associate with the view; this argument can be used multiple times |
|       `--protected` | Specify that the view is editable only by administrators |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `view list`

List available metrics views.

Example:

```
seqcli view list
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | The title of the view(s) to list |
| `-i`, `--id=VALUE` | The id of a single view to list |
| `-o`, `--owner=VALUE` | The id of the user to list views for; by default, shared views are listed |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `view remove`

Remove a metrics view from the server.

Example:

```
seqcli view remove -t 'Test View'
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | The title of the view(s) to remove |
| `-i`, `--id=VALUE` | The id of a single view to remove |
| `-o`, `--owner=VALUE` | The id of the user to remove views for; by default, shared views are removed |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `view update`

Update an existing metrics view.

Example:

```
seqcli view update --json '{...}'
```

| Option | Description |
| ------ | ----------- |
|       `--json=VALUE` | The updated view in JSON format; this can be produced using `seqcli view list --json` |
|       `--json-stdin` | Read the updated view as JSON from `STDIN` |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `workspace create`

Create a workspace.

Example:

```
seqcli workspace create -t 'My Workspace' -c signal-314159 -c dashboard-628318
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | A title for the workspace |
|       `--description=VALUE` | A description for the workspace |
| `-c`, `--content=VALUE` | The id of a dashboard, signal, saved query, or view to include in the workspace |
|       `--protected` | Specify that the workspace is editable only by administrators |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `workspace list`

List available workspaces.

Example:

```
seqcli workspace list
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | The title of the workspace(s) to list |
| `-i`, `--id=VALUE` | The id of a single workspace to list |
| `-o`, `--owner=VALUE` | The id of the user to list workspaces for; by default, shared workspaces are listed |
|       `--json` | Print output in newline-delimited JSON (the default is plain text) |
|       `--no-color` | Don't colorize text output |
|       `--force-color` | Force redirected output to have ANSI color (unless `--no-color` is also specified) |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |

### `workspace remove`

Remove a workspace from the server.

Example:

```
seqcli workspace remove -t 'My Workspace'
```

| Option | Description |
| ------ | ----------- |
| `-t`, `--title=VALUE` | The title of the workspace(s) to remove |
| `-i`, `--id=VALUE` | The id of a single workspace to remove |
| `-o`, `--owner=VALUE` | The id of the user to remove workspaces for; by default, shared workspaces are removed |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

### `workspace update`

Update an existing workspace.

Example:

```
seqcli workspace update --json '{...}'
```

| Option | Description |
| ------ | ----------- |
|       `--json=VALUE` | The updated workspace in JSON format; this can be produced using `seqcli workspace list --json` |
|       `--json-stdin` | Read the updated workspace as JSON from `STDIN` |
| `-s`, `--server=VALUE` | The URL of the Seq server; by default the `connection.serverUrl` config value will be used |
| `-a`, `--apikey=VALUE` | The API key to use when connecting to the server; by default the `connection.apiKey` config value will be used |
|       `--profile=VALUE` | A connection profile to use; by default the `connection.serverUrl` and `connection.apiKey` config values will be used |
|       `--storage=VALUE` | The folder where `SeqCli.json` and other data will be stored; falls back to `SEQCLI_STORAGE_PATH` from the environment, then the `seqcli forwarder` service's configured storage path (Windows only), then the current user's home directory |

## Extraction patterns

The `seqcli ingest` command can be used for parsing plain text logs into structured log events.

```shell
seqcli ingest -x "{@t:timestamp} [{@l:level}] {@m:*}{:n}{@x:*}"
```

The `-x` argument above is an _extraction pattern_ that will parse events like:

```
2018-02-21 13:29:00.123 +10:00 [ERR] The operation failed
System.DivideByZeroException: Attempt to divide by zero
  at SomeClass.SomeMethod()
```

### Syntax

Extraction patterns have a simple high-level syntax:

 * Text that appears in the pattern is matched literally - so a pattern like `Hello, world!` will match logging statements that are made up of this greeting only,
 * Text between `{curly braces}` is a _match expression_ that identifies a part of the event to be extracted, and
 * Literal curly braces are escaped by doubling, so `{{` will match the literal text `{`, and `}}` matches `}`.
 
Match expressions have the form:

```
{name:matcher}
```

Both the name and matcher are optional, but either one or the other must be specified. Hence `{@t:timestamp}` specifies a name of `@t` and value `timestamp`, `{IPAddress}` specifies a name only, and `{:n}` a value only (in this case the built-in newline matcher).

The _name_ is the property name to be extracted; there are four built-in property names that get special handling:

 * `@t` - the event's timestamp
 * `@m` - the textual message associated with the event
 * `@l` - the event's level
 * `@x` - the exception or backtrace associated with the event
 
Other property names are attached to the event payload, so `{Elapsed:dec}` will extract a property called `Elapsed`, using the `dec` decimal matcher.

Match expressions with no name are consumed from the input, but are not added to the event payload.

### Matchers

Matchers identify chunks of the input event.

Different matchers are needed so that a piece of text like `200OK` can be separated into separate properties, i.e. `{StatusCode:nat}{Status:alpha}`. Here, the `nat` (natural number) matcher also coerces the result into a numeric value, so that it is attached to the event payload numerically as `200` instead of as the text `"200"`.

There are three kinds of matchers:

 * Matchers like `alpha` and `nat` are built-in _named_ matchers.
 * The special matchers `*`, `**` and so-on, are _non-greedy content_ matchers; these will match any text up until the next pattern element matches (`*`), the next two elements match, and so-on. We saw this in action with the `{@m:*}{:n}` elements in the example - the message is all of the text up until the next newline.
 * More complex _compound_ matchers are described using a sub-expression. These are prefixed with an equals sign `=`, like `{Phone:={:nat}-{:nat}-{:nat}}`. This will extract chunks of text like `123-456-7890` into the `Phone` property.

| Matcher | Description | Example |
|---|---|---|
| `*`, `**`, ... | Non-greedy content | |
| `alpha` | One or more letters | `Abc` |
| `alphanum` | One or more letters or numbers | `a1b2` |
| `dec` | A decimal number | `12.345` |
| `ident` | A C-style identifier  | `countOfMatches` |
| `int` | An integer | `-123` |
| `iso8601dt` | An ISO-8601 date-time | `2020-01-28T13:50:01.123` |
| `level` | A logging level name | `INF` |
| `line` | Any single-line content | `one line!` |
| `n` | A newline character or sequence | |
| `nat` | A nonnegative number | `123` |
| `s` | One or more space or tab characters | ` ` |
| `serilogdt` | A datetime in the default Serilog file logging format | `2020-01-28 13:50:01.123 +10:00` |
| `syslogdt` | A datetime in syslog format | `Dec  8 09:12:13` |
| `t` | A single tab character | `	` |
| `timestamp` | A datetime in any recognized format | |
| `token` | Any sequence of non-whitespace characters | `1+x$3` |
| `trailingident` | Multiline content with indented trailing lines | |
| `unixdt` | A datetime in Unix time format supporting seconds (10-digit) or milliseconds (12-digit) | `1608694199.999` |
| `w3cdt` | A W3C log format date/time pair | `2019-04-02 05:18:01` |

### Processing

Extraction patterns are processed from left to right. When the first non-matching pattern is encountered, extraction stops; any remaining text that couldn't be matched will be attached to the resulting event in an `@unmatched` property.

Multi-line events are handled by looking for lines that start with the first element of the extraction pattern to be used. This works well if the first line of each event begins with something unambiguous like an `iso8601dt` timestamp; if the lines begin with less specific syntax, the first few elements of the extraction pattern might be grouped to identify the start of events more accurately:

```
{:=[{@t} {@l}]} {@m:*}
```

Here the literal text `[`, a timestamp token, adjacent space ` `, level and closing `]` are all grouped so that they constitute a single logical pattern element to identify the start of events.

When logs are streamed into `seqcli ingest` in real time, a 10 ms deadline is applied, within which any trailing lines that make up the event must be received.

### Examples

#### Tail systemd logs

```shell
journalctl -f -n 0 |
  seqcli ingest -x "{@t:syslogdt} {host} {ident:*}: {@m:*}{:n}" --invalid-data=ignore
```

#### Tail `/var/log/syslog`

```shell
tail -c 0 -F /var/log/syslog |
  seqcli ingest -x "{@t:syslogdt} {host} {ident:*}: {@m:*}{:n}"
```

#### Ingest an IIS/W3C web server log

This example ingests log files in the format:

```shell
#Fields: date time s-ip cs-method cs-uri-stem cs-uri-query s-port cs-username c-ip cs(User-Agent) 
cs(Referer) sc-status sc-substatus sc-win32-status sc-bytes cs-bytes time-taken
```

The extraction pattern is wrapped in the example for display purposes, and must appear all in one string argument when invoked.

```shell
seqcli ingest -i http.log --invalid-data=ignore -x "{@t:w3cdt} {ServerIP} {@m:={Method} {RequestPath}} 
{Query} {Port:nat} {Username} {ClientIP} {UserAgent} {Referer} {StatusCode:nat} {Substatus:nat} 
{Win32Status:nat} {ResponseBytes:nat} {RequestBytes:nat} {Elapsed}{:n}"
```

A nested `{@m:=` pattern is used to collect a substring of the log line for display as the event's message.

## Updating entities

The `seqcli * update` family of commands make it possible to perform arbitrary updates to many complex entity types.

The `update` commands, like `seqcli signal update` shown in the example below, receive an updated JSON representation of an
entity via `STDIN`.

This works particularly well with tools like `jq` and modern shells with native JSON support, such as PowerShell:

```
PS > $warnings = (seqcli signal list -i signal-m33302 --json | ConvertFrom-Json)

PS > $warnings.Title                                                                                                                
Warnings

PS > $warnings.Title = "Alarms"

PS > (echo $warnings | ConvertTo-Json) | seqcli signal update --json-stdin        

PS > seqcli signal list -i signal-m33302 --json                                 
{"Title": "Alarms", "Description": "Automatically created", "Filters": [{"De...
```

## Store-and-forward ingestion proxy

The `seqcli forwarder` family of commands provide simple, durable ingestion buffering for occasionally-connected and
intermittently-disconnected systems. The forwarder implements the Seq ingestion API, so applications that write
directly to Seq can instead write to the forwarder, which will persist data locally until it can be sent to the
destination Seq server.

> [!NOTE]
> 
> Forwarder is designed for local use in isolated environments &mdash; for example, locally on a firewalled machine, or
> within a secured container network.
> 
> The forwarder HTTP API does not authenticate incoming requests. By default, only the ingestion endpoint is exposed,
> but if you opt into additional APIs such as the ingestion log, ensure the API is not reachable externally. Even in the
> default configuration, be aware that clients may trigger disk space exhaustion and other issues by sending
> excessive or maliciously-crafted ingestion traffic.

### Running the forwarder

To start a forwarder instance at the terminal, listening on port 5341 and forwarding to `seq.example.com`, run:

```shell
seqcli forwarder run --listen http://127.0.0.1:5341 -s https://seq.example.com
```

You can test your forwarder using the `seqcli log` command:

```shell
seqcli log -m Test -s http://127.0.0.1:5341
```

If forwarding is successful, the event will appear in the target Seq instance within a few seconds. If it isn't,
and `seqcli log` didn't report an error, run through these troubleshooting steps:

 1. Read the output of the `seqcli forwarder run` command: are the paths and URLs in there the ones you expect?
 2. Check the destination Seq server's ingestion log; if the payload is being rejected by Seq, its likely you need to configure an API key for the forwarder's outbound connections, or API key forwarding (see below).
 3. Check the forwarder's log file; this will be in the `SeqCli/Logs` subdirectory of the forwarder's storage path, which will be your user's home directory unless you overrode it with `--storage` or `SEQCLI_STORAGE_PATH`.
 4. Enable the forwarder's ingestion log temporarily, ensuring this isn't accessible to untrusted callers.

### The forwarder's ingestion log

The ingestion log records ingestion issues in a short in-memory buffer, so repetitive ingestion issues don't chew up
disk space. The ingestion log may contain fragments of event data so it's not enabled by default; you can turn it on
with:

```shell
SEQCLI_FORWARDER_DIAGNOSTICS_EXPOSEINGESTIONLOG=True seqcli forwarder run <other args>
```

The log can be retrieved by pointing `seqcli` at the forwarder:

```shell
seqcli diagnostics ingestionlog -s http://127.0.0.1:5341
```

If the ingestion log contains relevant entries but doesn't include enough information to track down the issue, you
can opt in to showing even more information with `SEQCLI_FORWARDER_DIAGNOSTICS_INGESTIONLOGSHOWDETAIL=True`.

### Configuring the forwarder

The forwarder reads its configuration from the environment and the `SeqCli.json` file. Run `seqcli config` to view
all of the supported `forwarder.*` (`SEQCLI_FORWARDER_*`) settings.

Locally buffered events are stored in the `SeqCli/Buffer` subdirectory of the directory containing `SeqCli.json`. By 
default, this will be your user account's home folder.

To change the location of the `SeqCli.json` config file and local buffers, specify the `--storage` argument
or set the `SEQCLI_STORAGE_PATH` environment variable when configuring and running the forwarder.

### Connection authentication and API key forwarding

When connecting to Seq, `seqcli forwarder` will ignore any API keys attached to incoming payloads, and instead use the server URL 
and API key stored in `SeqCli.json`, in the `SEQCLI_CONNECTION_*` environment variables, or passed on 
the `forwarder run` command line.

To use the API keys from incoming payloads instead, set `forwarder.useApiKeyForwarding` or `SEQCLI_FORWARDER_USEAPIKEYFORWARDING`
to `True`.

> [!WARNING]
> 
> In order for durable buffering to work, `seqcli forwarder` needs to store the incoming API keys in its local buffer
> storage.
> 
> On Windows, these will be encrypted using machine-scoped DPAPI by default, and on other platforms they'll be saved
> as plain text. To perform encryption of stored API keys, supply shell scripts in the `encryption.encryptor` and
> `encryption.decryptor` (`SEQCLI_ENCRYPTION_ENCRYPTOR` and `SEQCLI_ENCRYPTION_DECRYPTOR`) configuration entries. The scripts
> will need to process data on `STDIN` and `STDOUT`: you can verify their effects by examining the `api.key` files stored
> in subdirectories of `SeqCli/Buffer`.

### Windows service installation

On Windows it's possible to install the forwarder as a service, using the `seqcli forwarder install` command. Pass
a directory to make readable by the service in the `--storage` argument when installing the it. Make sure this directory
is also passed in `--storage` when configuring the forwarder.
