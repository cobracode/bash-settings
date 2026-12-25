echo 'BEGIN ned-mac.sh'

# Set strict mode for non-interactive shells
[[ $- != *i* ]] && set -Eeuo pipefail

# set -Eeuo pipefail
IFS=$'\n\t'

# disable globbing (aggressive for most cases so disable by default)
# set -f

# debug only
# set -x

# trap 'echo "Error: Command \"$BASH_COMMAND\" failed at line $LINENO" >&2' ERR

# Set variables ---------------------------

export ICLOUD_PATH="${HOME}/Library/Mobile Documents/com~apple~CloudDocs"
# export OBSIDIAN_VAULT="${HOME}/Documents/Obsidian Vault"
export OBSIDIAN_VAULT="${ICLOUD_PATH}/../iCloud~md~obsidian/Documents/BaseVault"
export DEV_PATH="${HOME}/dev"
export REPO_PATH="${DEV_PATH}/repos"
export BASH_SETTINGS_PATH="${REPO_PATH}/bash-settings"
export NED_MAC_PATH="${BASH_SETTINGS_PATH}/ned-mac.sh"
export HOSTS_PATH='/etc/hosts'
export VOICE_MEMOS_PATH="${HOME}/Library/Group Containers/group.com.apple.VoiceMemos.shared/Recordings"

# Bramble
export SSH_AUTH_SOCK='/Users/guide/Library/Application Support/app.bramble.desktop/ssh-agent.sock'

export MARS='UNDEFINED'
WEATHER_FILE="${DEV_PATH}/.weather.dat"

# Ram drive
export RAM="/Volumes/ramdisk"
export BRAVE_RAM_CACHE="${RAM}/brave-cache"
export CHROME_RAM_CACHE="${RAM}/chrome-cache"

# App cache dirs
export SPOTIFY_CACHE="${HOME}/Library/Caches/com.spotify.client"


# Homebrew variables
eval "$(/opt/homebrew/bin/brew shellenv)"

# original prompt:
# PROMPT='%n@%m %1~ %#'
#             DAW | TIME | CMD ID | RETURN VAL | PATH
export PROMPT='%F{blue}%w%f|%F{green}%*%f|%F{yellow}%h%f|%F{red}%?%f|%F{cyan}%~%f: '

# Update PATHl
export PATH="${PATH}:${HOME}/dev/bin/ffmpeg"
export PATH="${PATH}:${HOME}/.local/bin"

# Unused for now 20250426
#export HISTFILE=/Users/ned/.ned_history

export HISTSIZE=99999
export SAVEHIST=99999
setopt hist_ignore_all_dups

export EBOOKS="${HOME}/Library/Containers/com.amazon.Lassen/Data/Library/eBooks"

# export PATH="/opt/homebrew/opt/openjdk@17/bin:$PATH"



# Aliases -------------------------------

# now taken care of upon Cursor installation
#alias code='open -b com.microsoft.vscode'

alias S="source ${NED_MAC_PATH}"
# alias S='source ~/.zprofile'


# alias R='code(~/dev/repos/bash-settings)'
# alias R='open -b com.microsoft.vscode ~/dev/repos/bash-settings'
alias R="code ${BASH_SETTINGS_PATH}"

alias ll='ls -alF'
alias la='ls -A'

alias cbrave="open -a 'Brave Browser' --args --disk-cache-dir=${BRAVE_RAM_CACHE}"
alias cchrome="open -a 'Google Chrome' --args --disk-cache-dir=${CHROME_RAM_CACHE}"
# alias clearBraveCache="rm -riv ${BRAVE_RAM_CACHE:?dflkdfjdk}/*"
alias ramSize="du -h -d 1 ${RAM} | sort -h"
alias getWeather='printf %s "${WEATHER}" | pbcopy'


# ~/.conf/mpv/mpv.conf now sets this
# alias mpv='mpv --hwdec=videotoolbox'

#alias Y='~/dev/repos/yt-dlp/dist/yt-dlp_macos_arm64 --no-mtime'
alias Y='yt-dlp --no-mtime'
alias python='python3'
alias spot='pushd ~/dev/repos/onthespot/src; python -m onthespot; popd'

# Linux
#alias l='ls -a --classify --human-readable -l --reverse -t'

# Mac
alias aliases='alias | sort'
alias l='ls -alFGhrt'
alias history='history -500'
alias networkUp='watch -n 3 ping -c 1 google.com'
alias networkStats='networkStats'
alias publicIp='curl ifconfig.me'
alias localIp='ipconfig getifaddr en0'
alias t='my_traceroute'
alias c='curl --connect-timeout 5 --verbose astro.com'
alias brewSpace='du -sch $(brew --cellar)/*/* | sed "s|$(brew --cellar)/\([^/]*\)/.*|\1|" | sort -k1h'
alias crypt="pushd ${REPO_PATH}/crypt; uv run python main.py &; popd"
# alias crypt="pushd ${REPO_PATH}/crypt; source .venv/bin/activate; python main.py & deactivate; popd"
alias priv='open -a "Google Chrome" --args --incognito --enable-logging --v=1'
alias flushDns='sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder'
alias openHosts="sudo mv -v ${HOSTS_PATH} ${HOSTS_PATH}-open"
alias closeHosts="sudo mv -v ${HOSTS_PATH}-open ${HOSTS_PATH}"
alias checkHosts="head -n 50 ${HOSTS_PATH}"
alias grepF='grep -F'
alias sizes='du -h -d 1 | sort -hr'

# RAM Drive
alias createRamdrive="zsh ${BASH_SETTINGS_PATH}/scripts/createRamdisk.zsh 8192"

# Font smoothing
alias checkFontSmoothing='defaults read -g AppleFontSmoothing'
alias resetFontSmoothing='defaults delete -g AppleFontSmoothing'

# Set value 0-3
alias setFontSmoothing='defaults write -g AppleFontSmoothing -int '


# Git --------
alias ga='git add'
alias gb='git branch -vvv'
alias gba='git branch --all -vvv'
alias gd='git diff'
alias gs='git status'
alias gf='git fetch --prune'
alias gl='git log --oneline --graph'
alias gsp='git stash save && git pull && git stash pop'
alias gp='git pull'

# Editing -------
alias ffprobe='ffprobe -hide_banner'
alias ffmpeg='ffmpeg -hide_banner'
alias Yold='youtube-dl --no-overwrites --no-mtime'





# Functions -----------------------------
# function code {
#     file = $1
#     open -b com.microsoft.vscode ${file}
# }

ip() {
    local iface local_ip public_ip

    # Primary interface used for default outbound traffic (e.g., en0, en1, utun*)
    iface=$(route -n get default 2>/dev/null | awk '/interface:/ { print $2; exit }')

    if [[ -n "$iface" ]]; then
        local_ip=$(ipconfig getifaddr "$iface" 2>/dev/null)
    fi

    # Fallback: first non-loopback interface with an active IPv4 address
    if [[ -z "$local_ip" ]]; then
        local_ip=$(ifconfig | awk '
            /^[a-zA-Z0-9]+:/ { iface = substr($1, 1, length($1)-1) }
            $1 == "inet" && iface !~ /^lo/ { print $2; exit }
        ')
    fi

    public_ip=$(curl -fsS --max-time 2 https://ifconfig.me || true)

    echo "interface: ${iface:-none}"
    echo "local IP:  ${local_ip:-unavailable}"
    echo "public IP: ${public_ip:-unavailable}"
}

play() {
    mpv "${@:-.}"
}
alias splay='play --shuffle'

vaultBackupFunc() {
    # Ensure the vault variable is set and exists
    if [[ -z "${OBSIDIAN_VAULT}" ]] || [[ ! -d "${OBSIDIAN_VAULT}" ]]; then
        echo "Error: OBSIDIAN_VAULT is not set or is not a valid directory." >&2
        return 1
    fi

    # Use a subshell (...) so you don't even need pushd/popd; 
    # it isolates the directory change completely.
    backup_path1="${HOME}/Documents/obsidian-backups"
    backup_path2="${ICLOUD_PATH}/obsidian-backups"
    vault_parent_dir="$(dirname "${OBSIDIAN_VAULT}")"
    vault_name="$(basename "${OBSIDIAN_VAULT}")"
    filename="vault-$(date +%Y%m%d-%H%M%S).zip"
    backup_file1="${backup_path1}/${filename}"
    backup_file2="${backup_path2}/${filename}"
    keep_count=10

    mkdir -vp "${backup_path1}"
    mkdir -vp "${backup_path2}"

    # Ensure iCloud files are locally materialized before zipping
    brctl download "${OBSIDIAN_VAULT}" 2>/dev/null || true

    # Create the new archive inside backup_path
    (
        cd "${vault_parent_dir}"
        zip -r "${backup_file1}" "${vault_name}"
        zip -r "${backup_file2}" "${vault_name}"
    )

    # Verify archive exists and is non-empty before rotating old backups
    [[ -s "${backup_file1}" ]] || { echo "Backup1 archive missing or empty: ${backup_file1}" >&2; exit 1; }
    [[ -s "${backup_file2}" ]] || { echo "Backup2 archive missing or empty: ${backup_file2}" >&2; exit 1; }

    # List matching archives newest-first (Om = reverse modification time, N = nullglob)
    backup1s_newest_first=("${backup_path1}"/vault-*.zip(omN))

    if (( ${#backup1s_newest_first[@]} > keep_count )); then
        old_backup1s=("${backup1s_newest_first[@]:$keep_count}")
        mv -v "${old_backup1s[@]}" "${HOME}/.Trash/"
    fi

    # List matching archives newest-first (Om = reverse modification time, N = nullglob)
    backup2s_newest_first=("${backup_path2}"/vault-*.zip(omN))

    if (( ${#backup2s_newest_first[@]} > keep_count )); then
        old_backup2s=("${backup2s_newest_first[@]:$keep_count}")
        mv -v "${old_backup2s[@]}" "${HOME}/.Trash/"
    fi
}




function printCommandHeader {
    local cmd="${1:-'NO COMMAND SPECIFIED'}"

    echo '---------------'
    echo 'Running command'
    echo '---------------'
    echo
    echo "${cmd}"
    echo
    echo '---------------'
}


# ramdisk_size <MB>
function ramdisk_size {
    local usage='Usage: ramdisk_size <MB>'

    if (( "$#" < 1 )); then
        echo "${usage}"
        return
    fi

    local mb="${1:-0}"
    local result="$(( ${mb} * 1024 * 1024 / 512 ))"
    echo "${result}"
}

function ramdisk {
    local usage='Usage: ramdisk <MB> <name>'

    if (( "$#" < 1 )); then
        echo "${usage}"
        return 1
    fi

    local mb="${1:-100}"
    local name="${2:-ramdisk}"
    
    # Ensure size calculation is successful
    local sectors="$(ramdisk_size ${mb})"

    echo " -> 512-byte sectors: [${sectors}]"

    if (( "${sectors}" < 100 )); then
        echo "Error: Sectors [${sectors}] must be >= 100"
        return
    fi

    # 1. Attach and capture device path
    local ram_device=$(hdiutil attach -nomount "ram://${sectors}")
    
    if [[ -z "${ram_device}" ]]; then
        echo "Error: Failed to create RAM drive"
        return 1
    fi

    # 2. Erase/Format
    if diskutil erasevolume APFSX "${name}" "${ram_device}"; then
        # 3. Post-mount tweaks
        mdutil -i off "/Volumes/${name}"
        sudo tmutil addexclusion "/Volumes/${name}"
        echo "RAM Disk '${name}' created at ${ram_device}"
    else
        echo "Error: Failed to format volume."
        hdiutil detach "${ram_device}"
        return 1
    fi
}

# ramdisk <MB> <name>
function ramdiskOld {
    local usage='ramdisk <MB> <name>'

    if [ "$#" -lt 1 ]; then
        echo "${usage}"
        return
    fi

    local mb="$1"
    local name="${2:-ramdisk}"
    local size="$(ramdisk_size ${mb})"

    local ramdisk=$(hdiutil attach -nomount "ram://${size}")
    diskutil erasevolume APFSX "${name}" "${ramdisk}"
    mdutil -i off "/Volumes/${name}" #>/dev/null 2>&1
    tmutil addexclusion "/Volumes/${name}" #>/dev/null 2>&1
}



function my_traceroute {
    local host="${1:-google.com}"
    local maxHops="${2:-3}"
    echo 'my_traceroute <maxhops:3> <host:google.com>'

    local cmd="traceroute -m ${maxHops} -q 1 -v ${host} 28"

    printCommandHeader "${cmd}"
    eval "${cmd}"
}

# shrinkAudioFunc <media file>
function shrinkAudioFunc {
    if [ "$#" -ne 1 ]; then
        echo 'shrinkAudioFunc <media file>'
        return
    fi

    local mediaFile="$1"
    local cmd="ffmpeg -i ${mediaFile} -ac 1 -c:a libopus -b:a 6k -bandwidth narrowband -application voip -vbr on -frame_duration 60 ${mediaFile}-shrunk.opus"

    printCommandHeader "${cmd}"
    eval "${cmd}"
}


# extractAudio <media file> <output file>
function extractAudioFunc {
    if [ "$#" -ne 2 ]; then
        echo 'extractAudio <media file> <output file>'
        return
    fi

    local mediaFile="$1"
    local outputFile="$2"
    
    local cmd="ffmpeg -i ${mediaFile} -map 0:a -c:a copy ${outputFile}"

    printCommandHeader "${cmd}"
    eval "${cmd}"
}

# extractVideo <media file> <output file>
function extractVideoFunc {
    if [ "$#" -ne 2 ]; then
        echo 'extractVideo <media file> <output file>'
        return
    fi

    local mediaFile="$1"
    local outputFile="$2"
    
    local cmd="ffmpeg -i ${mediaFile} -map 0:v -c:v copy ${outputFile}"

    printCommandHeader "${cmd}"
    eval "${cmd}"
}

function imageSongFunc {
    if [ "$#" -ne 3 ]; then
        echo 'imageSongFunc <image file> <song file> <output file>'
        return
    fi

    local imageFile="$1"
    local songFile="$2"
    local outputFile="$3"

    local cmd="ffmpeg -loop 1 -framerate 1 -i ${imageFile} -i ${songFile} -c:v libx265 -c:a copy -shortest -pix_fmt yuv420p ${outputFile}"

    printCommandHeader "${cmd}"
    eval "${cmd}"
}

function cutVideoFunc {
    if [ "$#" -ne 4 ]; then
        echo 'cutVideoFunc <input file> <start hh:mm:ss> <end hh:mm:ss> <output file>'
        return
    fi

    local inputFile="$1"
    local start="$2"
    local end="$3"
    local outputFile="$4"

    local cmd="ffmpeg -i '${inputFile}' -ss ${start} -to ${end} -c copy ${outputFile}"

    printCommandHeader "${cmd}"
    eval "${cmd}"
}

function convertVideoTrackCrfFunc {
    local duration=""
    local videoFilters=""
    local volumeDb=""

    local positional=()

    while [[ "$#" -gt 0 ]]; do
        case "$1" in
            --duration=*)
                duration="${1#--duration=}"
                shift
                ;;
            --duration)
                duration="$2"
                shift 2
                ;;
            --videoFilters=*)
                videoFilters="${1#--videoFilters=}"
                shift
                ;;
            --videoFilters)
                videoFilters="$2"
                shift 2
                ;;
            --volumeDb=*)
                volumeDb="${1#--volumeDb=}"
                shift
                ;;
            --volumeDb)
                volumeDb="$2"
                shift 2
                ;;
            *)
                positional+=("$1")
                shift
                ;;
        esac
    done

    if [ "${#positional[@]}" -lt 5 ]; then
        echo 'convertVideoTrackCrf <media file> <height> <fps> <crf> <output file> [<duration>] [--volumeDb <dB>]'
        echo '  Optional: --duration (seconds), --volumeDb=<dB> or --volumeDb <dB> (ffmpeg volume filter; re-encodes audio as AAC)'
        return
    fi

    local mediaFile="${positional[1]}"
    local height="${positional[2]}"
    local fps="${positional[3]}"
    local crf="${positional[4]}"
    local outputFile="${positional[5]}"
    local cmd=''
    local audioCodecArgs='-acodec copy'
    local videoFiltersArgs=''

    if [[ -n "${volumeDb}" ]]; then
        # opus currently not supported, but would use it if so
        audioCodecArgs="-af 'volume=${volumeDb}dB' -c:a aac"
    fi

    if [[ -n "${videoFilters}" ]]; then
        videoFiltersArgs="-vf 'format=rgb24,${videoFilters},scale=-2:${height}, fps=${fps},format=yuv420p'"
        # videoFiltersArgs="-vf 'format=rgb24,${videoFilters},scale=-2:${height}, fps=${fps},format=yuv420p'"
    else
        videoFiltersArgs="-vf 'scale=-2:${height}, fps=${fps}'"
    fi

    if [[ -n "${duration}" ]]; then
        cmd="ffmpeg -i ${mediaFile} ${videoFiltersArgs} -to ${duration} ${audioCodecArgs} -c:v libx265 -crf ${crf} -tag:v hvc1 ${outputFile}"
        # cmd="ffmpeg -i ${mediaFile} ${videoFiltersArgs} -to ${duration} ${audioCodecArgs} -c:v hevc_videotoolbox -q:v ${crf} -tag:v hvc1 ${outputFile}"
        # cmd="ffmpeg -i ${mediaFile} -to ${duration} ${audioCodecArgs} -c:v libx265 -crf ${crf} -vf 'scale=-2:${height}, fps=${fps}' ${outputFile}"
    else
        cmd="ffmpeg -i ${mediaFile} ${videoFiltersArgs} ${audioCodecArgs} -c:v libx265 -crf ${crf} -tag:v hvc1 ${outputFile}"
        # cmd="ffmpeg -i ${mediaFile} ${videoFiltersArgs} ${audioCodecArgs} -c:v hevc_videotoolbox -q:v ${crf} -tag:v hvc1 ${outputFile}"
        # cmd="ffmpeg -i ${mediaFile} ${audioCodecArgs} -c:v libx265 -crf ${crf} -vf 'scale=-2:${height}, fps=${fps}' ${outputFile}"
    fi

    printCommandHeader "${cmd}"
    eval "${cmd}"
}

function convertVideoTrackFunc {
    if [ "$#" -ne 5 ]; then
        echo 'convertVideoTrack <media file> <width> <fps> <bitrate> <output file>'
        return
    fi

    local mediaFile="$1"
    local width="$2"
    local fps="$3"
    local bitrate="$4"
    local outputFile="$5"

    echo "ffmpeg -i ${mediaFile} -map 0:v -c:v libx265 -b:v ${bitrate} -vf scale=-2:${width}, fps=${fps} -preset veryfast ${outputFile}"
    ffmpeg -i "${mediaFile}" -map 0:v -c:v libx265 -b:v "${bitrate}" -vf "scale=-2:${width}, fps=${fps}" -preset veryfast "${outputFile}"
}


# Run ffmpeg -h encoder=hevc_videotoolbox to list options specific to hevc_videotoolbox.
# Use -b:v to control quality in terms of target bitrate.
# Use -q:v for quality control between 1 and 100 (higher is better).
# -crf is only for libx264, libx265, libvpx, and libvpx-vp9. It will be ignored by other encoders. It will also ignore -preset.
# hevc_videotoolbox isn't as good as libx265, but it is fast

# convertVideoTrackFunc - Universal video conversion with named parameters
# Required: --mediaFile, --outputFile
# Optional: --height, --width, --fps, --crf, --bitrate, --duration, --preset, --copyAudio, --vcodec
# Usage: convertVideoTrackFunc --mediaFile=input.mp4 --outputFile=output.mp4 --height=720 --fps=30 --crf=23
function convertVideoFunc {
    local mediaFile=""
    local outputFile=""
    local height=720
    local width=""
    local fps=24
    local crf=40
    local bitrate=""
    local duration=
    local preset='medium'
    local copyAudio=false
    local useVideoToolboxEncoder=false
    local videoToolboxQuality=50
    local videoCodec='libx265'
    local previewOnly=false

    # Define valid options array for reuse in help message
    local validOptions=(
        "height"
        "width"
        "fps"
        "crf"
        "bitrate"
        "duration"
        "preset"
        "copyAudio"
        "useVideoToolbox"
        "preview"
    )

    # Helper function to generate options help text
    local generateOptionsHelp() {
        local opts=""
        for opt in "${validOptions[@]}"; do
            if [ -n "${opts}" ]; then
                opts="${opts}, --${opt}"
            else
                opts="--${opt}"
            fi
        done
        echo "${opts}"
    }

    # Parse named parameters
    while [ "$#" -gt 0 ]; do
        case "$1" in
            --mediaFile=*)
                mediaFile="${1#*=}"
                shift
                ;;
            --mediaFile)
                mediaFile="$2"
                shift 2
                ;;
            --preview)
                previewOnly=true
                shift
                ;;
            --outputFile=*)
                outputFile="${1#*=}"
                shift
                ;;
            --outputFile)
                outputFile="$2"
                shift 2
                ;;
            --height=*)
                height="${1#*=}"
                shift
                ;;
            --height)
                height="$2"
                shift 2
                ;;
            --width=*)
                width="${1#*=}"
                shift
                ;;
            --width)
                width="$2"
                shift 2
                ;;
            --fps=*)
                fps="${1#*=}"
                shift
                ;;
            --fps)
                fps="$2"
                shift 2
                ;;
            --crf=*)
                crf="${1#*=}"
                shift
                ;;
            --crf)
                crf="$2"
                shift 2
                ;;
            --bitrate=*)
                bitrate="${1#*=}"
                shift
                ;;
            --bitrate)
                bitrate="$2"
                shift 2
                ;;
            --duration=*)
                duration="${1#*=}"
                shift
                ;;
            --duration)
                duration="$2"
                shift 2
                ;;
            --preset=*)
                preset="${1#*=}"
                shift
                ;;
            --preset)
                preset="$2"
                shift 2
                ;;
            --copyAudio)
                copyAudio=true
                shift
                ;;
            --useVideoToolbox)
                useVideoToolboxEncoder=true
                videoCodec='hevc_videotoolbox'
                shift
                ;;
            --useVideoToolbox,*)
                useVideoToolboxEncoder=true
                videoCodec='hevc_videotoolbox'
                videoToolboxQuality="${1#*,}"
                shift
                ;;
            *)
                echo "Unknown parameter: $1"
                echo "Usage: convertVideoTrackOptions --mediaFile=<file> --outputFile=<file> [options]"
                echo "Options: $(generateOptionsHelp)"
                return 1
                ;;
        esac
    done

    # Validate required parameters
    if [ -z "${mediaFile}" ] || [ -z "${outputFile}" ]; then
        echo "Error: --mediaFile and --outputFile are required"
        echo "Usage: convertVideoTrackOptions --mediaFile=<file> --outputFile=<file> [options]"
        return 1
    fi

    # Build ffmpeg command
    local cmd="ffmpeg -i \"${mediaFile}\""

    # Add duration if specified
    if [ -n "${duration}" ]; then
        cmd="${cmd} -to \"${duration}\""
    fi

    # Add audio handling
    if [ "${copyAudio}" = "true" ]; then
        cmd="${cmd} -acodec copy"
    else
        # Add video mapping
        cmd="${cmd} -map 0:v"
    fi

    # Add video codec
    cmd="${cmd} -c:v ${videoCodec}"

    # VideoToolbox encoder has its own quality mechanism
    if [ "${useVideoToolboxEncoder}" = true ]; then
        cmd="${cmd} -q:v ${videoToolboxQuality}"
    # Add quality control (CRF takes precedence over bitrate)
    elif [ -n "${crf}" ]; then
        cmd="${cmd} -crf ${crf}"
    elif [ -n "${bitrate}" ]; then
        cmd="${cmd} -b:v \"${bitrate}\""
    fi

    # Build video filter
    local vfParts=""
    
    # Add scaling (width takes precedence over height if both provided)
    if [ -n "${width}" ]; then
        vfParts="scale=${width}:-2"
    elif [ -n "${height}" ]; then
        vfParts="scale=-2:${height}"
    fi

    # Add fps if specified
    if [ -n "${fps}" ]; then
        if [ -n "${vfParts}" ]; then
            vfParts="${vfParts}, fps=${fps}"
        else
            vfParts="fps=${fps}"
        fi
    fi

    # Add video filter if any parts exist
    if [ -n "${vfParts}" ]; then
        cmd="${cmd} -vf \"${vfParts}\""
    fi

    # Add preset
    if [ -n "${preset}" ]; then
        cmd="${cmd} -preset ${preset}"
    fi

    # Add output file
    cmd="${cmd} \"${outputFile}\""

    # Print and execute command
    echo "${cmd}"

    if [ "${previewOnly}" = false ]; then
        #echo 'RUNNING COMMAND!'
        eval "${cmd}"
    fi
}

function moveLrfFilesFunc {
    local sourceDir="${1:-$(pwd)}"
    local destDir="lrf"
    local filePattern="*.LRF.mp4"
    local fileCount=0

    # If no files, exit
    local numLrfFiles=$(find . -type f -name "${filePattern}" | wc -c)

    echo "Number of .txt files: ${numLrfFiles}"

    if [ "${numLrfFiles}" -eq 0 ]; then
        echo "No .LRF files found in [${sourceDir}]"
        return
    fi

    local file

    for file in "${sourceDir}/${filePattern}"; do
        if [ -f "${file}" ]; then
            #mv -v "${file}" "${destDir}"
            echo "moving file ${file}"
            fileCount=$((fileCount+1))
        fi
    done
    echo "Moved [${fileCount}] LRF files from [${sourceDir}] to [${destDir}]"
}

function previewRandomFileFunc {
    local dir="${1:-$(pwd)}"

    local file=$(find "${dir}" | shuf -n 1)
    qlmanage -p "${file}"
}




# ------

function saveLastPlayedFunc {
    local favDir="${MARS}/favs"
    mkdir -pv "${favDir}"
    ln -sv "${LAST_PLAYED}" "${favDir}"
}

function replayFunc {
    mpv --mute --loop "${LAST_PLAYED}" &
}

# vidHereNonRepeatingFunc <dir>
function vidHereNonRepeatingFunc {
    local dir="$1"
    local listFile="${MARS}/list.txt"
    #local vid="$(find ${dir} -type f -size +1k -a \( -name 'Flash*' -o -iname '*.mpg' -o -iname '*.mpeg' -o -iname '*.mp4' -o -iname '*.wmv' -o -iname '*.flv' -o -name 'com.google.chrome*' \) | shuf -n 1)"
    local vid="$(find ${dir} -not -iname '*.jpg' -type f -size +100k | sort -R | head -n 1)"
    # local vid="$(find ${dir} -not -iname '*.jpg' -type f -size +100k | shuf -n 1)"

    while grep -q "${vid}" "${listFile}"; do
        echo "Video ${vid} already played"
        #vid="$(find ${dir} -type f -size +1k -a \(-iname '*.mov' -o -iname '*.tmp' -name '_Flash*' -o -iname '*.webp' -o -iname '*.gif' -o -name 'f_*' -o -iname '*.avi' -o -name 'Flash*' -o -iname '*.mpg' -o -iname '*.mpeg' -o -iname '*.mp4' -o -iname '*.wmv' -o -iname '*.flv' -o -name 'com.google.chrome*' \) | shuf -n 1)"
        vid="$(find ${dir} -not -iname '*.jpg' -type f -size +100k | sort -R | head -n 1)"
    done


    ffprobe "${vid}"

    local last=$(realpath "${vid}")
    export LAST_PLAYED="${last}"

    mpv --mute --loop "${vid}" &
    ls -lh "${vid}"
    echo "\"${vid}\""

    echo "${vid}" >> "${listFile}"
}

# combineVideoAudio <video file> <audio file> <output file> <volume>(5%) <audio bitrate>(96k)
function combineVideoAudioFunc {
    if [ "$#" -lt 3 ]; then
        echo 'combineVideoAudio <video file> <audio file> <output file> <volume>(5%) <audio bitrate>(96k)'
        return
    fi

    local videoFile="$1"
    local audioFile="$2"
    local outputFile="$3"
    local volume="${4:-0.05}"
    local audioBitrate="${5:-96}"

    ffmpeg -i "${videoFile}" -i "${audioFile}" \
        -filter_complex "[1:a]volume=${volume},aloop=loop=-1:size=2e+09[song]; [0:a][song]amix=inputs=2:duration=first[mixedAudio]" \
        -map 0:v -map "[mixedAudio]" \
        -c:v copy -c:a aac -b:a "${audioBitrate}k" \
        "${outputFile}"
}


function setWeatherFunc {
    local file="${WEATHER_FILE}"

    if [[ -f "${file}" ]] && [[ -s "${file}" ]]; then
        export WEATHER="$(cat ${file} | xargs)"
        echo 'Weather is set'
    else
        echo "⚠️ ${file} not found or empty" >&2
    fi
}



function generatePgpKey {
    # Generate key with RSA 4096 bits and no expiry for Proton Mail
    gpg --expert \
        --full-generate-key \
        --keyid-format long \
        --with-colons \
        --command-fd 0 << EOF
9
1
4096
0
y
EOF
    # Export public key to import into Proton Mail
    gpg --armor --export
}

# vidHereFunc
function vidHereFunc {
    local dir="$1"
    
    while true; do
        # 1. Find a random video
        local vid="$(find "${dir}" -type f | sort -R | head -n 1)"
        
        # If no video is found, exit the loop to prevent an infinite loop
        if [[ -z "$vid" ]]; then
            echo "No videos found in ${dir}"
            return 1
        fi

        # 2. Print the info before playing
        ffprobe "${vid}" 2>/dev/null # Suppressing stderr makes output cleaner, optional
        ls -lh "${vid}"
        echo "\"${vid}\""

        # 3. Play the video in the foreground
        mpv --mute --loop "${vid}" 2>/dev/null
        # local status=$?

        # 4. Check the exit code. If it's 2, loop again. Otherwise, break.
        if [[ $? -eq 0 ]]; then
            break
        fi
        
        echo "mpv failed. Trying next video..."
    done
}



function vidHereFuncOld {
    local dir="$1"
    # local dir="${MARS}/favs"
    #local vid="$(find ${dir} -type f -size +1k -a \( -name 'Flash*' -o -iname '*.mpg' -o -iname '*.mpeg' -o -iname '*.mp4' -o -iname '*.wmv' -o -iname '*.flv' -o -name 'com.google.chrome*' \) | shuf -n 1)"
    local vid="$(find ${dir} -type l | sort -R | head -n 1)"

    ffprobe "${vid}"

    mpv --mute --loop "${vid}" &
    ls -lh "${vid}"
    echo "\"${vid}\""
}

# Usage: <file> <position>
toggle_byte() {
    local file="$1"
    local pos="$2"
    local byte=$(dd if="$file" bs=1 count=1 skip="$pos" 2>/dev/null | xxd -p)
    local xored=$(printf "%02x" $((0x$byte ^ 0x01)))
    printf "\x$xored" | dd of="$file" bs=1 seek="$pos" conv=notrunc 2>/dev/null
}


# toggle_bytes <file> <N> - Toggle the least significant bit of each byte in the first N bytes of a file
function toggle_bytes {
    local file="$1"
    local N="$2"
    local usage='toggle_bytes<file><N>'

    if [ "$#" -ne 2 ]; then
        echo "${usage} requires exactly 2 arguments: the file and the number of bytes"
        return 1
    fi

    if [ ! -f "$file" ]; then
        echo "Error: File '$file' does not exist"
        return 1
    fi

    if ! [[ "$N" =~ ^[0-9]+$ ]] || [ "$N" -lt 1 ]; then
        echo "Error: N must be a positive integer"
        return 1
    fi

    local flipCount=0
    while [ "$flipCount" -lt "$N" ]; do
        local byte=$(dd if="$file" bs=1 count=1 skip="$flipCount" 2>/dev/null | xxd -p)
        local xored=$((0x$byte ^ 0x01))
        printf "\x$(printf '%02x' $xored)" | dd of="$file" bs=1 seek="$flipCount" conv=notrunc count=1
        flipCount=$((flipCount+1))
    done

    echo "Toggled the LSB of ${N} bytes in file '$file'"
    return 0
}





#  AWS

function awsIdentityFunc {
    #local audioBitrate="${5:-96}"
    local profile="${1:-default}"
    echo "profile: $profile"
    aws sts get-caller-identity --profile "${profile}"
}


# networkStats - Prints detailed network statistics
function networkStats {
    echo '========== NETWORK STATISTICS =========='
    echo "Timestamp: $(date '+%Y-%m-%d %H:%M:%S %Z')"
    echo

    echo '--- Interfaces ---'
    networksetup -listallhardwareports 2>/dev/null | grep -E '(Hardware Port|Ethernet Address|Device)' | paste - - - | column -t
    echo

    echo '--- IP Addresses ---'
    networksetup -getinfo Wi-Fi 2>/dev/null | grep -E '(IP address|Router|Subnet mask|DNS)'
    echo
    networksetup -getinfo Ethernet 2>/dev/null | grep -E '(IP address|Router|Subnet mask|DNS)'
    echo

    echo '--- Default Route ---'
    netstat -rn 2>/dev/null | grep 'default'
    echo

    echo '--- DNS Servers ---'
    scutil --dns 2>/dev/null | grep 'nameserver' | head -5
    echo

    echo '--- Active Connections ---'
    netstat -an 2>/dev/null | awk '/^tcp/ {print $6}' | sort | uniq -c | sort -rn | head -10
    echo

    echo '========== END NETWORK STATISTICS =========='
}




# FUNCTION ALIASES
# must be declared after the functions

# Obsidian
alias vaultBackup='vaultBackupFunc'

# AWS
# alias aid='aws sts get-caller-identity'
alias aid='awsIdentityFunc'
alias setWeather='setWeatherFunc'

alias previewRandomFile='previewRandomFileFunc'

alias extractAudio='extractAudioFunc'
alias extractVideo='extractVideoFunc'
alias shrinkAudio='shrinkAudioFunc'
alias imageSong='imageSongFunc'
alias moveLrfFiles='moveLrfFilesFunc'
alias cutVideo='cutVideoFunc'
alias convertVideoTrack='convertVideoTrackFunc'
alias convertVideoTrackCrf='convertVideoTrackCrfFunc'
alias convertVideo='convertVideoFunc'
alias combineVideoAudio='combineVideoAudioFunc'

## ffmpeg ------
alias listCaptureDevices='ffmpeg -f avfoundation -list_devices true -i ""'

alias vidHere='vidHereFunc'
alias fav='vidHereFunc'
alias replay='replayFunc'
alias saveLastPlayed='saveLastPlayedFunc'


echo
echo "   UPDATED NED-MAC SETTINGS   on $(date +%Y-%m-%d\ %H:%M:%S)"
echo
echo "   $(uptime)"
echo
echo "   $(ip)"
echo
echo "END ${NED_MAC_PATH}"
