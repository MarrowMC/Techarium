# Install Techarium

Techarium runs on Minecraft Java Edition 26.4.1 with JDK 25, Prism Launcher, and Marrow 0.3.25. Release packages exclude Minecraft and the toolchain. Follow the [Marrow v0.3.25 quickstart](https://github.com/MarrowMC/marrow/blob/v0.3.25/site/content/docs/quickstart.md) if you have not installed the Marrow CLI yet.

## Play a prebuilt release

Pick the native ZIP that matches your operating system and CPU architecture, such as `techarium-linux-aarch64.zip` for 64-bit ARM Linux. If no native ZIP matches your machine, build from the source bundle instead. Each native ZIP ships `techarium.clot`, this install guide, and `licenses/`.

1. Create a fresh vanilla 26.4.1 instance in Prism Launcher with Java 25.
2. Launch the instance once so Minecraft downloads its libraries, then close the game.
3. Back up any existing world before adding Techarium to it.
4. Extract the native ZIP and point `INSTANCE` at the Prism instance folder containing `mmc-pack.json`.
5. Install the pack image and launch the instance from Prism.

```bash
INSTANCE="/absolute/path/to/PrismLauncher/instances/Techarium"
marrow install --prism "$INSTANCE" --mc 26.4.1 --pack "$PWD/techarium.clot"
```

Marrow copies the image to `marrow/pack.clot` inside the instance and updates its launch arguments. This replaces the instance's active Marrow pack. Keep only one copy of Techarium, Echo, and Vessel in any instance.

Press `G` in a world to open the handbook and `K` inside a plot to open the Field Desk. If either shortcut conflicts with another mod, rebind it under Options, Controls, Key Binds.

## Build for another platform

Download `techarium-source.zip`, then install Blood 0.0.30 and the Marrow 0.3.25 SDK on the target machine. Extract the ZIP into an empty folder and run the install command with `INSTANCE` set to your fresh Prism instance.

```bash
marrow install --prism "$INSTANCE" --mc 26.4.1 --build-pack "$PWD/mods"
```

If your SDK checkout lives outside the default install location, pass `--sdk "$MARROW_SDK"`. To compile a standalone `.clot` image for later installation or a dedicated server, run `marrow fuse` directly.

```bash
marrow fuse --compile --release --opt=2 --mc 26.4.1 "$PWD/mods" -o "$PWD/techarium.clot"
```

The source ZIP preserves the `mods/` directory layout expected by Marrow. `mods/techarium/` holds Blood sources, the nested `farm/` package, generated registrations, `assets/`, and `data/`. `mods/echo/` supplies the required Echo 0.4.0 library, and the standard bundle also includes Vessel 0.0.3 with its modules. To combine Techarium with another Marrow source pack, copy `mods/techarium/`, supply Echo once, keep any existing Vessel install, and fuse the merged `mods/` folder.

## Install SDK layers

The optional `techarium-layers/` folder distributes individual SDK archives. Each `.marrow` archive contains Blood sources and the exported `content.mcnt` registry. The paired `techarium-assets-<hash>.zip` supplies models, textures, handbook data, catalogs, and recipes.

Unpack both Techarium archives into the same `mods/techarium` directory. Run these commands inside a fresh copy of `techarium-layers/`.

```bash
sha256sum -c SHA256SUMS
mkdir -p mods/techarium mods/echo
unzip -q techarium-*.marrow -d mods/techarium
unzip -q techarium-assets-*.zip -d mods/techarium
unzip -q echo-*.marrow -d mods/echo
marrow install --prism "$INSTANCE" --mc 26.4.1 --build-pack "$PWD/mods"
```

## Run a dedicated server

Install the same pack configuration and mod versions on the server and on every client. Compile a native `.clot` image for each host platform. Place the Marrow agent JAR, bridge JAR, native runtime library, `techarium.clot`, and Minecraft 26.4.1 `server.jar` in the server directory, then launch Java.

```bash
java -Xss8m --enable-native-access=ALL-UNNAMED -javaagent:marrow-agent-core.jar \
  -Dmarrow.server=true -Dmarrow.mc=26.4.1 -Dmarrow.dll="$PWD/libmarrow.so" \
  -Dmarrow.clot="$PWD/techarium.clot" -jar server.jar nogui
```

## Package downloads from source

Prepare Blood 0.0.30, Marrow 0.3.25, Echo 0.4.0, JDK 25, and a populated Prism 26.4.1 library. Packaging runs on pure Blood with no Python runtime. Set `ECHO_SRC` to Echo's `packages/echo` directory and `MARROW_PRISM_DIR` to the Prism root if they differ from [tools/env.sh](../tools/env.sh). Run every step from the repository root in the same shell environment.

```bash
source tools/env.sh
bash tools/build.sh
.toolchain/techarium-tools distribute --native --layers
```

If you start from a project ZIP and need a local Echo checkout, extract Echo from the staged source archive before building.

```bash
unzip -q dist/techarium-source.zip 'mods/echo/*' -d .toolchain/core
export ECHO_SRC="$PWD/.toolchain/core/mods/echo"
```

The table below lists what `.toolchain/techarium-tools distribute` from [tools/release/distribute.blood](../tools/release/distribute.blood) produces under `dist/`.

| Flag or default | Output in `dist/` | Notes |
| --- | --- | --- |
| Default | `techarium-source.zip` and `.sha256` | Always written from `build/mods/`. `bash tools/stage.sh` is enough for a source-only build. |
| `--native` | `techarium-<os>-<arch>.zip`, `.sha256`, `techarium-almanac.json`, `techarium-pack.json` | Packages `dist/techarium.clot` right after `tools/build.sh` on the build host. |
| `--layers` | `techarium-layers/` with `SHA256SUMS` | Runs `marrow pack` for Techarium and Echo using a temporary SDK root. |

Pass `--pack <path>` flags to `tools/stage.sh` or `tools/build.sh` before running `distribute`. If you set `ARTIFACT` to a custom stem, export the same `ARTIFACT` value for both the build and distribution commands.

If `marrow install` cannot find a Linux host runtime built by [tools/build-host.sh](../tools/build-host.sh), append these three flags.

```bash
--agent-jar "$MARROW_SDK/host/build/marrow-agent-core.jar" \
--bridge-jar "$MARROW_SDK/host/build/marrow-bridge-core.jar" \
--dll "$MARROW_SDK/packages/runtime/build/libmarrow.so"
```

## Credits

The Farmer model adapts AdityaVG13's RoboRails artwork from GTRobots revision `aff98b04fbfbab9f1e323a4a8ce8dfba8650db01`. Keep `licenses/GTRobots.txt`, the Marrow and Echo notices, and Vessel notices with any redistributed archive. The source tree also carries the Farmer MIT license at [mod/assets/techarium/data/LICENSE](../mod/assets/techarium/data/LICENSE).
