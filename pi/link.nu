def link-managed [source: path, target: path] {
    let source = ($source | path expand)
    let target = $target
    let parent = ($target | path dirname)

    if not ($source | path exists) {
        print $"Skipping ($source): source does not exist"
        return
    }

    mkdir $parent

    let link = (do { ^readlink $target } | complete)
    if $link.exit_code == 0 {
        let current = ($link.stdout | str trim | path expand)
        if $current == $source {
            print $"Already linked: ($target)"
            return
        }
        rm $target
    } else if ($target | path exists) {
        let backup = $"($target).bak"
        if ($backup | path exists) {
            print $"Not replacing ($target): backup already exists at ($backup)"
            return
        }
        mv $target $backup
        print $"Backed up ($target) to ($backup)"
    }

    ^ln -s $source $target
    print $"Linked ($target) -> ($source)"
}

let pi_config = ($env.FILE_PWD | path expand)
let repo = ($pi_config | path dirname)
let pi_dir = ($env.HOME | path join ".pi" "agent")

link-managed ($pi_config | path join "settings.json") ($pi_dir | path join "settings.json")
link-managed ($pi_config | path join "models.json") ($pi_dir | path join "models.json")
let config_home = ($env.XDG_CONFIG_HOME? | default ($env.HOME | path join ".config"))
let nono_profiles = ($config_home | path join "nono" "profiles")
mkdir $nono_profiles
^install -d -m 700 ($pi_dir | path join "nono-tmp")
cp ($pi_config | path join "nono.json") ($nono_profiles | path join "pi-local.json")
link-managed ($pi_config | path join "AGENTS.md") ($pi_dir | path join "AGENTS.md")
link-managed ($pi_config | path join "extensions") ($pi_dir | path join "extensions")
link-managed ($repo | path join "skills" "tidyup") ($pi_dir | path join "skills" "tidyup")
link-managed ($repo | path join "skills" "update-branch") ($pi_dir | path join "skills" "update-branch")
link-managed ($repo | path join "skills" "planning") ($pi_dir | path join "skills" "planning")
