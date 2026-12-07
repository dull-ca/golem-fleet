# golem-fleet

Declare your machines and the components on them. golem-fleet validates the
fleet, writes `fleet.toml` and the cloud-config, and drives `golemctl`. It
provisions nothing and imports no cloud SDK.

```
uv add golem-fleet
```

## Declare a fleet

```python
from golem_fleet.addresses import source
from golem_fleet.cli import main
from golem_fleet.cli.program import FleetProgram
from golem_fleet.fleet import components, machines, placements

fleet = placements.Builder()
fleet.place(
    machines.Machine("web-01"),
    components.service("Docs", hostnames=["docs.example.com"]),
    components.workload("Metrics"),
)

PROGRAM = FleetProgram(
    fleet=fleet.fleet(),
    addresses=(source.Declared({"web-01": "203.0.113.10"}),),
    program_name="example",
)

if __name__ == "__main__":
    main.main(PROGRAM)
```

- `addresses=` also takes `pulumi_stack.Output("droplet_ipv4")`.
- `artifacts=` adds the files your repository renders, for example
  `Placement.emet`.
- To add your own commands, extend `application.build(PROGRAM)`, then call
  `main.run(PROGRAM, app)`.

## Commands

| command | result |
|---|---|
| `example fleet plan` | shows what an apply would change |
| `example fleet plan --detail` | expands each group, one item per line, with content ids |
| `example fleet plan --against-host` | also compares with what each host has now |
| `example fleet apply` | applies the fleet to every machine |
| `example fleet apply --hosts web-01` | applies to only the named hosts |
| `example fleet status` | shows what each machine runs |
| `example placement` | shows what runs where, with each address |

- Each `fleet` command writes `generated/` first.
- `plan`, `apply` and `status` read the fleet key from `GOLEM_SECRET_KEY`.
- golemctl gets each option that golem-fleet does not know. `--json` works on
  all three verbs.
- `--help` lists the rest: `machine` acts on one machine, and `secrets` and
  `ovh` are also there.

## Develop

```
devenv shell
check
```

`check` runs `ruff format --check`, `ruff check`, `ty check` and `pytest`. CI
runs the same checks on each push.

To release, run `release` on `main` inside `devenv shell`. It reads the version
from the commit types and asks you to confirm. Then it pushes the release
commit and the tag, and waits while CI publishes to PyPI.

```
release
```

## Read next

- [docs/design.md](https://github.com/dull-ca/golem-fleet/blob/main/docs/design.md):
  where to start reading, the boundaries, the source rules, and what is
  absent on purpose.
- [docs/TODO.md](https://github.com/dull-ca/golem-fleet/blob/main/docs/TODO.md):
  follow-ups.

## License

AGPL-3.0-only
