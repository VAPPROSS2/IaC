import json
import os
import requests

env = os.environ
session = requests.Session()
session.auth = ("admin", env["ADMIN"])
session.verify = False  # package demo CA, loopback only
session.trust_env = False
requests.packages.urllib3.disable_warnings()
security = "/_plugins/_security/api/"


def api(method, path, data=None):
    response = session.request(method, env["API"] + path, json=data, timeout=20)
    if response.status_code == 404 and method == "GET":
        return {}
    response.raise_for_status()
    if method == "PUT" and not path.startswith(security + "roles/"):
        print("updated", path)
    return response.json()


roles = json.loads(env["ROLES"])
passwords = [env[name.upper()] for name in roles]
if min(map(len, passwords)) < 12 or len(set(passwords + [env["ADMIN"]])) != 4:
    raise ValueError("Use four distinct strong passwords")

template = {"index_patterns": ["logs"], "data_stream": {},
            "template": {"settings": {"number_of_replicas": 0},
                         "mappings": {"properties": {
                             "@timestamp": {"type": "date"},
                             "message": {"type": "keyword"}
                         }}}}
path = "/_index_template/annin-logs"
existing = api("GET", path).get("index_templates", [])
if not existing or existing[0]["index_template"].get("template", {}).get("mappings", {}).get("properties", {}).get("message", {}).get("type") != "keyword" or "data_stream" not in existing[0]["index_template"] or existing[0]["index_template"]["index_patterns"] != ["logs"]:
    api("PUT", path, template)
if not api("GET", "/_data_stream/logs").get("data_streams"):
    api("PUT", "/_data_stream/logs", {})
else:
    mappings = api("GET", "/logs/_mapping")
    if any("message" not in m["mappings"].get("properties", {}) for m in mappings.values()):
        api("PUT", "/logs/_mapping", template["template"]["mappings"])

for name, role in roles.items():
    path = security + "roles/" + name
    current = api("GET", path).get(name, {})
    # The REST API expands omitted field restrictions to empty lists.
    def canonical(value):
        if isinstance(value, dict):
            return {k: canonical(v) for k, v in value.items()
                    if v not in ([], "", None, {})}
        if isinstance(value, list):
            return sorted([canonical(v) for v in value], key=str)
        return value

    actual = {k: current.get(k) for k in role}
    if not current or canonical(actual) != canonical(role):
        api("PUT", path, role)
        if api("GET", path).get(name, {}) != current:
            print("updated", path)
    user = "lab_" + name
    path = security + "internalusers/" + user
    if not api("GET", path).get(user):
        api("PUT", path, {"password": env[name.upper()], "backend_roles": []})
    path = security + "rolesmapping/" + name
    mapping = api("GET", path).get(name, {})
    if mapping.get("users") != [user] or mapping.get("backend_roles") or mapping.get("hosts"):
        api("PUT", path, {"users": [user], "backend_roles": [], "hosts": []})
