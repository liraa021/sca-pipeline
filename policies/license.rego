package sca.policy

# Non-permissive licenses that should be blocked
NON_PERMISSIVE_LICENSES := {
    "GPL-2.0", "GPL-3.0", "AGPL-3.0", "LGPL-2.0", "LGPL-3.0",
    "SSPL-1.0", "EL-2.0", "Commons-Clause-1.0", "BSL-1.0",
    "Proprietary", "Custom"
}

# Block non-permissive licenses
deny[msg] {
    input.license.spdx_id in NON_PERMISSIVE_LICENSES
    msg := sprintf("Non-permissive license detected: %s (%s)", [input.license.name, input.license.spdx_id])
}

# Warn on copyleft licenses in proprietary code
warn[msg] {
    input.license.spdx_id in {"GPL-2.0", "GPL-3.0", "AGPL-3.0", "LGPL-2.0", "LGPL-3.0"}
    not input.image.is_open_source
    msg := sprintf("Copyleft license %s in proprietary codebase", [input.license.spdx_id])
}

# Flag unknown licenses
warn[msg] {
    input.license.spdx_id == "NOASSERTION"
    msg := "License not declared for package"
}