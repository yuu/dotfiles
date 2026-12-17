# -*- mode: snippet -*-
# name: Makefile
# key: Makefile
# expand-env: ((yas-indent-line 'fixed))
# --
RULE_REGEX := ^[a-zA-Z_][a-zA-Z0-9_-]+:
RULE_AND_DESC_REGEX := $(RULE_REGEX)\s\#\#\s.*$$

# snapshot before including .env
COMMAND_LIST := $\{MAKEFILE_LIST\}

.DEFAULT_GOAL := help
.PHONY: $(shell grep -E '$(RULE_REGEX)' $(COMMAND_LIST) | cut -d: -f1)

# if .env file exists, including secret infomations
ifneq ("$(wildcard .env)","")
include .env
endif

help:
	@grep -E '$(RULE_AND_DESC_REGEX)' $\{COMMAND_LIST\} |sed 's/\\\//g' |awk 'BEGIN {FS = ": ## "}; {printf "\033[36m%-30s\033[0m %s\n", $\$1, $\$2}'

fzf: ## Search for fzf and run the target rule
	@$(MAKE) -s help \
	| fzf --ansi \
	| cut -d ' ' -f1 \
	| xargs -I{} $(MAKE) {}

get_git_tag:
	$(eval git_ver = $(shell git describe --tags --dirty --abbrev=0))
	$(eval git_ver_verbose = $(shell git describe --tags --dirty))

.PHONY: $1
$1: ## comment
	@false
