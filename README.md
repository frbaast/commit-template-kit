# commit-template-kit

A small commit-message template for repositories that want predictable scopes without a full hook framework. It installs `.gitmessage` into the local Git config and ships a checker for the first line.

## Why this exists
- Keeps commit subjects consistent across a small team.
- Makes scope choices visible while editing the message.
- Works with plain Git and POSIX shell tools.
- Avoids network installs or global hooks.

## What it does
- Installs a local `commit.template` pointing at `.gitmessage`.
- Validates `<type>(<scope>): <summary>` subjects.
- Rejects unknown scopes from `config/commit-scopes.txt`.
- Ignores comment lines and blank lines at the top.
- Prints the expected format on failure.

## Usage
```sh
./bin/install-commit-template.sh
git commit
```
The installer writes the template under `.git/commit-template` and sets `commit.template` for the current repository. Running it again is safe.

Validate a saved message:
```sh
./bin/check-commit-msg.sh .git/COMMIT_EDITMSG
```

## Edge cases
- A missing message file exits with status 2.
- Empty or comment-only messages exit with status 1.
- Scopes are case-sensitive and limited to the list in `config/commit-scopes.txt`.
- Subject lines must stay at or below 72 characters and cannot end with a period.
- The checker reads only the first non-comment line.

## Caveats
This is a local template and checker, not a shared server-side policy. It does not install hooks automatically, and it does not rewrite existing history. Teams that need enforcement across clones should call the checker from their own hook.

## Tests
```sh
./tests/run-tests.sh
```
The suite uses temporary directories and a throwaway Git repository.
