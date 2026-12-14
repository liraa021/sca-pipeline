package sca.policy

# Flag packages with no updates in 2+ years
warn[msg] {
    input.package.last_update < time.now_ns() - 2*365*24*60*60*1e9
    msg := sprintf("Package %s not updated in 2+ years (last: %s)", [input.package.name, input.package.last_update])
}

# Flag packages with no releases in 3+ years
warn[msg] {
    input.package.last_release < time.now_ns() - 3*365*24*60*60*1e9
    msg := sprintf("Package %s no releases in 3+ years", [input.package.name])
}

# Flag archived/deprecated packages
warn[msg] {
    input.package.archived == true
    msg := sprintf("Package %s is archived", [input.package.name])
}

# Flag packages with single maintainer
warn[msg] {
    input.package.maintainers_count == 1
    input.package.downloads > 10000
    msg := sprintf("Popular package %s has only 1 maintainer", [input.package.name])
}