# One Hundo agent instructions

Read [CLAUDE.md](CLAUDE.md) for the
project's build, test, release and design
guidance. Use the tools available in your
session for Claude-specific commands.

Follow [REVIEWING.md](REVIEWING.md) for
pull request work: @REVIEWING.md

The app is developed from a phone.
GitHub Actions runs the Xcode build and
tests. Check the current PR head and
CI Gate after changes. CI can push
snapshots to the PR branch, so fetch the
head before pushing.

Use your own agent's branch prefix and
target main. Keep work on your own
branch. See docs/PRODUCT.md for the
app's current behavior.

For workflow or shell changes, install
the pinned checkers if the session hook
has not prepared them:

```sh
python3 -m venv ~/.cache/onehundo-venv
~/.cache/onehundo-venv/bin/pip install \
  -r .github/checkers/requirements.txt
export PATH="$HOME/.cache/onehundo-venv/bin:$PATH"
```

SwiftLint uses .github/scripts/swiftlint.sh
and its pinned Docker image.
