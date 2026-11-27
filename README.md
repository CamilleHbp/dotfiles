# Dotfiles

On a new Mac, install Apple's Command Line Tools with `xcode-select --install`. Once installation finishes, initialize the dotfiles:

```sh
sh -c "$(curl -fsLS https://get.chezmoi.io)" -- init --apply CamilleHbp
```

From an existing clone, run `sh install.sh`. Keep the checkout at its chosen path because application settings link into its `darwin/` folder. Run `chezmoi diff` to preview later changes and `chezmoi apply` to restore them.

## Restore separately

- Restore SSH and signing keys, recovery codes, and Android signing keystores from your encrypted backup. The SSH config refers to key files by name.
- Sign in to Argo CD, Auth0, Exercism, GitHub, and Codex on the new machine.
- Restore your notes vaults and Calibre book libraries from their own backups. Open the vaults in Obsidian and ZenNotes after syncing them.
- Codex restores personal instructions, skills, keybindings, and the Android build checker. Restore your chosen hooks separately and review them through `/hooks`.
