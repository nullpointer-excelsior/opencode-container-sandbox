
## customization terminal

```bash
#!/bin/bash

sh -c "$(curl -fsSL https://raw.github.com/robbyrussell/oh-my-zsh/master/tools/install.sh)"

git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"

#TODO: put command to install fonts and configure vsualcode incos

git clone https://github.com/zsh-users/zsh-autosuggestions ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting

```
## basic apps

```bash
#!/bin/bash

brew update

brew install fzf
echo "source <(fzf --zsh)" >> ~/.zshrc


brew install ripgrep

brew install maven

brew install wget

brew install lsd

brew install bat

brew install gradle

brew install jq

brew install yq

brew install uv


```

