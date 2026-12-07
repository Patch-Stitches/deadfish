##==[Klone]==## 
## Function to clone a github repo to ~/Downloads/temp and cd into it after cloning
function klone --description "Safely clone and store your specimen"
    if test (count $argv) -eq 0
        set_color 8754ab
        cat ~/.config/fish/ascii/realeye.txt  
    printf "┌───────────────────────────┐\n"
    printf "│ [Error]:                  │\n"
    printf "│ No Specimen found...      │\n"
    printf "│ Origin not recognized...  │\n"
    printf "└───────────────────────────┘\n"
        return 1
    end

    ##==[Creating Temp folder and cd into it]==##
        set -l orig_dir (pwd) # <--- ADD THIS LINE to remember where you started
        set_color c97c44
        echo
    printf "┌────────────────────┐\n"
    printf "│ Moving cryopods... │\n"
    printf "└────────────────────┘\n"
	set_color de733e
    printf "┌───────────────────────┐\n"
    printf "│ Preparing for kloning │\n"
    printf "└───────────────────────┘\n"
	set_color FF504F
        
        cat ~/.config/fish/ascii/cryopod.txt
        mkdir -p ~/Downloads/temp
        and cd ~/Downloads/temp
        or return 1

    ##==[Variables]==##
        ##==[Colors]==##
            set -l foreground   "FF504F"
            set -l specimen  "de733e"
            set -l origin    "c97c44"
            set -l rstatus    "c99438"
    
        ##==[Icons]==##
            set -l icon_repo ""
            set -l icon_link ""
            set -l icon_stat ""

        ##==[Box Values]==##
            set -l val_repo "NULL"
            set -l val_url "NULL"
            set -l val_stat "Failed"
            set -l clone_ok 1

    ##==[Git clone]==##
        set -l status_file "/tmp/klone_status.$fish_pid"
        rm -f "$status_file"
        fish -c 'git clone --quiet $argv[2..-1] 2>/dev/null; echo $status > $argv[1]' -- "$status_file" $argv &
        set -l clone_pid $last_pid

    ##==[Progress Bar]==##
        set -l bars "▰▱▱▱▱▱▱▱▱▱" "▰▰▱▱▱▱▱▱▱▱" "▰▰▰▱▱▱▱▱▱▱" "▰▰▰▰▱▱▱▱▱▱" "▰▰▰▰▰▱▱▱▱▱" \
                    "▱▰▰▰▰▰▱▱▱▱" "▱▱▰▰▰▰▰▱▱▱" "▱▱▱▰▰▰▰▰▱▱" "▱▱▱▱▰▰▰▰▰▱" "▱▱▱▱▱▰▰▰▰▰" \
                    "▱▱▱▱▱▱▰▰▰▰" "▱▱▱▱▱▱▱▰▰▰" "▱▱▱▱▱▱▱▱▰▰" "▱▱▱▱▱▱▱▱▱▰"
        set -l idx 1
        set -l num_bars (count $bars)

# Hide the cursor and draw the box
tput civis
printf '┌───────────────────────┐\n'
printf '│ %-21s │\n' 'Acquiring specimen...'
printf '│ %s │\n' "$big_bar"
printf '└───────────────────────┘\n'

# Move up to the progress row
tput cuu 2

while kill -0 $clone_pid 2>/dev/null
    set -l big_bar (string replace -a '▰' '▰▰' -- $bars[$idx])
    set big_bar (string replace -a '▱' '▱▱' -- $big_bar)

    # 1 leading space + 20 bar cells + 12 trailing spaces
printf '\r│ %s  │' "$big_bar"

    set idx (math "$idx % $num_bars + 1")
    sleep 0.1
end

# Move to the top border, then clear the box and everything below it
tput cuu 2
printf '\r\033[J'

    #==[Retrieve the saved exit status of the background git clone process]==##
        set -l git_exit 1
        if test -f "$status_file"
            set git_exit (string trim (cat "$status_file"))
            rm -f "$status_file"
        end

    ##==[Git Exit]==##
        if test "$git_exit" -eq 0

            set clone_ok 0
            set -l args
            for arg in $argv
                if not string match -q -- '-*' $arg
                    set -a args $arg
                end
            end

            # Capture the URL ($args[1]) and target folder name
            set -l repo_url $args[1]
            set -l repo_dir ""
            if test (count $args) -ge 2
                set repo_dir $args[2]
            else if test (count $args) -eq 1
                set repo_dir (string replace -r '\.git$' '' (basename $args[1]))
            end

            if test -n "$repo_dir" -a -d "$repo_dir"
                set val_repo "$repo_dir"
                set val_url "$repo_url"
                set val_stat "Success"
            end
        end

    ##==[Status Box]==##
        # Plain text lines to measure exact length
            set -l line1 "$icon_repo Specimen: $val_repo"
            set -l line2 "$icon_link Origin:   $val_url"
            set -l line3 "$icon_stat Status:   $val_stat"

        # Find the longest line to set dynamic box width
            set -l len1 (string length -- "$line1")
            set -l len2 (string length -- "$line2")
            set -l len3 (string length -- "$line3")

        set -l max_len $len1
        for l in $len2 $len3
            if test $l -gt $max_len
                set max_len $l
            end
        end

        # Calculate padding for right-side alignment
            set -l pad1 (string repeat -n (math "$max_len - $len1") " ")
            set -l pad2 (string repeat -n (math "$max_len - $len2") " ")
            set -l pad3 (string repeat -n (math "$max_len - $len3") " ")
            set -l border (string repeat -n (math "$max_len + 2") "─")

        ##==[Check if NULL]==##
            if test "$val_repo" != "NULL"
                cat ~/.config/fish/ascii/face.txt
	set -l message "Specimen ["(set_color --bold $specimen)"$val_repo"(set_color $foreground)"] cloned successfully..."
	set -l width (math (string length --visible -- "$message") + 2)
	set -l tborder (string repeat --count $width -N '─')
	printf '┌%s┐\n' $tborder
	printf '│ %s │\n' "$message"
	printf '└%s┘\n' $tborder
            else
                set foreground "503c61"
                set specimen  "8754ab"
                set origin    "724a8f"
                set rstatus    "624478"
                set_color 8754ab
                cat ~/.config/fish/ascii/realeye.txt
    		printf "┌────────────────────────────────┐\n"
    		printf "│ [Warning]:                     │\n"
    		printf "│ Cryopod Malfunction...         │\n"
	   		printf "│ Specimen aquisition failed...  │\n"
 	  		printf "└────────────────────────────────┘\n"
            end

##==============[Print box]==##    
                echo (set_color $foreground)"╭$border╮"(set_color $foreground)
                echo (set_color $foreground)"│ "(set_color --bold $specimen)"$icon_repo Specimen: "(set_color --bold $foreground)"$val_repo$pad1"(set_color $foreground)" │"(set_color $foreground)
                echo (set_color $foreground)"│ "(set_color --bold $origin)"$icon_link Origin:   "(set_color $foreground)"$val_url$pad2"(set_color $foreground)" │"(set_color $foreground)
                echo (set_color $foreground)"│ "(set_color --bold $rstatus)"$icon_stat Status:   "(set_color $foreground)"$val_stat$pad3"(set_color $foreground)" │"(set_color $foreground)
                echo (set_color $foreground)"╰$border╯"(set_color $foreground)

##==============[Confirmation Prompt]==##
                tput cnorm # Restore hidden cursor
                if test "$clone_ok" -eq 0 -a "$val_repo" != "NULL"
                    # Removed trailing space here so width matches exact character count
                    set -l prompt_msg "Enter cryopod [$val_repo]?"
                    # +2 accounts for 1 leading space and 1 trailing space inside "│ ... │"
                    set -l prompt_width (math (string length -- "$prompt_msg") + 2)
                    set -l prompt_border (string repeat -n $prompt_width "─")

                    # Draw the top 3-line box (lines 1-3)
                    echo (set_color $foreground)"╭$prompt_border╮"(set_color normal)
                    echo "" # Placeholder for the prompt row (5 lines above final cursor)
                    echo (set_color $foreground)"╰$prompt_border╯"(set_color normal)

                    # Draw the bottom keybind boxes (lines 4-6)
                    set_color $foreground
                    printf "┌─────────────────────┐ ┌────────────────┐\n"
                    printf "│ [Enter]: Konfirm... │ │ [Q]: Kancel... │\n"
                    printf "└─────────────────────┘ └────────────────┘\n"
                    set_color normal

                    # Move cursor up 5 lines onto the empty placeholder row in the top box
                    tput cuu 5

                    while true
                        # Build prompt string with matching foreground and specimen colors
                        set -l c_fg (set_color $foreground)
                        set -l c_sp (set_color $specimen)
                        set -l c_no (set_color normal)
                        set -l prompt_str "$c_fg│ $c_sp$prompt_msg $c_fg│ $c_no"

                        read -l -n 1 -P "$prompt_str" confirm

                        # Pressing Enter confirms
                        if test -z "$confirm"
                            tput cud 4 # Step down past bottom border + 3 keybind box lines
                            cd "$val_repo"
                            break
                        # Pressing q or Q cancels
                        else if string match -qi "q" "$confirm"
                            tput cud 4 # Step down past bottom border + 3 keybind box lines
                            cd "$orig_dir"
                            break
                        else
                            # Clear invalid keypress line and move back up onto the middle row
                            tput cuu 1
                            printf "\r\033[K"
                        end
                    end
                else
                    cd "$orig_dir"
                end

                return $clone_ok
end
