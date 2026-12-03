# Installation

Laravel V requires a recent V compiler and a working SQLite toolchain. The
example application boots from `main.v` and serves on port 8080.

## Requirements

- V 0.5.2 or newer
- SQLite amalgamation installed for your V toolchain
- A C compiler supported by V

## Create a project

Linux and macOS:

```sh
curl -fsSL https://raw.githubusercontent.com/laravel-v/laravel/main/install.sh | bash -s -- my-app
```

Windows (PowerShell):

```powershell
$s = (Invoke-WebRequest https://raw.githubusercontent.com/laravel-v/laravel/main/install.ps1).Content
& ([scriptblock]::Create($s)) my-app
```

From a source checkout, the artisan CLI can also scaffold a project:

```sh
v run . new my-app
```

## Getting started

Clone the repository, install the SQLite dependency if needed, and run the app:

```sh
git clone https://github.com/laravel-v/laravel.git
cd laravel
v run .
```

## Configuration

Routes live in `routes/web.v`, providers in `app/providers`, and models in
`app/models`. Services are registered explicitly rather than through globals.

## Testing

Run the suite with `v test tests/`. The comprehensive test file exercises every
public service and helper in the framework.
