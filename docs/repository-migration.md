# POSPilot repository and product identity

## GitHub repository

- Repository: [Lairon1/POSPilot](https://github.com/Lairon1/POSPilot)
- Releases: [latest POSPilot release](https://github.com/Lairon1/POSPilot/releases/latest)
- Repository ID: `1494252777`
- Default branch: `main`

GitHub renamed the user's existing `Lairon1/TSC_WTM` repository to
`Lairon1/POSPilot`. The repository ID and history stay the same. Update local
clones to the new address:

```powershell
git remote set-url origin https://github.com/Lairon1/POSPilot.git
git ls-remote origin refs/heads/main
```

The app and installer discover releases by repository ID, so a later owner or
repository-name change does not require guessing from a familiar name.

## Runtime rename

The POSPilot MSI keeps the previous MSI UpgradeCode and uses a higher product
version. Windows Installer can therefore replace the RustWTM MSI during a
POSPilot upgrade. The service, executables, registry keys, install folder and
Start Menu shortcut now use POSPilot names.

On first launch, POSPilot moves `%ProgramData%\RustWTM` to
`%ProgramData%\POSPilot` if the new folder does not exist. The desktop app also
moves the old per-user folders from `%APPDATA%` and `%LOCALAPPDATA%` when their
new POSPilot folders are absent. Language and startup preferences are read from
`HKCU\Software\RustWTM` and copied to `HKCU\Software\POSPilot`; the old regular
Run entry and administrator tasks are removed when startup settings are saved.
The MSI update check can still identify an older RustWTM installation through
its old `HKLM\Software\RustWTM` install path.

## Release workflow

New releases use `POSPilot-VERSION-x64.msi` and
`pospilot-x86_64-pc-windows-msvc.zip`, each with a SHA-256 file. The release
notes include the PowerShell quick-install command and direct MSI/checksum
links. The Actions signing subject for this fork is
`repo:Lairon1/POSPilot:environment:windows-signing`; configure the identity
provider with that exact subject before enabling signing.

The website-media publishing workflow is tied to the original upstream
repository identity and does not run for this fork. Existing upstream release
attestations remain historical evidence and are documented in
[release provenance](release-provenance.md).
