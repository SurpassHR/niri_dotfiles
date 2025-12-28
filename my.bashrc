#!/usr/bin/zsh

function check_curr_os() {
	if [ "$(uname)" = "Linux" ]; then
		echo "linux"
	elif [ "$OS" = "Windows_NT" ]; then
		echo "win"
	else
		echo ""
	fi
}

export CURR_OS=`check_curr_os`

alias gs="git status 2>/dev/null"
alias s="git status 2>/dev/null"
alias gl="git log --graph --all --branches --abbrev 2>/dev/null"
alias glo="git log --graph --all --branches --abbrev --oneline 2>/dev/null"
alias b="git --no-pager branch -vv 2>/dev/null"
alias w=which

alias vpip="`git rev-parse --show-toplevel 2>/dev/null`/venv/Scripts/python.exe -m pip"

function source_activate() {
	git_working_dir="$1"

	# check script location
	script_location="Scripts"
	if [ "$CURR_OS" = "win" ]; then
		script_location="Scripts"
	elif [ "$CURR_OS" = "linux" ]; then
		script_location="bin"
	else
		return -1
	fi

	venv_act="${git_working_dir}/venv/${script_location}/activate"
	dot_venv_act="${git_working_dir}/.venv/${script_location}/activate"

	if [ -f $venv_act ]; then
		source $venv_act
	elif [ -f $dot_venv_act ]; then
		source $dot_venv_act
	fi
}

# automatically activate venv from the top level of current git repo
function activate_root_venv() {
	git_working_dir="${PWD}"
	if [[ $# -ne 0 && "$1" = "root" ]]; then
		git_working_dir=`git rev-parse --show-toplevel 2>/dev/null`
	fi

	# find top level of current git repo
	source_activate ${git_working_dir}
}

activate_root_venv

function update_repo() {
	if [ $(git status --porcelain | wc -l) -gt 0 ]; then
		stash_prompt='git stash &&'
		unstash_prompt='&& git stash pop'
	fi
	eval "$stash_prompt git pull --ff-only $unstash_prompt"
}

alias get_ssh_pub_key="cat ~/.ssh/id_rsa.pub"
alias get_ssh_private_key="cat ~/.ssh/id_rsa"
alias act=activate_root_venv
alias ls="ls --color=auto"

export PYTHONUTF8=1
export UV_LINK_MODE=copy

alias code="code --force-device-scale-factor=1 --high-dpi-support=true"

function copy() {
	if [[ $# -eq 0 ]]; then
		return
	fi

	cat $1 | wl-copy
}
