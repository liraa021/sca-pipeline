package sca.policy

# Block critical CVEs with no fix available
deny[msg] {
    input.vulnerability.severity == "Critical"
    input.vulnerability.fixed_version == ""
    msg := sprintf("Critical CVE %s has no fix available in %s", [input.vulnerability.id, input.vulnerability.package])
}

# Block critical CVEs in production images
deny[msg] {
    input.vulnerability.severity == "Critical"
    input.image.tags[_] == "latest"
    msg := sprintf("Critical CVE %s found in 'latest' tag image", [input.vulnerability.id])
}

# Block critical CVEs in base images
deny[msg] {
    input.vulnerability.severity == "Critical"
    input.vulnerability.package_type == "os"
    msg := sprintf("Critical OS vulnerability %s in base image", [input.vulnerability.id])
}