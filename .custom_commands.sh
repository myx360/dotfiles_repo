source ${HOME:-~}/.env.sh

rpi4() {
        ssh link@192.168.0.28 -p 8907
}

rpi4_external() {
        ssh link@ellisandamelia.com -p 8907
}

rpi3() {
        ssh link@192.168.0.14 -p 8907
}

tarFolder() {
        tar -czvf ${1}.tar.gz ${1}
}

sendToPi4() {
        scp -P 8907 ${1} link@192.168.0.28:~
}

tarToPi4() {
        tar -czf ${1}.tar.gz ${1} && \
        	scp -P 8907 ${1}.tar.gz link@192.168.0.28:~
}

tarToZero1() {
        tar -czf ${1}.tar.gz ${1} && \
        	scp ${1}.tar.gz ${UNICORN_SSH}:~/gitrepos
}

deploy() {
	rsync -auvh --progress "$( pwd )/$3" ${TARGET_HOST}:"$( pwd | sed 's_^/Users/ellis_'${2:-'/home/ellis'}'_' )/$3"
}

syncToZero1() {
	rsync -auvh --progress ${GITREPOS}/addressable_unicorn_mini/src/ ${UNICORN_URL}:/home/ellis/gitrepos/addressable_unicorn_mini/src
}

syncFromZero1() {
	rsync -auvh --progress unicorn.local:/home/ellis/gitrepos/addressable_unicorn_mini/ ${GITREPOS}/addressable_unicorn_mini
}

copyFromPi4() {
        scp -P 8907 link@192.168.0.28:~/${1} .
}

sendToPi3() {
        scp -P 8907 ${1} link@192.168.0.14:~
}

zero1() {
	ssh ${UNICORN_SSH}
}

copyFromZero1() {	
        scp ${UNICORN_SSH}:~/${1} .
}

unicorn() {
	ssh ${UNICORN_SSH} -t /bin/bash -c "sudo systemctl ${1:-status} unicorn"
}

unicorn_shutdown() {
	ssh ${UNICORN_SSH} -t /bin/bash -c "sudo reboot now" 
}

repos() {
	cd "${GITREPOS}/$( cd ${GITREPOS} && lsd -1Ad */ 2>/dev/null | \
                        fzf --tac --no-sort \
                                --bind='left-click:select' \
                                --preview=' lsd --tree --depth=2 --color=always --icon=always {} ' | \
                        cut -c1- )"
}

bman() {
	man "$@" | bat -p --color=always -l man
}

# branches() {
# 	git branch | sed -e 's_.*/__' -e 's/\*//' -e 's/\s*//g'  | sort -u | xargs | fzf --preview 'source /Users/ellis/.fzf_preview_funcs.sh  ; echo {} ; branches_preview {}'
# }

venv() {
	# create a venv using python3.11 -m venv .venv
	[[ ! -d .venv ]] && echo "no .venv folder found!"
	source .venv/bin/activate
}

tree() {
    mvn dependency: tree $@ | fzf -m --tac --no-sort
}

tree_includes() {
    tree -Dincludes=:$1
}
pom() {
    nvim pom.xml
}
readme() {
    nvim README.md
}
pom_excluding_spring() {
    bat -pp pom.xml | sed -n '/<parent>/,/<\/parent>/!p'
}

get_maven_property() {
    pom_excluding_spring | grep "<${1}>" | sed -E 's_.*>([^<]*)<.*_\1_' | head -1
}

artifactId() {
    get_maven_property artifactId
}
groupId() {
    get_maven_property groupId
}

version_num() {
    get_maven_property version
}

app_name() {
    bat -pp pom.xml | grep '<name>' | head -1 | sed -e 's/^\s*//' -e 's/\s$//' -e 's_</\?name>__g'
}
version() {
    echo "$( app_name ) $( version_num )"
}

local_image_tag() {
    echo "$( app_name ):$( version_num )_etlocal"
}

dbuild() {
    [[ $( lsd --classic -1 target/*.jar | grep -v manifest | wc -1 ) != 1 ]] && echo "Could not find a built jar! (or found too many candidates)" && return 1
    
    local jarToCopy="$( lsd --classic -1 target/*.jar | grep -v manifest | sed 's_.*/__')"
    sudo podman build. -t "$( local_image_tag )" --build-arg JAR_FILE=$jarToCopy
}


test_version() {
    if ls -1A ./pom.xml 1>/dev/null 2>/dev/null; then
        sed -i -E 's_([0-9])-SNAPSHOT</version>_\1-ET'$1'-SNAPSHOT</version>_' pom.xml 
    fi
}


branches() {
	git branch | sed -e 's_.*/__' -e 's/\*//' -e 's/\s*//g'  | sort -u | fzf --preview 'source '${HOME:-~}'/.fzf_preview_funcs.sh ; echo {} ; branches_preview {}'
}

rbranches() {
	git branch -r | sed -e 's_.*/__' -e 's/\*//' -e 's/\s*//g'  | sort -u | fzf --preview 'source '${HOME:-~}'/.fzf_preview_funcs.sh ; echo {} ; branches_preview {}'
}

co() {
    if [[ -n $1 ]]; then
        git checkout $@
	return
    fi

    local targetBranch="$(branches)"
    [[ -n $targetBranch ]] && git switch $targetBranch
}

cor() {
    if [[ -n $1 ]]; then
        git checkout $@
	return
    fi

    local targetBranch="$(rbranches)"
    [[ -n $targetBranch ]] && git switch $targetBranch
}

has_staged_changes() {
    ! git "$@" diff --cached --quiet
}

has_staged_updates() {
    ! git "$@" diff --cached --quiet --diff-filter=d
}

has_staged_deletions() {
    ! git "$@" diff --cached --quiet --diff-filter=D
}

commit_message_get_file_edits() {
    if has_staged_updates "$@"; then
        echo "Files added/modified:"
        while read -r file; do
            [[ -n "$file" ]] && echo " $( lsdIconNoColour "${file}" )"
        done <<< "$(git "$@" diff --cached --name-only --diff-filter=d)"
    fi

    if has_staged_deletions "$@" && has_staged_updates "$@"; then
        echo
    fi    

    if has_staged_deletions "$@"; then
        echo "Files deleted:"
        while read -r file; do
            if [[ -n $file ]] && [[ ! -d $file ]] && [[ ! -f $file ]] ; then
                git restore --staged "$file" >/dev/null 2>&1
                git checkout "$file" >/dev/null 2>&1
                echo " $( lsdIconNoColour "${file}" )"
                rm -f "$file" >/dev/null 2>&1
                git add "$file" >/dev/null 2>&1
            elif [[ -n "$file" ]] && [[ -f $file ]]; then
                echo " $( lsdIconNoColour "${file}" )"
            fi
        done <<< "$(git "$@" diff --cached --name-only --diff-filter=D)"
    fi
}

ai_commit_msg() {
    local staged_diff

    staged_diff="$(git diff --cached)"
    [[ -z "$staged_diff" ]] && return 0

    gh copilot -- \
        -p "$(cat <<EOF
Write a git commit message for this diff. The first line must be a concise summary starting with an appropriate gitmoji (max 50 chars). Then leave one blank line, and write a detailed explanation of the changes for the commit message body. Focus on why the changes were made, not just what changed. Use bullet points. Indent the body by 1 space. Output only the commit message without any markdown formatting blocks.

Diff:
$staged_diff
EOF
)" \
        --silent \
        --allow-all-tools \
        --no-ask-user \
        --stream off \
        --no-color \
        2>/dev/null
}

gemini_commit_msg() {
    git diff --cached | gemini -m gemini-3-flash-preview -p "Write a git commit message for this diff. The first line must be a concise summary starting with an appropriate gitmoji (max 50 chars). Then leave one blank line, and write a detailed explanation of the changes for the commit message body. Focus on why the changes were made, not just what changed. Use bullet points. Indent the body by 1 space. Output only the commit message without any markdown formatting blocks." -y 2>/dev/null
}

commit_msg() {
    local COMMIT_MSG="${1:-}"

    if [[ -n $JIRA_DOMAIN ]] ; then
        local TICKET_NUMBER="$( get_jira_ticket_from_branch )"
        if [[ -z $COMMIT_MSG ]]; then
            COMMIT_MSG="$( getJiraDescription $TICKET_NUMBER 2>/dev/null )"
        fi
        COMMIT_MSG="$TICKET_NUMBER $COMMIT_MSG"
    elif [[ -z "$COMMIT_MSG" ]]; then
        COMMIT_MSG="$( ai_commit_msg )"
    else
        COMMIT_MSG="$(git branch --show-current) $COMMIT_MSG"
    fi
    COMMIT_MSG="$COMMIT_MSG

$( commit_message_get_file_edits )"
    echo "$COMMIT_MSG"
}


commit() {
    if ! has_staged_changes; then
        echo "Nothing staged to commit."
        return 1
    fi
    (
	while [[ ! -d .git ]] ; do
		cd ..
	done
	git commit --cleanup=scissors -m "$( commit_msg "${1:-}" )" -e
    )
}

#commit() {
#    if ! has_staged_changes; then
#        echo "Nothing staged to commit."
#        return 1
#    fi
#    git commit --cleanup=scissors -m "$( commit_msg "${1:-}" )" -e
#}

push() {
    git push -u origin $( git branch --show-current )
}

dotcommit() {
    if ! has_staged_changes --git-dir=${GITREPOS:-~/gitrepos}/dotfiles_repo --work-tree=${HOME:-~/}; then
        echo "Nothing staged to commit."
        return 1
    fi
    git --git-dir=${GITREPOS:-~/gitrepos}/dotfiles_repo --work-tree=${HOME:-~/} commit --cleanup=scissors -m "$( commit_message_get_file_edits  --git-dir=${GITREPOS:-~/gitrepos}/dotfiles_repo --work-tree=${HOME:-~/} )" -e
}

commitTests() {
    commit "Adds tests"
}

lsdIconNoColour() {
    lsd -1 --icon=always --color=never $@
}

getListOfUnstagedChangedFiles() {
    git status -u --porcelain | cut -d' ' -s -f2- | grep ^src | xargs lsdIconNoColour
}

getJiraIssue() {
    [[ -z $JIRA_DOMAIN ]] && echo "JIRA_DOMAIN not set" & return 1
    [[ -z $JIRA_API_TOKEN ]] && echo "JIRA_API_TOKEN not set" & return 1
    [[ ! -f $JIRA_API_TOKEN ]] && echo "No token available" & return 1

    local ticket=${1:-"$( get_jira_ticket_from_branch )"}
    local JIRA_API_URL="https://${JIRA_DOMAIN}/rest/api/2/issue/${ticket}"
    # I check_jira_token_valid & return 1
    curl -s -X GET -H "Authorization: Bearer $( cat -pp "$JIRA_API_TOKEN" )" -H "Content-Type: application/json" "$JIRA_API_URL"
}

getJiraDescription() {
    getJiraIssue $1 | jq -r '.["fields"]."summary"'
}

jwtIsValid() {
    local token="$1"
    if [[ -f "$token" ]]; then
        token=$( cat -pp "$token" )
    fi
    local expEpochSecs=$( echo "$1" | jwtDecode | jq -r '.[1].exp' )
    (( $( date +%s ) < $expEpochSecs - 300 ))
}


pick_repos() {
    lsd -1Ad --classic ${GITREPOS}/*/ 2>/dev/null | sed -e 's_/$__' -e 's_.*/__' | \
            fzf --tac --no-sort --bind='left-click:select' \
                --preview=' lsd --tree --depth=2 --color=always --icon=always ${GITREPOS}/{}/ ' \
                $@
}

repos() {
	local selectedRepo="$( pick_repos )"
    if [[ -n "$selectedRepo" ]] && [[ -d "${GITREPOS}/${selectedRepo}" ]]; then
        cd "${GITREPOS}/${selectedRepo}"
    fi
}

gitlab() {
    firefox "https://$( git config --get remote.origin.url | sed -e 's/^git@//' -e 's/\.git$//' -e 's_:_/_' )"
}

migrateToGlab() {
    (
        if [[ -n $1 ]] && [[ -d $1 ]]; then
            cd "$1"
        fi
        if [[ -d .git ]] && git remote get-url origin >/dev/null 2>&1 && \
                ! git remote get-url origin | grep -qF "${GITLAB_HOSTNAME}"
        then
	    git pull
            local old_remote_origin="$( git remote get-url origin )"
            local repoName="$( echo "$old_remote_origin" | sed -e 's_^.*/__' -e 's/\.git$//' )"
            git remote remove origin
            setGlabOrigin "$repoName"
            git remote add --mirror=push mirror "$old_remote_origin"
        elif [[ -d .git ]] && ! git remote get-url origin >/dev/null 2>&1 ; then
            setGlabOrigin
        elif [[ ! -d .git ]]; then
            echo "Not a git repository"
            return 1
        else
            echo "Already using ${GITLAB_HOSTNAME} as origin"
        fi
    )
}

setGlabOrigin() {
            local repoName=${1:-$(  basename $(pwd) )}
            local gitlab_remote="${GITLAB_SSH}:${GITLAB_GROUP}/$( echo "$repoName" ).git"
            git remote add origin "$gitlab_remote"
            git push origin --all
}

colour_rows() {
    local skipHead=0
    [[ -n $1 ]] && [ $1 -eq $1 ] && skipHead=$1
    local colors=("\033[31m" "\033[32m" "\033[33m" "\033[34m" "\033[35m" "\033[36m")
    local i=0
    while IFS= read -r line; do
        if (($skipHead )); then
            color="${colors[$((i % ${#colors[@]}))]}"
            echo -e " ${color}${line}\033[0m"
            ((i++))
        else
            echo "$line"
            ((skipHead--))
        fi
    done
    echo
}

crows() {
    colour_rows $1
}

select_multiple_files() {
    lsd -1At --color=always --icon=always $@ | fzf -m --no-sort --bind 'left-click:select' | cut -c3-
}

jenkins_api_call() {
    curl --user "$JENKINS_USER:$JENKINS_PASS" \
         --header 'Accept-Encoding: gzip, deflate, br, zstd' \
         --header 'Accept-Language: en-US,en;q=0.5' \
         --header "Origin: $JENKINS_URL" \
         -s --compressed $@
}

comdiff() {
    local branchToPickFrom="$( rbranches )"
    git log --decorate=short --pretty=format:"%C(bold 214)%h%C(reset) %s" "$branchToPickFrom" | \
            fzf -m --preview 'comHash="$(echo "{}" | cut -d'"' '"' -f1 )"; export PAGER=delta; git log -i -n 1 -p ${comHash/?} | bat -p -l diff --color=always'
}

cherrypicker() {
    comdiff | cut -d' ' -f1 | paste -sd' ' - | xargs git cherry-pick
}

jwtDecode() {
    jq -R 'split(".") |.[0:2] | map(gsub("-"; "+") | gsub("_"; "/") | gsub("%5D"; "=") | @base64d) | map(fromjson)' <<< $1
}
