SHELL := /bin/bash

TAP = releasetools/tap
TAP_URL = https://github.com/releasetools/homebrew-tap
FORMULA = $(TAP)/releasetools-cli

# 'brew tap --custom-remote' changes where the tap comes from and fetches it, but leaves
# the formula files as they were, so each switch also moves the files. '--keep' refuses
# rather than overwrite an edit made inside the tap.

# Homebrew reads commits, so an uncommitted formula would be ignored without a word.
.PHONY: local
local:
	@if [ -n "$$(git status --porcelain -- Formula)" ]; then \
		echo "ERROR: commit the changes in Formula/ first; Homebrew reads only commits." >&2; \
		exit 1; \
	fi
	@brew tap --quiet --custom-remote $(TAP) "$(CURDIR)"
	@git -C "$$(brew --repository $(TAP))" reset --quiet --keep "$$(git rev-parse HEAD)"
	@echo "Homebrew reads $(TAP) from $(CURDIR). Switch back with: make published"

.PHONY: published
published:
	@brew tap --quiet --custom-remote $(TAP) $(TAP_URL)
	@git -C "$$(brew --repository $(TAP))" reset --quiet --keep origin/main
	@echo "Homebrew reads $(TAP) from $(TAP_URL)."

# Switches back also when the audit fails or is interrupted.
.PHONY: check
check:
	@trap '$(MAKE) --no-print-directory published' EXIT; \
		$(MAKE) --no-print-directory local && brew audit --strict --online $(FORMULA)

.PHONY: install
install:
	@brew install $(FORMULA)

.PHONY: uninstall
uninstall:
	@brew uninstall $(FORMULA) 2>/dev/null || true
	@brew untap $(TAP) 2>/dev/null || true
