# --------------------------------------------------------------------------------
# Add completions
# --------------------------------------------------------------------------------

module completions {
  # Custom completions for external commands (those outside of Nushell)
  # Each completions has two parts: the form of the external command, including its flags and parameters
  # and a helper command that knows how to complete values for those flags and parameters
  #
  # This is a simplified version of completions for git branches and git remotes
  def "nu-complete git all_branches" [] {
    let all_branches = (^git branch --all | lines | each {
      |line| $line | str replace --regex '[*+] ' '' | str trim
    })
    let remote_branches = ($all_branches | str replace 'remotes/' '')
    let no_remote_remote_branches = ($all_branches | find --regex '^remotes/' | find -v HEAD | path split | each { |split_path| $split_path | slice 2.. | path join })
    $remote_branches | append $no_remote_remote_branches | uniq
  }

  def "nu-complete git local_branches" [] {
    ^git branch | lines | each { |line| $line | str replace --regex '[*+] ' '' | str trim }
  }

  def "nu-complete git remotes" [] {
    ^git remote | lines | each { |line| $line | str trim }
  }

  export extern "git switch" [
    branch?: string@"nu-complete git all_branches" # name of the branch to checkout
  ]

  export extern "git bd" [
    branch?: string@"nu-complete git local_branches"
  ]

  export extern "git merge" [
    branch?: string@"nu-complete git all_branches"
    --help
  ]

  export extern "git rebase" [
    --interactive(-i)
    ref?: string@"nu-complete git all_branches"
    --onto: string@"nu-complete git all_branches"
    --abort
    --continue
    --skip
    --help
  ]

  export extern "git reset" [
    --soft
    --mixed
    --hard
    ref?: string@"nu-complete git all_branches"
    --help
  ]

  # Download objects and refs from another repository
  export extern "git fetch" [
    repository?: string@"nu-complete git remotes" # name of the repository to fetch
    branch?: string@"nu-complete git all_branches" # name of the branch to fetch
    --all                                         # Fetch all remotes
    --append(-a)                                  # Append ref names and object names to .git/FETCH_HEAD
    --atomic                                      # Use an atomic transaction to update local refs.
    --depth: int                                  # Limit fetching to n commits from the tip
    --deepen: int                                 # Limit fetching to n commits from the current shallow boundary
    --shallow-since: string                       # Deepen or shorten the history by date
    --shallow-exclude: string                     # Deepen or shorten the history by branch/tag
    --unshallow                                   # Fetch all available history
    --update-shallow                              # Update .git/shallow to accept new refs
    --negotiation-tip: string                     # Specify which commit/glob to report while fetching
    --negotiate-only                              # Do not fetch, only print common ancestors
    --dry-run                                     # Show what would be done
    --write-fetch-head                            # Write fetched refs in FETCH_HEAD (default)
    --no-write-fetch-head                         # Do not write FETCH_HEAD
    --force(-f)                                   # Always update the local branch
    --keep(-k)                                    # Keep dowloaded pack
    --multiple                                    # Allow several arguments to be specified
    --auto-maintenance                            # Run 'git maintenance run --auto' at the end (default)
    --no-auto-maintenance                         # Don't run 'git maintenance' at the end
    --auto-gc                                     # Run 'git maintenance run --auto' at the end (default)
    --no-auto-gc                                  # Don't run 'git maintenance' at the end
    --write-commit-graph                          # Write a commit-graph after fetching
    --no-write-commit-graph                       # Don't write a commit-graph after fetching
    --prefetch                                    # Place all refs into the refs/prefetch/ namespace
    --prune(-p)                                   # Remove obsolete remote-tracking references
    --prune-tags(-P)                              # Remove any local tags that do not exist on the remote
    --no-tags(-n)                                 # Disable automatic tag following
    --refmap: string                              # Use this refspec to map the refs to remote-tracking branches
    --tags(-t)                                    # Fetch all tags
    --recurse-submodules: string                  # Fetch new commits of populated submodules (yes/on-demand/no)
    --jobs(-j): int                               # Number of parallel children
    --no-recurse-submodules                       # Disable recursive fetching of submodules
    --set-upstream                                # Add upstream (tracking) reference
    --submodule-prefix: string                    # Prepend to paths printed in informative messages
    --upload-pack: string                         # Non-default path for remote command
    --quiet(-q)                                   # Silence internally used git commands
    --verbose(-v)                                 # Be verbose
    --progress                                    # Report progress on stderr
    --server-option(-o): string                   # Pass options for the server to handle
    --show-forced-updates                         # Check if a branch is force-updated
    --no-show-forced-updates                      # Don't check if a branch is force-updated
    -4                                            # Use IPv4 addresses, ignore IPv6 addresses
    -6                                            # Use IPv6 addresses, ignore IPv4 addresses
    --help                                        # Display the help message for this command
  ]

  # Check out git branches and files
  export extern "git checkout" [
    ...targets: string@"nu-complete git all_branches"   # name of the branch or files to checkout
    --conflict: string                              # conflict style (merge or diff3)
    --detach(-d)                                    # detach HEAD at named commit
    --force(-f)                                     # force checkout (throw away local modifications)
    --guess                                         # second guess 'git checkout <no-such-branch>' (default)
    --ignore-other-worktrees                        # do not check if another worktree is holding the given ref
    --ignore-skip-worktree-bits                     # do not limit pathspecs to sparse entries only
    --merge(-m)                                     # perform a 3-way merge with the new branch
    --orphan: string                                # new unparented branch
    --ours(-2)                                      # checkout our version for unmerged files
    --overlay                                       # use overlay mode (default)
    --overwrite-ignore                              # update ignored files (default)
    --patch(-p)                                     # select hunks interactively
    --pathspec-from-file: string                    # read pathspec from file
    --progress                                      # force progress reporting
    --quiet(-q)                                     # suppress progress reporting
    --recurse-submodules: string                    # control recursive updating of submodules
    --theirs(-3)                                    # checkout their version for unmerged files
    --track(-t)                                     # set upstream info for new branch
    -b: string                                      # create and checkout a new branch
    -B: string                                      # create/reset and checkout a branch
    -l                                              # create reflog for new branch
    --help                                          # Display the help message for this command
  ]

  # Push changes
  export extern "git push" [
    remote?: string@"nu-complete git remotes",      # the name of the remote
    ...refs: string@"nu-complete git local_branches"      # the branch / refspec
    --all                                           # push all refs
    --atomic                                        # request atomic transaction on remote side
    --delete(-d)                                    # delete refs
    --dry-run(-n)                                   # dry run
    --exec: string                                  # receive pack program
    --follow-tags                                   # push missing but relevant tags
    --force-with-lease                              # require old value of ref to be at this value
    --force(-f)                                     # force updates
    --ipv4(-4)                                      # use IPv4 addresses only
    --ipv6(-6)                                      # use IPv6 addresses only
    --mirror                                        # mirror all refs
    --no-verify                                     # bypass pre-push hook
    --porcelain                                     # machine-readable output
    --progress                                      # force progress reporting
    --prune                                         # prune locally removed refs
    --push-option(-o): string                       # option to transmit
    --quiet(-q)                                     # be more quiet
    --receive-pack: string                          # receive pack program
    --recurse-submodules: string                    # control recursive pushing of submodules
    --repo: string                                  # repository
    --set-upstream(-u)                              # set upstream for git pull/status
    --signed: string                                # GPG sign the push
    --tags                                          # push tags (can't be used with --all or --mirror)
    --thin                                          # use thin pack
    --verbose(-v)                                   # be more verbose
    --help                                          # Display the help message for this command
  ]
}

use completions *

# --------------------------------------------------------------------------------
# Set environment variables
# --------------------------------------------------------------------------------

let projects_directory = "~/projects" | path expand

def create_left_prompt [] {
  let get_status_part = {
    let status_lines = ^git status --short --branch | lines
    let max_status_line_count = 10
    mut status_part_without_newlines = ""
    if ($status_lines | length) > $max_status_line_count {
      let more_number = ($status_lines | length) - $max_status_line_count
      $status_part_without_newlines = ($status_lines | take $max_status_line_count | append $"   ($more_number) more..." | str join "\n")
    } else {
      $status_part_without_newlines = ($status_lines | str join "\n")
    }
    $"\n($status_part_without_newlines)\n"
  }

  if (git rev-parse --is-inside-work-tree | complete).exit_code != 0 {
    [(ansi reset) (ansi yellow) $env.PWD (ansi reset)] | str join
  } else if (git rev-parse --show-toplevel) !~ $"^($projects_directory)" {
    let status_part = do $get_status_part
    [$status_part (ansi reset) (ansi yellow) $env.PWD (ansi reset)] | str join
  } else {
    let status_part = do $get_status_part
    let repo_path = git rev-parse --show-toplevel | path relative-to $projects_directory | path split | first
    [$status_part (ansi reset) (ansi yellow) $repo_path (ansi reset)] | str join
  }
}

$env.PROMPT_COMMAND = {|| create_left_prompt }
$env.PROMPT_COMMAND_RIGHT = {||}
$env.PROMPT_INDICATOR = {|| "> " }
$env.PROMPT_INDICATOR_VI_INSERT = {|| ": " }
$env.PROMPT_INDICATOR_VI_NORMAL = {|| "> " }
$env.PROMPT_MULTILINE_INDICATOR = {|| "::: " }

# Specifies how environment variables are:
# - converted from a string to a value on Nushell startup (from_string)
# - converted from a value back to a string when running external commands (to_string)
# Note: The conversions happen *after* config.nu is loaded
$env.ENV_CONVERSIONS = {
    "PATH": {
        from_string: { |s| $s | split row (char esep) | path expand --no-symlink }
        to_string: { |v| $v | path expand --no-symlink | str join (char esep) }
    }
    "Path": {
        from_string: { |s| $s | split row (char esep) | path expand --no-symlink }
        to_string: { |v| $v | path expand --no-symlink | str join (char esep) }
    }
}

if (sys host).name =~ 'Linux' {
    $env.PATH = ($env.PATH | split row (char esep) | prepend '~/.rd/bin')
    $env.PATH = ($env.PATH | split row (char esep) | append '~/.local/bin')
    $env.PATH = ($env.PATH | split row (char esep) | append '/usr/local/go/bin')

    $env.GOPATH = ('~/.go' | path expand)
    $env.GOBIN = ('~/.local/bin' | path expand)

    if not (which fnm | is-empty) {
        fnm env --json | from json | load-env
        $env.PATH = $env.PATH | prepend ($env.FNM_MULTISHELL_PATH | path join "bin")
        $env.config.hooks.env_change.PWD = (
            $env.config.hooks.env_change.PWD? | append {
                condition: {|| ['.nvmrc' '.node-version'] | any {|el| $el | path exists}}
                code: {|| fnm use}
            }
        )
    }
} else if (sys host).name == 'Darwin' {
    $env.PATH = ($env.PATH | split row (char esep) | prepend '~/.rd/bin')
    $env.PATH = ($env.PATH | split row (char esep) | append '~/.local/bin')
    $env.PATH = ($env.PATH | split row (char esep) | append '/usr/local/go/bin')
    $env.PATH = ($env.PATH | split row (char esep) | append '/opt/homebrew/')
    $env.PATH = ($env.PATH | split row (char esep) | append '/opt/homebrew/opt/node@22/bin')

    $env.GOPATH = ('~/.go' | path expand)
    $env.GOBIN = ('~/.local/bin' | path expand)
}

$env.EDITOR = 'hx'

try {
  open ~/.secrets.env | load-env
} catch {
  print "Failed to load .secrets.env!"
}

# --------------------------------------------------------------------------------
# Customize $env.config
# --------------------------------------------------------------------------------

$env.config.show_banner = false
$env.config.table.mode = "none"
$env.config.footer_mode = "auto"
$env.config.completions.partial = false
$env.config.completions.quick = false
$env.config.history.file_format = "sqlite"
$env.config.history.isolation =  true

# --------------------------------------------------------------------------------
# Custom aliases and commands for calling directly
# --------------------------------------------------------------------------------

alias k = kubectl

def h [] {
  let result = history | get command | uniq | reverse | input list --fuzzy
  if $result != null {
    commandline edit --replace $result
  }
}

# cat <dir> -> ls <dir>
# cat <file> -> ls <file>
def --env cat [input_path: string] {
  let $expanded_path = $input_path | path expand
  let $type = (ls --directory $expanded_path | first | get type)
  match $type {
    "file" => {^cat $expanded_path}
    "dir" => {ls $expanded_path}
    _ => {error make {msg: $"unexpected type \"($type)\""}}
  }
}

def --env pro [] {
  let chosen = glob --depth 5 $"($projects_directory)/*/default" |
    each {|it|
      cd $it
      git worktree list --porcelain | lines | parse 'worktree {path}' | get path
    } |
    flatten |
    path relative-to $projects_directory |
    input list --fuzzy
  if $chosen != null {
    cd ([$projects_directory, $chosen] | path join)
  }
}

def --env "pro clone" [repo: string] {
  cd $projects_directory
  let clone_dir = ([$projects_directory, ($repo | path split | last), "default"] | path join)
  mkdir $clone_dir
  git clone $repo $clone_dir
}

def --env "pro get-repos" [] {
  glob $"($projects_directory)/*/default" | each {|it|
    $it | path split | drop 1 | path join | path relative-to $projects_directory
  }
}

def --env "pro in-git-repo" [] {
  (^git rev-parse --is-inside-work-tree | complete | get exit_code) == 0
}

def --env "pro repo-name" [] {
  ^git rev-parse --show-toplevel | path relative-to /Users/adam/projects/ | path split | first
}

def --env "pro choose-repo" [] {
  let in_git_repo = pro in-git-repo
  if $in_git_repo {
    pro repo-name
  } else {
    pro get-repos | input list --fuzzy
  }
}

def --env "pro add" [] {
  let chosen_repo = pro choose-repo
  if not (pro in-git-repo) {
    cd ([$projects_directory, $chosen_repo, "default"] | path join)
  }
  let branch_name = input "branch name: "
  let worktree_dir = [$projects_directory, $chosen_repo, ...($branch_name | path split)] | path join
  let current_branch = git branch --show-current
  git worktree add -b $branch_name $worktree_dir $current_branch
  cd $worktree_dir
}

def --env "pro rm" [] {
  let chosen_repo = pro choose-repo
  cd ([$projects_directory, $chosen_repo, "default"] | path join)
  let chosen_branch = ^git branch --format "%(refname:short)" | lines | input list --fuzzy
  if $chosen_branch == null {
    return
  }
  git worktree remove --force $chosen_branch
  git branch -D $chosen_branch
}

def --env "pro adopt" [branch_name: string] {
  let worktree_dir = [$projects_directory, (pro repo-name), ...($branch_name | path split)] | path join
  git worktree add --checkout $worktree_dir $branch_name
  cd $worktree_dir
}

def git-sync [] {
  # Disallow running with staged or unstaged changes in order
  # to reduce the chances of losing work.
  if (git diff-index --quiet HEAD | complete).exit_code != 0 {
    error make {msg: "Working tree is not clean."}
  }

  let whitelisted_branches = [
    '^main$'
    '^master$'
    '^main-source$' # for rancher/partner-charts
    '^release/v[0-9]+\.[0-9]+$'
    '^dev-v[0-9]+\.[0-9]+$'
    '^release-v[0-9]+\.[0-9]+$'
  ]

  # Get a list of branches that has elements that look like:
  # {
  #   local: main,
  #   local_long: refs/heads/main,
  #   remote: origin/main,
  #   remote_long: refs/remotes/origin/main,
  # }
  # The branches are filtered down to ones where the local version
  # is a regex match for at least one whitelisted branch.
  let branches = (git for-each-ref --format='%(refname:short) %(refname) %(upstream:short) %(upstream)' refs/heads |
    lines |
    parse '{local} {local_long} {remote} {remote_long}' |
    where {|branch|
      $whitelisted_branches | any {|whitelisted_branch| $branch.local =~ $whitelisted_branch}
    }
  )

  print "Fetching remotes..."
  git fetch --quiet --all --prune
  for branch in $branches {
    if (git diff --quiet $branch.local $branch.remote | complete).exit_code == 0 {
      continue
    }
    git update-ref $branch.local_long $branch.remote_long
    print $"Updated branch ($branch.local) from ($branch.remote)"
  }

  let current_branch = (git branch --show-current | collect | into string)
  if $current_branch in ($branches | get local) {
    git reset --quiet --hard HEAD
  }
}

# k3dev manages a local installation of k3s for use as a development environment.
def "k3dev" [] {}

def "k3dev up" [--version: string] {
  let kubeconfig_dst_path = ("~/.kube/config" | path expand)
  let kubeconfig_src_path = "/etc/rancher/k3s/k3s.yaml"

  if (systemctl status k3s | complete).exit_code == 0 {
    error make {msg: "cluster already exists"}
  }

  if ($kubeconfig_dst_path | path exists) {
    error make {msg: $"($kubeconfig_dst_path) exists and kubeconfig merging is not implemented"}
  }

  with-env {
    INSTALL_K3S_VERSION: $version,
  } {
    curl -sfL https://get.k3s.io | sh -
  }

  sudo cp $kubeconfig_src_path $kubeconfig_dst_path
  sudo chown $"(whoami):(whoami)" $kubeconfig_dst_path
}

def "k3dev down" [] {
  let kubeconfig_dst_path = ("~/.kube/config" | path expand)

  if (which k3s-uninstall.sh | length) != 1 {
    error make {msg: "no cluster to remove"}
  }

  rm -f $kubeconfig_dst_path

  k3s-uninstall.sh
}

def "k3dev list-versions" [] {
  # If we want to get all of the versions, we have to implement pagination.
  # The most recent versions will have to do for now.
  http get https://api.github.com/repos/k3s-io/k3s/releases?per_page=100 |
    where not prerelease |
    get name |
    sort -r
}

def "nugit" [] {}

def "nugit list" [] {}

def "nugit list branch" [] {
  git for-each-ref --format='%(refname:short) %(upstream:short)' refs/heads |
    parse '{name} {remote}'
}

def "nugit list remote" [] {
  git remote -v |
    lines |
    where $it !~ '\(push\)$' |
    parse --regex '^(?P<name>\S+)\s+(?P<url>\S+) \(fetch\)$'
}

def "nugit delete" [] {}

def "nugit delete branch" [branch: string] {
  git branch --delete --force $branch
}

def "nugit current-branch" [] {
  git branch --show-current | collect | into string
}

def cve-count [image: string] {
  trivy image --format json $image e> /dev/null |
    from json |
    get --optional Results.Vulnerabilities |
    where $it != null |
    flatten |
    get Severity |
    uniq --count |
    reduce -f {CRITICAL: 0, HIGH: 0, MEDIUM: 0, LOW: 0} {|row, acc| $acc | upsert $row.value $row.count }
}

# dotfiles manages this repository's configuration.
def "dotfiles" [] {}

# Paths where the repository and its configuration live.
def "dotfiles paths" [] {
  let linux_paths = {
    repo: ($projects_directory | path join 'dotfiles/default')
    gitconfig: ('~/.config/git/config' | path expand)
    wezterm: ('~/.wezterm.lua' | path expand)
    nushell: ('~/.config/nushell' | path expand)
    helix: ('~/.config/helix' | path expand)
    pi: ('~/.pi/agent' | path expand)
    agents: ('~/.agents' | path expand)
  }

  let windows_paths = {
    repo: ($projects_directory | path join 'dotfiles/default')
    gitconfig: ('~/.gitconfig' | path expand)
    wezterm: ('~/.wezterm.lua' | path expand)
    nushell: ('~/AppData/Roaming/nushell' | path expand)
    helix: ('~/AppData/Roaming/helix' | path expand)
    pi: ('~/.pi/agent' | path expand)
    agents: ('~/.agents' | path expand)
  }

  let darwin_paths = {
    repo: ($projects_directory | path join 'dotfiles/default')
    gitconfig: ('~/.gitconfig' | path expand)
    wezterm: ('~/.wezterm.lua' | path expand)
    nushell: ('~/Library/Application Support/nushell' | path expand)
    helix: ('~/.config/helix' | path expand)
    pi: ('~/.pi/agent' | path expand)
    agents: ('~/.agents' | path expand)
  }

  let host = (sys host | get name)
  if $host == 'Windows' {
    $windows_paths
  } else if $host == 'Darwin' {
    $darwin_paths
  } else {
    $linux_paths
  }
}

# Every file that enforce copies.
def "dotfiles mappings" [] {
  let paths = (dotfiles paths)
  # src and dest are absolute.
  [
    {
      name: 'git'
      src: ($paths.repo | path join 'git/.gitconfig')
      dest: $paths.gitconfig
    }
    {
      name: 'wezterm'
      src: ($paths.repo | path join 'wezterm/.wezterm.lua')
      dest: $paths.wezterm
    }
    {
      name: 'nushell'
      src: ($paths.repo | path join 'nushell/config.nu')
      dest: ([$paths.nushell, 'config.nu'] | path join)
    }
    {
      name: 'helix'
      src: ($paths.repo | path join 'helix/config.toml')
      dest: ([$paths.helix, 'config.toml'] | path join)
    }
    {
      name: 'helix languages'
      src: ($paths.repo | path join 'helix/languages.toml')
      dest: ([$paths.helix, 'languages.toml'] | path join)
    }
    {
      name: 'helix theme'
      src: ($paths.repo | path join 'helix/themes/adam.toml')
      dest: ([$paths.helix, 'themes', 'adam.toml'] | path join)
    }
    {
      name: 'pi'
      src: ($paths.repo | path join 'pi/settings.json')
      dest: ([$paths.pi, 'settings.json'] | path join)
    }
    {
      name: 'pi instructions'
      src: ($paths.repo | path join 'pi/AGENTS.md')
      dest: ([$paths.pi, 'AGENTS.md'] | path join)
    }
  ]
}

# Every skill file in the repository and on disk.
# Skills are directories, so the files are mapped one by one.
def "dotfiles skill mappings" [] {
  let repoSkills = (dotfiles paths | get repo | path join 'agents/skills')
  let diskSkills = (dotfiles paths | get agents | path join 'skills')

  let repoFiles = if ($repoSkills | path exists) {
    glob ($repoSkills | path join '**/*') |
      where {|path| ($path | path type) == 'file' } |
      each {|path| $path | path relative-to $repoSkills }
  } else { [] }

  let diskFiles = if ($diskSkills | path exists) {
    glob ($diskSkills | path join '**/*') |
      where {|path| ($path | path type) == 'file' } |
      each {|path| $path | path relative-to $diskSkills }
  } else { [] }

  ($repoFiles | append $diskFiles | uniq) | each {|rel|
    {
      name: $'skill ($rel)'
      src: ([$repoSkills, $rel] | path join)
      dest: ([$diskSkills, $rel] | path join)
    }
  }
}

# Copy the repository files onto the filesystem.
def "dotfiles enforce" [full_name: string, email: string] {
  let plan = ((dotfiles mappings) | append (dotfiles skill mappings))

  for mapping in $plan {
    print -n $"Configuring ($mapping.name)... "
    if not ($mapping.src | path exists) {
      print 'skipped, missing in repo'
      continue
    }
    # mkdir creates the parent directories, for example the themes directory
    mkdir ($mapping.dest | path dirname)
    cp $mapping.src $mapping.dest
    print 'done'
  }

  print -n 'Configuring git user... '
  git config --global --add user.name $full_name
  git config --global --add user.email $email
  print 'done'
}

# enforce adds the git user identity in a [user] section at the end.
# Keep only the content that comes before it.
def "dotfiles strip-git-identity" [content: string] {
  $content | split row '[user]' | first
}

# Copy the filesystem files into the repository.
def "dotfiles adopt" [] {
  let plan = ((dotfiles mappings) | append (dotfiles skill mappings))

  for mapping in $plan {
    print -n $"Adopting ($mapping.name)... "
    if not ($mapping.dest | path exists) {
      print 'skipped, missing on disk'
      continue
    }
    mkdir ($mapping.src | path dirname)
    if $mapping.name == 'git' {
      let content = (dotfiles strip-git-identity (open --raw $mapping.dest))
      $content | save --force $mapping.src
    } else {
      cp $mapping.dest $mapping.src
    }
    print 'done'
  }
}

# Print a diff for one mapping, or a missing note.
def "dotfiles compare" [mapping: record] {
  # Print nothing when the file matches.
  if not ($mapping.src | path exists) {
    print $"=== ($mapping.name)"
    print $"repo path missing: ($mapping.src)"
    print ''
    return
  }
  if not ($mapping.dest | path exists) {
    print $"=== ($mapping.name)"
    print $"disk path missing: ($mapping.dest)"
    print ''
    return
  }
  # The git config on disk has a [user] section that enforce adds.
  let disk = if $mapping.name == 'git' {
    dotfiles strip-git-identity (open --raw $mapping.dest)
  } else {
    open --raw $mapping.dest
  }
  # complete is used because a diff with changes exits with 1, which would
  # otherwise stop the rest of the script.
  let result = (
    $disk | ^diff -u --color=always --label $"repo: ($mapping.src)" --label $"disk: ($mapping.dest)" $mapping.src - | complete
  )
  if $result.exit_code == 0 {
    return
  }
  print $"=== ($mapping.name)"
  print -n $result.stdout
  if not ($result.stderr | is-empty) {
    print $result.stderr
  }
  print ''
}

# Print colored diffs for files that differ.
def "dotfiles check" [] {
  for mapping in ((dotfiles mappings) | append (dotfiles skill mappings)) {
    dotfiles compare $mapping
  }
}

let msbPiImageName = 'adamkpickering/msb-pi'

# Builds OCI images for msb and loads them into msb.
def "dotfiles build-msb" [] {
  let msbDir = dotfiles paths | get repo | path join 'msb'
  let baseDockerfile = ($msbDir | path join 'Dockerfile-base')
  let csharpDockerfile = ($msbDir | path join 'Dockerfile-csharp')
  let nuDockerfile = ($msbDir | path join 'Dockerfile-nu')

  docker build --no-cache --file $baseDockerfile --tag $"($msbPiImageName):base" $msbDir
  docker build --no-cache --file $csharpDockerfile --tag $"($msbPiImageName):csharp" $msbDir
  docker build --no-cache --file $nuDockerfile --tag $"($msbPiImageName):nu" $msbDir

  docker save $"($msbPiImageName):base" | msb load
  docker save $"($msbPiImageName):csharp" | msb load
  docker save $"($msbPiImageName):nu" | msb load
}

def "msb-pi" [tag: string = 'base'] {
  let image = $"($msbPiImageName):($tag)"
  let guestHomeDir = '/root'

  let relativeToHome = pwd | path relative-to ~
  let workDir = [$guestHomeDir, $relativeToHome] | path join

  let hostAgentsDir = ['~', '.agents'] | path join | path expand
  let guestAgentsDir = [$guestHomeDir, ".agents"] | path join

  let hostsPiAgentDir = ['~', '.pi', 'agent'] | path join | path expand
  let guestPiAgentDir = [$guestHomeDir, '.pi', 'agent'] | path join

  (
    msb run --workdir $workDir
      --mount-dir $"(pwd):($workDir)"
      --mount-dir $"($hostAgentsDir):($guestAgentsDir)"
      --mount-dir $"($hostsPiAgentDir):($guestPiAgentDir)"
      --secret 'OPENROUTER_API_KEY@openrouter.ai'
      $image
  )
}
