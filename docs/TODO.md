# Follow-ups

## Bugs that no fleet hits yet

- **Two machines can publish one redirect hostname.** Validation checks
  redirects within one machine only. DNS derived from `published_hostnames`
  then gets two conflicting records.
- **A declared artifact named `fleet.toml` overwrites the library's.**
  `write_all` does not compare the names.
- **A machine with IPv4 and IPv6 in two stack outputs fails.** strabs-iac
  exports `droplet_ipv4` and `droplet_ipv6` as two maps. Two sources that
  declare one machine raise `MachineAddressDeclaredTwice`. The fix is a source
  that joins two outputs by machine name.

## Worth doing

- **`machine ... --all` prints each failure twice.** `MachineActionFailed`
  repeats the summary line. Signal the failure by exit code alone.
- **`registry_auth.transform_for(host)`.** Each consumer now writes
  `functools.partial(registry_auth.pull_auth, registry_host=HOST)`.
- **`Source.resolve` does not accept a `None` runner.** `source.Declared` does
  not use the runner, but `ty` rejects `None`. `pulumi_stack.Output` needs a
  runner, so it needs a new fault for `None`.
- **`secrets rotate` and `secrets list`.** dulliac has both.

## Only if a consumer asks

- **`Artifact.render` takes one `ResolvedFleet`.** Both real renderers use
  only the `Fleet`, so each consumer writes a one-line adapter.
- **Two names for each component.** dulliac has a `name` and a `scroll`.
  `components.Component` has one name. A dulliac port needs a second field.
- **Optional `fleet.toml` keys.** golemctl reads `ssh_port`, `ssh_args`,
  `token_file` and `remote_port`. No consumer sets them.
- **A generic command address source.** No consumer needs one.

## Cleanups

- **The ssh account is declared twice:** `inventory.SSH_ACCOUNT` and
  `ssh.ACCOUNT`. A shared constant must not make `outputs` import `operations`.
- **`refresh.check_exit_code` and `refresh.store_secrets` are presentation.**
  Move them to `cli/secrets_commands.py`.

## Leave as is

- **`keys.ENVIRONMENT_VARIABLE` and `keys.FILE_MODE`.** Each other name is
  worse.
- **`hostnames.Empty`.** The fleet package raises and catches it, so nobody
  sees the bare name.
