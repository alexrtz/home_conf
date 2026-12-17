##### Development #####

function _detect_latest_build_dir
{
    local latest_file=""
    local latest_time=0

    if [ ! -d "build" ]
		then
        return
    fi

    is_latest_build_file() {
        local file="$1"
        if [ -f "$file" ]
				then
            local file_time=$(stat -c %Y "$file" 2>/dev/null || stat -f %m "$file" 2>/dev/null)
            if [ "$file_time" -gt "$latest_time" ]
						then
                latest_time=$file_time
                latest_file="$file"
            fi
        fi
    }

		for build_file in `find build -name Makefile -o -name build.ninja`
		do
				is_latest_build_file $build_file
		done

    if [ -n "$latest_file" ]
		then
        dirname "$latest_file"
    fi
}

function b
{
    nb_processes=10

    if [[ "$1" =~ ^[1-9][0-9]*$ ]]
    then
        nb_processes=$1
    fi

    local build_dir=$(_detect_latest_build_dir)

		if [ -n "$build_dir" ]
		then
				[ -f "$build_dir/build.ninja" ] && ninja -C "$build_dir" -j $nb_processes && return
				[ -f "$build_dir/Makefile" ] && make -C "$build_dir" -j $nb_processes && return
		else
				echo "No build file found"
		fi
}


function flamegraph
{
    if [ $# -lt 1 ]
    then
        echo "Usage: flamegraph <perf.data> [output.svg]"
        return 1
    fi

    local input="$1"
    local output="${2:-${input%.data}.svg}"

    if [ ! -f "$input" ]
    then
        echo "Error: '$input' is not a valid file"
        return 1
    fi

    for tool in perf stackcollapse-perf.pl flamegraph.pl
    do
        if ! command -v $tool &> /dev/null
        then
            echo "Error: $tool is not installed"
            return 1
        fi
    done

    perf script -i "$input" | stackcollapse-perf.pl | flamegraph.pl > "$output"

    if [ $? -eq 0 ]
    then
        echo "Created: $output"
    else
        echo "Error: Failed to generate the flamegraph"
        return 1
    fi
}

function merge_json_files
{
    if [ "$#" -ne 3 ]; then
        echo "Usage: merge_json_files <file1.json> <file2.json> <output.json>"
        return 1
    fi

    local file1="$1"
    local file2="$2"
    local output_file="$3"

    if [ ! -f "$file1" ]; then
        echo "Error: Input file '$file1' not found."
        return 1
    fi

    if [ ! -f "$file2" ]; then
        echo "Error: Input file '$file2' not found."
        return 1
    fi

    # Check if jq is installed
    if ! command -v jq &> /dev/null
    then
        echo "Error: jq is not installed. Please install jq to use this function."
        return 1
    fi

    jq -s 'add | unique_by(.file)' "$file1" "$file2" > "$output_file"
}


##### File and directory management #####

function mkcd
{
    mkdir -p $1
    cd  $1
}

function bk
{
		FILENAME=$1

		if [ -z "$FILENAME" ]
		then
				echo "Usage: bk <filename>"
				return 1
		fi

		if [ ! -e "$FILENAME" ]
		then
				echo "Error: '$FILENAME' is not a valid file"
				return 1
		fi

		mv "$FILENAME" "$FILENAME.bk"
}


function c
{
		if [ -z "$1" ]; then
				echo "Usage: c <file-or-directory> [output.zst|output.tar.zst]"
				return 1
		fi

		local input="$1"
		local outfile="$2"

		if [ ! -e "$input" ]; then
				echo "Error: '$input' does not exist."
				return 1
		fi

		if [ -z "$outfile" ]; then
				if [ -d "$input" ]; then
						outfile="${input%/}.tar.zst"
				else
						outfile="${input}.zst"
				fi
		fi

		if [ -d "$input" ]; then
				tar -cf - "$input" | zstd -T0 -19 -o "$outfile"
		elif [ -f "$input" ]; then
				zstd -T0 -19 -o "$outfile" "$input"
		else
				echo "Error: '$input' is neither a file nor a directory."
				return 1
		fi
}

function x
{
    if [ -z "$1" ]; then
        echo "Usage: extract <archive>"
        return 1
    elif [ ! -f "$1" ]; then
        echo "Error: '$1' is not a valid file"
        return 1
    fi

    case "$1" in
        *.tar.bz2)   tar xjf "$1"    ;;
        *.tar.gz)    tar xzf "$1"    ;;
        *.tar.xz)    tar xJf "$1"    ;;
        *.tar.zst)   unzstd "$1" && tar xf "${1%.zst}" ;;
        *.tar)       tar xf "$1"     ;;
        *.tbz2)      tar xjf "$1"    ;;
        *.tgz)       tar xzf "$1"    ;;
        *.bz2)       bunzip2 "$1"    ;;
        *.gz)        gunzip "$1"     ;;
        *.xz)        unxz "$1"       ;;
        *.zst)       unzstd "$1"     ;;
        *.zip)       unzip "$1"      ;;
        *.rar)       unrar x "$1"    ;;
        *.7z)        7z x "$1"       ;;
        *.tar.lz)    lzip -d "$1" && tar xf "${1%.lz}" ;;
        *.lzma)      unlzma "$1"     ;;
        *.lz)        lzip -d "$1"    ;;
        *.Z)         uncompress "$1" ;;
        *)           echo "Error: cannot extract '$1' — unsupported format" ;;
    esac
}


##### Find and open files #####

function f
{
    rm -f ~/.config/mine/tmp_find_results

    n=1;

    for i in $(find . -iname \*$1\*); do
        echo "$n $i"
        echo "$n $i" >> ~/.config/mine/tmp_find_results
        n=$(($n+1))
    done
}

function en
{
    [ -f ~/.config/mine/tmp_find_results ] || (printf "No find results to look into\n" && exit 1)

    for i in $*; do
        FILENAME=$(awk "/^$i / { print \$2 }" ~/.config/mine/tmp_find_results)
        emacsclient -n "$FILENAME"
    done
}

function cn
{
    [ -f ~/.config/mine/tmp_find_results ] || (printf "No find results to look into\n" && exit 1)

    DIRNAME=$(awk "/^$1 / { print \$2 }" ~/.config/mine/tmp_find_results)
    cd $DIRNAME
}


##### Containers #####

function docker_purge_images
{
    for i in `docker images|grep none|awk -F" " '{print $3}'`; do docker rmi $i; done
}

function docker_purge_containers
{
    for i in `docker ps -a | grep -v 'CONTAINER ID' | cut -d' ' -f1`; do docker stop $i; docker rm $i; done
}


##### Tmux #####

function term
{
		if tmux -L term has-session -t term 2>/dev/null; then
				tmux -L term attach-session -t term
		else
				tmux -L term new-session -s term &&
						tmux -L term run-shell ~/.config/tmux/plugins/tmux-resurrect/scripts/save_restore.sh restore &&
				tmux -L term attach-session -t term
		fi
}


##### Version Control #####

# git conflicted
function gconflicted
{
    for i in `git status -s | grep -v "^\#" | awk '/^(UU|AA) / { print $2} '`; do emacsclient -n $i; done
}

# git grep
function gg
{
    if [ -z "$1" ]
    then
        echo "A string/regex should be passed as first argument of this command"
    fi

    git grep $1 $(git rev-list --all)
}

# git last 10 modified branches
function glmb
{
    for branch in `git branch -r | grep -v HEAD`;do echo -e `git show --format="%ci %cr" $branch | head -n 1` \\t$branch; done | sort -r | head -n 10
}

# git modified
function gmodified
{
    for i in `git status -s | grep -v \? | sed -re 's/^[ ]?[AM]{1,2} //'`; do emacsclient -n $i; done
}

function svn_conflicted
{
    for i in `svn st | grep -E '^[ ]?C' | cut -d' ' -f8`; do emacsclient -n $i; done
}

##### Micromamba #####

function mm_show_versions
{
		micromamba search "^$1$" --json \
				| jq -r '.result.pkgs[].version' \
				| sort -V \
				| uniq
}

function man
{
      env \
         LESS_TERMCAP_mb=$(printf "\e[1;31m") \
         LESS_TERMCAP_md=$(printf "\e[1;31m") \
         LESS_TERMCAP_me=$(printf "\e[0m") \
         LESS_TERMCAP_se=$(printf "\e[0m") \
         LESS_TERMCAP_so=$(printf "\e[1;44;33m") \
         LESS_TERMCAP_ue=$(printf "\e[0m") \
         LESS_TERMCAP_us=$(printf "\e[1;32m") \
               man "$@"
}


function resize_image
{
    if [ $# -lt 3 ]
    then
        echo "Usage: resize_image <image-file> <factor> <output-file>"
        echo "Example: resize_image a.jpg 50 a_output.jpg"
        return 1
    fi

    local input="$1"
    local factor="$2"
    local output="$3"

    if [ ! -f "$input" ]
    then
        echo "Error: '$input' is not a valid file"
        return 1
    fi

    convert "$input" -resize ${factor}% "$output"

    if [ $? -eq 0 ]
    then
        echo "Created: $output"
    else
        echo "Error: Failed to resize image"
        return 1
    fi
}


##### Brightness control #####

function cb
{
    luminosity=$1

    if [ -z "$luminosity" ]
    then
        echo "Pass the desired luminosity percentage (1 - 100) as the first argument"
        return 1
    fi

    for i in $(ddccontrol -p 2> /dev/null |  grep " - Device" | cut -d: -f3)
    do
        ddccontrol -r 0x10 -w $luminosity dev:$i > /dev/null 2>&1
    done
}
