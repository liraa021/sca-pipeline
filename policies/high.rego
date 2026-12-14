package sca.policy

# Warn on high CVEs older than 90 days
warn[msg] {
    input.vulnerability.severity == "High"
    input.vulnerability.published < time.now_ns() - 90*24*60*60*1e9
    msg := sprintf("High CVE %s older than 90 days in %s", [input.vulnerability.id, input.vulnerability.package])
}

# Warn on high CVEs with no fix
warn[msg] {
    input.vulnerability.severity == "High"
    input.vulnerability.fixed_version == ""
    msg := sprintf("High CVE %s has no fix available in %s", [input.vulnerability.id, input.vulnerability.package])
}

# Warn on high CVEs in internet-facing services
warn[msg] {
    input.vulnerability.severity == "High"
    input.image.exposed_ports[_] == 80
    msg := sprintf("High CVE %s in internet-facing service (port 80)", [input.vulnerability.id])
}

warn[msg] {
    input.vulnerability.severity == "High"
    input.image.exposed_ports[_] == 443
    msg := sprintf("High CVE %s in internet-facing service (port 443)", [input.vulnerability.id])
}