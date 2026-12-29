package lab.roles

import rego.v1

default allow := false

# Compare all fields. Unknown privilege sources must fail closed.
allow if {
    input.name in {"writer", "reader", "operator"}
    input.role == data.reference[input.name]
}
