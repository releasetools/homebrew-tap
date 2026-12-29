# releasetools tap

## How do I install these formulae?

### One shot

- Execute `brew install releasetools/tap/releasetools-cli`

### Tap and install

- Run `brew tap releasetools/tap`
- And then `brew install releasetools-cli`.

### Brew bundle

Add the following lines to a [`brew bundle`](https://github.com/Homebrew/homebrew-bundle) `Brewfile`:

```ruby
tap "releasetools/tap"
brew "releasetools-cli"
```

## Developers

### Test a formula change

Commit the change on a branch, because Homebrew reads only commits. Then audit it:

```shell
make check
```

It points Homebrew at your checkout, runs `brew audit`, and points Homebrew back at
the published tap, also when the audit fails.

To install and run the changed formula as well, switch by hand:

```shell
make local
brew reinstall releasetools/tap/releasetools-cli
brew test releasetools/tap/releasetools-cli
make published
```

| Command | What Homebrew reads afterwards |
| --- | --- |
| `make local` | the commit checked out here, until you switch back |
| `make published` | `main` on GitHub |

Always finish with `make published`. Until then, `brew update` sees only what your
checkout has, and new releases do not reach you. The switch leaves the installed
version in place, so run `brew reinstall releasetools/tap/releasetools-cli` after it
to go back to the published one.

Homebrew loads formulae only from sources that you trust, and it counts each checkout
and GitHub as separate sources. When it answers "Refusing to load formula", trust the
source that it reads at that moment, once:

```shell
make local # or: make published
brew trust releasetools/tap
```

### Update the formula version

A release of [releasetools/cli](https://github.com/releasetools/cli) asks
`bump-formula.yml` to update the formula, which also runs daily. It points the
formula at the new `releasetools.bash` and its published checksum, commits that
as a signed commit, opens a pull request and queues it to merge. `main` requires
`brew test-bot` to pass on macOS and both Ubuntu runners, so the update merges
once the formula installs everywhere and stays open when it does not.

To bump to a particular release by hand:

```shell
gh workflow run bump-formula.yml -f version=vX.Y.Z
```
