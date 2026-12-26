#!/bin/bash

set -euo pipefail

dry_run=${1:-}

cd $(dirname "${BASH_SOURCE[0]}")

cat >$HOME/.tar-exclude <<'EOF'
./thinclient_drives
EOF

cachedir_tag="Signature: 8a477f597d28d172789f06886806bc55"

test -d $HOME/.cache && echo "$cachedir_tag" >$HOME/.cache/CACHEDIR.TAG
test -d $HOME/.npm && echo "$cachedir_tag" >$HOME/.npm/CACHEDIR.TAG
test -d $HOME/.local/share/uv && echo "$cachedir_tag" >$HOME/.local/share/uv/CACHEDIR.TAG
test -d $HOME/.local/share/containers && echo "$cachedir_tag" >$HOME/.local/share/containers/CACHEDIR.TAG
test -d $HOME/rpmbuild && echo "$cachedir_tag" >$HOME/rpmbuild/CACHEDIR.TAG

rsync -rvc $dry_run /etc/skel/ $HOME/
rsync -rvc --mkpath $dry_run ./files/_bashrc.d/ $HOME/.bashrc.d/
test -d $HOME/.bashrc.d && echo "$cachedir_tag" >$HOME/.bashrc.d/CACHEDIR.TAG
rsync -vc --mkpath $dry_run ./files/_Xresources $HOME/.Xresources
rsync -vc --mkpath $dry_run --executability ./files/_xsession $HOME/.xsession

rsync -rvc --mkpath $dry_run ./files/_config/ $HOME/.config/
test -d $HOME/.config/opencode && echo "$cachedir_tag" >$HOME/.config/opencode/CACHEDIR.TAG
rsync -rvc --mkpath $dry_run ./files/_local/ $HOME/.local/
test -d $HOME/.local/share/pandoc && echo "$cachedir_tag" >$HOME/.local/share/pandoc/CACHEDIR.TAG

mkdir -p $HOME/.config/nvim/autoload
curl -fSL -o $HOME/.config/nvim/autoload/plug.vim https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
test -d $HOME/.config/nvim && echo "$cachedir_tag" >$HOME/.config/nvim/CACHEDIR.TAG

mkdir -p $HOME/.local/share/java
set -- $(curl -s https://api.github.com/repos/plantuml/plantuml/releases/latest | jq -r '.tag_name, .published_at')
if [[ ! -f $HOME/.local/share/java/plantuml.jar ]] || (($(date -ud "$2" +%s) > $(date -r $HOME/.local/share/java/plantuml.jar +%s))); then
	curl -fSL -o $HOME/.local/share/java/plantuml.jar "https://github.com/plantuml/plantuml/releases/download/$1/plantuml.jar"
fi

uv tool install ruff

bun add --global --save-prod --exact prettier@latest
bun add --global --trust --exact @opencode/cli@^2.6.7
$HOME/.bun/bin/opencode --completions bash >$HOME/.local/share/bash-completion/completions/opencode
$HOME/.bun/bin/opencode service set disabled true
bun add --global --exact @fission-ai/openspec@^2.3.0
$HOME/.bun/bin/openspec completion install bash
test -d $HOME/.bun && echo "$cachedir_tag" >$HOME/.bun/CACHEDIR.TAG

patch --verbose -fr- $dry_run -p0 --directory $HOME <./patches/_config/i3/config.patch || true
test -d $HOME/.config/i3 && echo "$cachedir_tag" >$HOME/.config/i3/CACHEDIR.TAG
