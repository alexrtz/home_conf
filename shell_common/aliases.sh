alias h="history"

alias l="ls --color=auto"
alias ls="ls --color=auto"
alias ll="ls --color -l"

alias rm="rm -i"

alias u=uncompress_file

alias m=make
alias n=ninja

alias bi="b install"

# These models do not work with my GPU
# TODO aor: find the right ones for my machine
alias claude-local-q3-8b="$CLAUDE_LOCAL_VARIABLES ANTHROPIC_MODEL=qwen3:8b claude"
#alias claude-local-smart="export ANTHROPIC_MODEL=qwen2.5-coder:14b && claude"

alias dpump="pump make -j 6"

alias cmkae="cmake"
alias cmaek="cmake"
alias cmb="cmake . -B build"
alias dcmake="rm -f CMakeCache.txt; cmake .. -DCMAKE_C_COMPILER=/usr/lib/distcc/gcc -DCMAKE_CXX_COMPILER=/usr/lib/distcc/g++"
alias cmaker="rm -f CMakeCache.txt; cmake .. -DCMAKE_BUILD_TYPE:STRING=release"
alias dcmaker="rm -f CMakeCache.txt; cmake .. -DCMAKE_C_COMPILER=/usr/lib/distcc/gcc -DCMAKE_CXX_COMPILER=/usr/lib/distcc/g++ -DCMAKE_BUILD_TYPE:STRING=release"

alias grpe="grep"
alias mysqldump="mysqldump --opt -e -B"

alias bc="bc -l"

alias dfr="df -Ph | grep LOCAL | cut -d' ' -f '9'"

alias v="vim"
alias e="emacs"
alias ec="emacsclient -n"

alias p=python3
alias mvenv="python3 -m venv venv && . venv/bin/activate && python -m pip install  --upgrade pip setuptools"

alias pg_data_dump="pg_dump -a bss |grep -v '^\(--\)\?$'|grep -v 'PostgreSQL database dump' | grep -v '^SET' | grep -v '^--Name' | grep -v '^SELECT'"

alias pt="parquet-tools"

alias qm="qmake \"CONFIG += silent\" -r"

alias g="git"
alias ga="g a"
alias gci="g ci"
alias gco="g co"
alias gcp="g cp"
alias gll="g ll"
alias gnb="g nb"
alias gst="g st"
alias gsr="git svn rebase"

alias gk="gitk"


ACK=ack
which ack > /dev/null 2>&1 || ACK=ack-grep
alias ack="$ACK --smart-case -s"
alias ackcpp="$ACK --cpp"

alias agcm="ag --cmake"
alias agcpp="ag --cpp"
alias agpy="ag --python"
alias agrs="ag --rust"

alias rg="rg -i"
alias rgcm="rg -i --type cmake"
alias rgcpp="rg -i --type cpp"
alias rgpy="rg -i --type python"
alias rgrs="rg -i --type rust"

alias t="touch ~/tmp/trigger"

alias show_upgrades="apt-get -s upgrade| awk -F'[][() ]+' '/^Inst/{printf \"Prog: %s\tcur: %s\tavail: %s\n\", \$2,\$3,\$4}'"

alias dpi=docker_purge_images
alias dpc=docker_purge_containers

alias lssh="grep -P \"^Host ([^*]+)$\" $HOME/.ssh/config | sed 's/Host //'"
alias killsshagent="killall ssh-agent; rm -f ~/.ssh/sock"

alias mm="micromamba"
alias mm_export="micromamba env export --no-build | grep -v -e \"^prefix: \" -e \"^  - _go_select=\" > $HOME/Documents/home_conf/micromamba/environment.yml"
alias mm_file_update="micromamba env update --file $HOME/Documents/home_conf/micromamba/environment.yml"
alias mm_update_all="micromamba update --all --no-allow-downgrade"

alias pip_export="python3 -m pip freeze | grep -v '@ file:' > $HOME/Documents/home_conf/micromamba/requirements.txt"
alias pip_install="python3 -m pip install -r $HOME/Documents/home_conf/micromamba/requirements.txt"

alias yt="yt-dlp -o \"%(upload_date)s_%(title)s\""
