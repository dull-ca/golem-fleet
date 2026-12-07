# Design

## Where to start

- `fleet/components.py`, `fleet/placements.py` and `fleet/machines.py` hold the
  domain and the five rules that a fleet must obey.
- `outputs/files.py` writes the generated files.
- `execution/ports.py` holds the `Runner` port, the one seam to a subprocess.
- The rest is edges: CLI wiring, the OVH driver, secrets and ssh operations.

## Boundaries

- A `Fleet` holds no addresses. Addresses arrive at render time from
  `addresses=`. Thus a fleet validates with no tool and no network.
- golem-fleet renders only formats that another tool fixes. golemctl fixes
  `fleet.toml`. cloud-init and golemd fix the cloud-config.
- Your repository fixes its Emet, so your repository renders it. golem-fleet
  ships no Emet shape and no Emet text helpers.
- A component is a kind, a name and the hostnames it answers at.
- How a component runs (image, port, mounts, environment) is the Emet's to
  say.
- A hostname is canonical, or it redirects to a canonical hostname. Ingress
  comes from the hostnames. Nobody declares it.
- One component can run on two machines. If your renderer needs uniqueness,
  your renderer enforces it.

## Source rules

- No English in source: no comments, no docstrings, no explanatory strings.
  `tests/test_no_comments.py` enforces this rule.
- Each fault is a bare `Fault` subclass, raised with the bad values. The class
  name is the explanation. If the name does not explain, rename it.
- ruff selects every rule. `# noqa` is a comment, so settle each lint conflict
  in configuration or with a rename.
- Each `__init__.py` is empty. Import the module and use its members:
  `components.Component`.
- If a singular module name collides with the natural variable, the module
  name is plural: `machines.Machine`.
- Three places import names on purpose. `Fault` keeps `except Fault as fault`
  safe. `FleetProgram` keeps the `program` parameter free.
- The third place: `fleet/components.py` and `fleet/placements.py` import
  sibling types. Under PEP 649, a property with a module's name hides that
  module in annotations.
- Tests drive the `RecordingRunner` in `tests/fake.py`. No test opens a socket.
- Golden tests pin `fleet.toml` and the cloud-config whole. An Emet golden
  file stays with the repository that renders the Emet.

## Absent on purpose

Do not add these back unless a consumer needs them.

- A default Emet shape, or Emet text helpers. See the boundaries.
- A container payload on a component. The Emet `Quadlet` owns it.
- A DigitalOcean provider. A droplet is an ordinary machine with an address.
- An address on `Machine`. An earlier `StaticMachine(ipv4)` address was
  silently ignored, because addresses come from a source.
- `dns.json`. Derive DNS records from `Fleet.published_hostnames`.
- Discovery from `pyproject.toml`. Your repository builds its own app.
- Re-exports in `__init__.py`. They froze internals into the contract.
- The `TemplateInstall` and operating-system list from dulliac.
