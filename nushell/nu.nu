def --env gittd [name: string] {
    let main_branch = "main"

    let line = (git worktree list --verbose | lines | where ($it | str contains $main_branch) | first)

    if $line != "" {
        let path = ($line | split row " " | first)
        cd $path
        print $"☄️ Switching to main branch."
    } else {
        print $"No worktree found for branch ($main_branch)"
    }
    git worktree remove -f $name
    git branch -D $name
    print $"🧹 Deleted "($name)" branch and worktree."
}

def --env gittm [] {
    let main_branch = "main"

    let line = (git worktree list --verbose | lines | where ($it | str contains $main_branch) | first)

    if $line != "" {
        let path = ($line | split row " " | first)
        print $"☄️ Switching to main branch."
        cd $path
    } else {
        print $"No worktree found for branch ($main_branch)"
    }
}

def --env gittn [name: string] {
    let dirname = ($name | str replace "/" "-")
    let dir = $"../($dirname)"

    if (git branch --list $name | is-empty) {
        print $"🎯 Creating ($name)"
        git worktree add -b $name $dir

        print $"⚡️ Moving to ($name)"
        cd $dir

        print $"🔧 Updating submodules"
        git submodule update --init --recursive

        print $"✅ ($name) is ready."
    } else {
        if not ($dir | path exists) {
            print $"⚡️ Attaching worktree ($name)"
            git worktree add $dir $name

            cd $dir

            print $"🔧 Updating submodules"
            git submodule update --init --recursive
        } else {
            print $"⚡️ Switching to existing worktree ($name)"
            cd $dir
        }

        print $"✅ ($name) is ready."
    }
}

def --env gittc [num: int] {
    let name = $"pr-($num)"
    let dirname = ($name | str replace "/" "-")
    let dir = $"../($dirname)"

    if not ($dir | path exists) {
        print $"🎯 Checking ($name)"
        git worktree add -b $name $dir

        print $"⚡️ Moving to ($name)"
        cd $dir

        print $"🚀 Fetching PR ($num)"
        gh pr checkout $num

        print $"🔧 Updating submodules"
        git submodule update --init --recursive

        print $"✅ ($name) is ready."
    }

    print $"⚡️ Switching to existing worktree ($name)"
    cd $dir
}



alias gitt = git worktree list
alias gitbranch = git switch
alias gitbranchnew = git switch -c
alias gita = git add -A
alias gitc = git commit -m
alias gitpull = git pull origin $"(git branch --show-current)"
alias gitpush = git push origin $"(git branch --show-current)"

alias hh = cd $env.HOME
alias pp = cd $"($env.HOME)/Projects"
alias pifree = ^pi

def nono-promote [] {
    if ($env.NONO_CAP_FILE? | is-not-empty) {
        error make { msg: "Run nono-promote from a Nushell outside the nono sandbox." }
    }

    let nono = ($env.HOME | path join ".local" "bin" "nono")
    let config_home = ($env.XDG_CONFIG_HOME? | default ($env.HOME | path join ".config"))
    let source = ($env.HOME | path join ".config" "dotfiles" "pi" "nono.json")
    let nono_config = ($config_home | path join "nono")
    let installed_profile = ($nono_config | path join "profiles" "pi-local.json")
    let drafts = ($nono_config | path join "profile-drafts")
    let draft = ($drafts | path join "pi-local.json")
    let base = ($drafts | path join "pi-local.base")

    ^$nono profile validate --strict $source
    mkdir $drafts
    if ($installed_profile | path exists) {
        open --raw $installed_profile | hash sha256 | save --raw --force $base
    } else if ($base | path exists) {
        rm $base
    }
    cp $source $draft
    ^$nono profile promote pi-local
}

def --wrapped pi [...arguments: string] {
    let nono = ($env.HOME | path join ".local" "bin" "nono")
    let config_home = ($env.XDG_CONFIG_HOME? | default ($env.HOME | path join ".config"))
    let profile = ($config_home | path join "nono" "profiles" "pi-local.json")
    let pi_bin = ($env.HOME | path join ".pi" "agent" "bin")
    let emsdk = ($env.HOME | path join ".cache" "freya-web" "emsdk")
    let workspace = ($env.PWD | path expand --no-symlink)
    let sandbox_path = ($env.PATH | where {|entry|
        let entry_path = ($entry | path expand --no-symlink)
        let is_emsdk = ($entry_path == $emsdk or ($entry_path | str starts-with $"($emsdk)/"))
        let is_workspace_entry = ($entry_path == $workspace or ($entry_path | str starts-with $"($workspace)/"))
        $entry_path != $pi_bin and not $is_emsdk and not $is_workspace_entry
    })

    with-env { PATH: $sandbox_path } {
        ^$nono run --silent --profile $profile --allow-cwd --strict-broker-path -- pi ...$arguments
    }
}

export-env {
    $env.PROMPT_COMMAND = { ||
        let cwd = if ($env.PWD | str starts-with $nu.home-dir) {
            $env.PWD | str replace $nu.home-dir "~"
        } else {
            $env.PWD
        }
        let name = $env.USERNAME? | default $env.USER? | default { whoami }
        let branch = do { git branch --show-current } | complete
        let git_status = if $branch.exit_code == 0 and $branch.stdout != "" {
            $"(ansi white) ➜(ansi aqua) \u{eafe} ($branch.stdout)"
        } else {
            "\n"
        }
        $"(ansi green)($name) (ansi white)➜ (ansi yellow)($cwd)($git_status)"
    }

    $env.PROMPT_COMMAND_RIGHT = { ||
        ""
    }

    $env.PROMPT_INDICATOR = {||
        $"(ansi white)➜ "
    }
}
