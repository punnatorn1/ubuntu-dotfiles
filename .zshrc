# Created by newuser for 5.9

eval "$(starship init zsh)"

source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
source $HOME/zsh-autocomplete/zsh-autocomplete.plugin.zsh

eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
export PATH="$PATH:$HOME/development/flutter/bin"

. "$HOME/.local/bin/env"

###################################################
# This thing is for a fucking molten nvim
###################################################
# include following in .bashrc / .bash_profile / .zshrc
# usage
# $ mkvenv myvirtualenv # creates venv under ~/.virtualenvs/
# $ venv myvirtualenv   # activates venv
# $ deactivate          # deactivates venv
# $ rmvenv myvirtualenv # removes venv

export VENV_HOME="$HOME/.virtualenvs"
[[ -d $VENV_HOME ]] || mkdir $VENV_HOME

lsvenv() {
  ls -1 $VENV_HOME
}

venv() {
  if [ $# -eq 0 ]
    then
      echo "Please provide venv name"
    else
      source "$VENV_HOME/$1/bin/activate"
  fi
}

mkvenv() {
  if [ $# -eq 0 ]
    then
      echo "Please provide venv name"
    else
      python3 -m venv $VENV_HOME/$1
  fi
}

rmvenv() {
  if [ $# -eq 0 ]
    then
      echo "Please provide venv name"
    else
      rm -r $VENV_HOME/$1
  fi
}

###################################################


# Connect Huawei Freebuds
alias hpcn='bluetoothctl connect C4:27:8C:19:9E:0B'
alias hpdcn='bluetoothctl disconnect C4:27:8C:19:9E:0B'

# Connect AULA Keyboard
alias kbcn='bluetoothctl connect E0:51:7D:9D:1D:C2'
alias kbdcn='bluetoothctl disconnect E0:51:7D:9D:1D:C2'

export PATH="$PATH":"$HOME/.pub-cache/bin"

## [Completion]
## Completion scripts setup. Remove the following line to uninstall
[[ -f /home/pannathorn/.dart-cli-completion/zsh-config.zsh ]] && . /home/pannathorn/.dart-cli-completion/zsh-config.zsh || true
## [/Completion]


##################################################################
              # multiple nvim config
##################################################################

alias nvim-quarto="NVIM_APPNAME=QuartoNvim nvim"
alias nvim-lazy="NVIM_APPNAME=LazyNvim nvim"
function nvims() {
  items=("default" "Quarto" "LazyNvim")
  config=$(printf "%s\n" "${items[@]}" | fzf --prompt="Neovim Config :) " --height=~50% --layout=reverse --border --exit-0)

  if [[ -z $config ]]; then
    echo "Nothing selected you dumb ass"
    return 0
  elif [[ $config == "Quarto" ]]; then # Added spaces inside brackets
    config="QuartoNvim/"
  elif [[ $config == "default" ]]; then # Added spaces inside brackets
    config=""
  fi

  NVIM_APPNAME=$config uv run nvim "$@"
}

bindkey -s ^a "nvims\n"

alias nuke-flutter='pkill -9 -f "flutter|dart" && echo "💀 All Flutter and Dart processes terminated."'


##################################################################
                          # JAVA #
##################################################################

# Custom Java Project Generator
mkjava() {
  # $1 is the first word you type after mkjava. If empty, defaults to "my-java-app"
  local project_name=${1:-my-java-app}
  
  # $2 is the second word. If empty, defaults to "com.example.<project_name>"
  local group_id=${2:-com.example.$project_name}

  echo "🚀 Building Java project for my Glorious King Pannathorn👑: $project_name ($group_id)..."

  mvn archetype:generate \
    -DgroupId="$group_id" \
    -DartifactId="$project_name" \
    -DarchetypeArtifactId=maven-archetype-quickstart \
    -DarchetypeVersion=1.4 \
    -DinteractiveMode=false
    
  echo "✅ Done My Glorious King Pannathorn!👑"
}

export _JAVA_AWT_WM_NONREPARENTING=1

# stupid eclipse Java
mkeclipse() {
  # $1 is the first word. If empty, defaults to "my-eclipse-app"
  local project_name=${1:-my-eclipse-app}
  
  # $2 is the second word. If empty, defaults to "com.example.app"
  local group_id=${2:-com.example.app}

  echo "🚀 Building pure Eclipse Java project for my Glorious King Pannathorn👑: $project_name..."

  # 1. Create the main project folder and enter it
  mkdir -p "$project_name"
  cd "$project_name" || return

  # 2. Create the Eclipse standard folders (src for code, bin for compiled files)
  mkdir -p src bin

  # 3. Convert the package name (com.example.app) into a folder path (com/example/app)
  local package_path=${group_id//./\/}
  mkdir -p "src/$package_path"

  # 4. Create the hidden Eclipse .classpath file
  cat <<EOF > .classpath
<?xml version="1.0" encoding="UTF-8"?>
<classpath>
	<classpathentry kind="src" path="src"/>
	<classpathentry kind="con" path="org.eclipse.jdt.launching.JRE_CONTAINER"/>
	<classpathentry kind="output" path="bin"/>
</classpath>
EOF

  # 5. Create the hidden Eclipse .project file
  cat <<EOF > .project
<?xml version="1.0" encoding="UTF-8"?>
<projectDescription>
	<name>$project_name</name>
	<comment></comment>
	<projects>
	</projects>
	<buildSpec>
		<buildCommand>
			<name>org.eclipse.jdt.core.javabuilder</name>
			<arguments>
			</arguments>
		</buildCommand>
	</buildSpec>
	<natures>
		<nature>org.eclipse.jdt.core.javanature</nature>
	</natures>
</projectDescription>
EOF

  # 6. Create a starter Java file in the correct package folder
  cat <<EOF > "src/$package_path/Main.java"
package $group_id;

public class Main {
    public static void main(String[] args) {
        System.out.println("All hail King Pannathorn! 👑 Your Eclipse project is ready.");
    }
}
EOF

  # Go back to the original directory
  cd ..

  echo "✅ Done My Glorious King Pannathorn!👑"
  echo "📂 To open in Eclipse: File > Import > General > Existing Projects into Workspace"
}

#####################################################################
#####################################################################

### gardening
alias botany="python3 ~/.local/src/botany/botany.py"

### SpiderFoot Global Shortcut
spiderfoot() {
  (cd ~/tools/spiderfoot-4.0 && uv run python sf.py "$@")
}

### Recon-ng Global Shortcut
recon-ng() {
  (cd ~/tools/recon-ng && uv run ./recon-ng "$@")
}

theharvester() { (cd ~/tools/theHarvester && uv run theHarvester "$@") }
alias setoolkit='(cd /opt/setoolkit && sudo .venv/bin/python setoolkit)'
alias beef='(cd /opt/beef && sudo ./beef)'

alias connect-thm='sudo openvpn ~/openvpn_file/ap-south-1-punnatornchinpitakwattana-premium.ovpn'

### rustscan
alias rustscan='docker run -it --rm --init --network host --name rustscan --ulimit nofile=100000:100000 cmnatic/rustscan:latest -b 10000'

### this makes ssh into older terminal works
alias ssh='TERM=xterm-256color ssh'

### for vimtex
export PATH="/usr/local/texlive/2026/bin/x86_64-linux:$PATH"


### qutebrowser google profile
qutebrowser-edu() {
  (( $# )) || set -- https://classroom.google.com
  qutebrowser --basedir ~/.local/share/qutebrowser-edu --config-py ~/.config/qutebrowser/config.py "$@" >/dev/null 2>&1 &!
}
export PATH="$HOME/go/bin:$PATH"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# zoxide must stay last
eval "$(zoxide init --cmd cd zsh)"
export PATH="$PATH:$HOME/flutter/bin"

# for solana
export PATH="$HOME/.local/share/solana/install/active_release/bin:$PATH"


function y() {
	local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
	command rm -f -- "$tmp"
}

export EDITOR="hx"
