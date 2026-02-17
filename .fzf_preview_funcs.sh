#!/bin/bash

log_for_preview() {
	git log --graph --decorate=short --color --pretty=format:"%C(dim white)%>(12,trunc) %cr%C(reset)%C(bold 214) %<(8,trunc) %h%C(cyan) %an%C(reset) %s" -n 30 $1
}

branches_preview() {
	# local foundLocal="$( git branch | grep -c -E "\s$1$" )"
	if (( $( git branch | grep -c -E "\s$1$" ) != 0)); then
		log_for_preview $1
	else
		#git fetch origin $1:$1 # >/dev/null 2>&1
		log_for_preview $1
		#git branch -D $1 #  >/dev/null 2>&1
	fi
}
