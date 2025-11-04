# Fix Google Cloud SDK Python Error

If you're getting a Python 3.13 "command not found" error when installing gcloud, here are the solutions:

## Solution 1: Point gcloud to your existing Python (Recommended)

Set the `CLOUDSDK_PYTHON` environment variable to use your system Python:

```bash
# Add to your ~/.zshrc (or ~/.bash_profile if using bash)
export CLOUDSDK_PYTHON=/opt/homebrew/bin/python3

# Reload your shell
source ~/.zshrc
```

Then reinstall gcloud:
```bash
brew reinstall --cask google-cloud-sdk
```

## Solution 2: Install Python 3.13 via Homebrew

If you want to use the Homebrew Python path that gcloud expects:

```bash
brew install python@3.13
```

Then reinstall gcloud:
```bash
brew reinstall --cask google-cloud-sdk
```

## Solution 3: Use a compatible Python version (3.10-3.12)

Install a compatible Python version:
```bash
brew install python@3.12
```

Set it as default:
```bash
export CLOUDSDK_PYTHON=/opt/homebrew/opt/python@3.12/bin/python3
```

Add to ~/.zshrc:
```bash
echo 'export CLOUDSDK_PYTHON=/opt/homebrew/opt/python@3.12/bin/python3' >> ~/.zshrc
source ~/.zshrc
```

Then reinstall gcloud:
```bash
brew reinstall --cask google-cloud-sdk
```

## Solution 4: Let gcloud reinstall and configure Python automatically

As suggested in the error message:

```bash
gcloud components reinstall
```

This will prompt you to install a compatible Python version.

## Verify Installation

After fixing, verify gcloud works:
```bash
gcloud --version
gcloud init
```

