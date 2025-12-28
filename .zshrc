# 1. [必须放在最开头] Instant Prompt 初始化 (只保留一份)
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# 2. Oh My Zsh 基础设置
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

plugins=(
  git
  #zsh-autosuggestions
  #fast-syntax-highlighting
  #zsh-history-substring-search
)

# 加载 Oh My Zsh
source $ZSH/oh-my-zsh.sh

# 3. 基础选项与快捷键
setopt histignorealldups sharehistory
bindkey -e
HISTSIZE=1000
SAVEHIST=1000
HISTFILE=~/.zsh_history

# 自动补全
autoload -Uz compinit
compinit

# ---------------------------------------------------------
# 注意：删除了 promptinit 和 prompt adam1，因为它们会覆盖 P10k
# ---------------------------------------------------------

# 4. 加载其他配置
# 如果 my.bashrc 里有 ls 等输出，建议将其输出重定向到空，防止 Instant Prompt 报错
source ~/my.bashrc > /dev/null

# 5. [必须放在末尾] 加载 P10k 样式并收尾
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
(( ! ${+functions[p10k]} )) || p10k finalize

# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
__conda_setup="$('/home/hr/miniforge3/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__conda_setup"
else
    if [ -f "/home/hr/miniforge3/etc/profile.d/conda.sh" ]; then
        . "/home/hr/miniforge3/etc/profile.d/conda.sh"
    else
        export PATH="/home/hr/miniforge3/bin:$PATH"
    fi
fi
unset __conda_setup
# <<< conda initialize <<<

