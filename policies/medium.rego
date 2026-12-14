package sca.policy

# Info on medium CVEs
warn[msg] {
    input.vulnerability.severity == "Medium"
    input.vulnerability.cvss_score >= 6.5
    msg := sprintf("Medium CVE %s with high CVSS (%s) in %s", [input.vulnerability.id, input.vulnerability.cvss_score, input.vulnerability.package])
}

# Flag medium CVEs in authentication/authorization paths
warn[msg] {
    input.vulnerability.severity == "Medium"
    contains(input.vulnerability.package, "auth")
    msg := sprintf("Medium CVE %s in auth-related package %s", [input.vulnerability.id, input.vulnerability.package])
}

# Flag medium CVEs in crypto libraries
warn[msg] {
    input.vulnerability.severity == "Medium"
    contains(input.vulnerability.package, "crypto")
    msg := sprintf("Medium CVE %s in crypto library %s", [input.vulnerability.id, input.vulnerability.package])
}