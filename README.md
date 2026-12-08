# Double Down
Daily check of YouTube channels / X accounts. Streaks, notes, "double down vs exploring", and a Day-N image post maker.

## Setup
    mkdir -p ~/workspace && cp -R DoubleDown ~/workspace/ && cd ~/workspace/DoubleDown
    ./scripts/install.sh          # build, icon, /Applications, Desktop shortcut
    git init && git add . && git commit -m "init"
    gh repo create DoubleDown --private --source=. --push
Data: ~/Library/Application Support/DoubleDown/data.json
