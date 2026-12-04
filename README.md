# Thgablox

Thgablox is an original blocky 3D sandbox game project designed to become a native iPhone game. It is not a Roblox clone and does not use Roblox assets.

## Current prototype
- 3D block-style player character
- Procedurally generated starter city and roads
- Touch joystick for movement
- Drag on the right side of the screen to rotate the camera
- Jump button
- Third-person camera

## Open the project
1. Install Godot 4.3 or newer on a computer.
2. Download or clone this repository.
3. In Godot, import the folder containing `project.godot`.
4. Open the project and press Play to test the prototype.

## iPhone build
This repository contains the Godot source project. It is not an IPA yet. Exporting a native iOS app requires Godot's iOS export templates, Xcode on macOS, and Apple signing/provisioning to install it on an iPhone.

## Controls
- Left on-screen joystick: move
- Drag the right side: look around
- JUMP: jump

## Planned next
Avatar customisation, enterable buildings, interactive objects, saving, and online multiplayer.


## Build an iPhone IPA with GitHub Actions

The workflow is at `.github/workflows/build-ios.yml`. It runs on macOS because Apple's iOS build tools require macOS and Xcode.

### Run it
1. Open the repository's **Actions** tab.
2. Choose **Build Thgablox iOS IPA**.
3. Tap **Run workflow**.
4. When the run finishes, open it and find **Thgablox-iOS-build** under Artifacts.

Without Apple signing secrets, the workflow uploads an Xcode project ZIP instead of pretending to create an installable IPA.

### Apple signing secrets needed for an installable development IPA
Add these in **Settings → Secrets and variables → Actions → New repository secret**:

- `IOS_TEAM_ID`: your Apple Developer Team ID.
- `IOS_CERTIFICATE_BASE64`: your Apple Development certificate exported as a password-protected `.p12`, then Base64 encoded.
- `IOS_CERTIFICATE_PASSWORD`: the password used for that `.p12`.
- `IOS_PROVISION_PROFILE_BASE64`: an iOS Development provisioning profile for bundle ID `com.thga7171.thgablox`, Base64 encoded.

Keep certificates and passwords private. Never paste them into chat or commit them to the repository. A development provisioning profile also needs to include the iPhone that will install the app.

The workflow uses Godot 4.4.1 and Xcode on a GitHub-hosted macOS runner. Godot exports an Xcode project first; Xcode then signs and packages the IPA.
