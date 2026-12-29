import os
import uuid
import datetime
import requests

requests.packages.urllib3.disable_warnings()
marker = uuid.uuid4().hex
private = "outside-" + marker
doc = {"@timestamp": datetime.datetime.now(datetime.timezone.utc).isoformat(),
       "message": marker}


def check(role, method, path, status=200, data=None):
    user = "admin" if role == "admin" else "lab_" + role
    response = requests.request(method, "https://127.0.0.1:9200" + path,
                                auth=(user, os.environ[role.upper()]), json=data,
                                verify=False, timeout=20)
    print(role, method, path, response.status_code, flush=True)
    if response.status_code != status:
        print(response.text[:500])
        raise RuntimeError("Expected HTTP " + str(status))
    return response.json()


health = check("admin", "GET", "/_cluster/health")
assert health["status"] in ("yellow", "green") and health["number_of_nodes"] == 1
assert check("admin", "GET", "/_data_stream/logs")["data_streams"][0]["name"] == "logs"
check("admin", "PUT", "/" + private)
try:
    assert check("writer", "POST", "/logs/_doc?op_type=create&refresh=wait_for", 201, doc)["result"] == "created"
    check("writer", "GET", "/logs/_search", 403)
    check("writer", "GET", "/_cluster/health", 403)
    check("writer", "POST", "/" + private + "/_doc", 403, doc)
    hits = check("reader", "POST", "/logs*/_search", 200,
                 {"query": {"match": {"message": marker}}})["hits"]["hits"]
    assert any(hit["_source"]["message"] == marker for hit in hits)
    check("reader", "POST", "/logs/_doc?op_type=create", 403, doc)
    check("reader", "DELETE", "/_data_stream/logs", 403)
    check("reader", "GET", "/" + private + "/_search", 403)
    check("operator", "GET", "/_cluster/settings")
    check("operator", "GET", "/_cluster/state")
    assert check("operator", "GET", "/")["version"]["number"] == "3.8.0"
    check("operator", "GET", "/logs/_search", 403)
    check("operator", "POST", "/logs/_doc?op_type=create", 403, doc)
finally:
    check("admin", "DELETE", "/" + private)
