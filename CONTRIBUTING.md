# Contributing

Thanks for improving Herdr Project-Program Rename.

## Development

Requirements: Bash, `jq`, Git, Bats, and optionally fish, zsh, and ShellCheck.

Run the full local check before opening a pull request:

```sh
make check
```

Keep changes focused, add a Bats regression test for behavioral changes, and do
not commit plugin state or local shell configuration.
