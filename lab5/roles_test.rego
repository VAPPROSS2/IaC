package lab.roles_test

import rego.v1
import data.lab.roles.allow

valid(name) if {
    allow with input as {"name": name, "role": data.reference[name]}
}

invalid(name, patch) if {
    role := object.union(data.reference[name], patch)
    not allow with input as {"name": name, "role": role}
}

index_grant(pattern, action) := {"index_permissions": [{"index_patterns": [pattern], "allowed_actions": [action]}]}

test_writer if valid("writer")
test_writer_read if invalid("writer", index_grant("logs", "read"))
test_writer_scope if invalid("writer", index_grant("logs*", "indices:data/write/index*"))
test_writer_cluster if invalid("writer", {"cluster_permissions": ["cluster_all"]})
test_reader if valid("reader")
test_reader_write if invalid("reader", index_grant("logs*", "write"))
test_reader_scope if invalid("reader", index_grant("*", "read"))
test_reader_admin if invalid("reader", {"cluster_permissions": ["cluster_all"]})
test_operator if valid("operator")
test_operator_read if invalid("operator", index_grant("logs", "read"))
test_operator_write if invalid("operator", index_grant("logs", "write"))
test_operator_all if invalid("operator", {"cluster_permissions": ["*"]})
test_unknown if {
    not allow with input as {"name": "unknown", "role": {}}
}
