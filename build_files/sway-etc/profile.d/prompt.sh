function exitcode {
	ec=$?
	# 130=128+2; bash ctrl+c exit code
	if [ $ec -eq 0 -o $ec -eq 130 ];then
		#printf "\e[0;0;42m $?"
		printf ""
	else
		printf "\e[1;31m$ec\e[0m "
	fi
}
if [ -f /usr/share/git-core/contrib/completion/git-prompt.sh ];then
	source /usr/share/git-core/contrib/completion/git-prompt.sh
	PS1='$(exitcode)\e[0m\h\e[0m [\w]$(__git_ps1 " %s")\e[0m\n\$ '
elif [ -f /usr/share/git-core/git-prompt.sh ];then
	source /usr/share/git-core/git-prompt.sh
	PS1='$(exitcode)\e[0m\h\e[0m [\w]$(__git_ps1 " %s")\e[0m\n\$ '
else
	PS1='$(exitcode)\e[0m\h\e[0m [\w]\e[0m\n\$ '
fi
