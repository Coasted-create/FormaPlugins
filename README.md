# Forma plugins for Dalamud

Install **Forma**, **Forma Closet**, or both from this custom repository. Each works independently.

1. Open `/xlsettings` → **Experimental** → **Custom Plugin Repositories**. Paste the following URL, click **+**, enable the entry and save.

   ```text
   https://raw.githubusercontent.com/Coasted-create/FormaPlugins/main/repo.json
   ```

2. Enable the dependencies for your chosen plugin. If you have a development copy, disable it first to avoid loading two copies.
3. Open `/xlplugins`, find the plugin and click **Install**. Right-click it and select **Always auto-update** to opt into automatic updates.

| Plugin | Command | Dependencies |
|---|---|---|
| Forma | `/forma` | Customize+ 2.2.1.3 |
| Forma Closet | `/formacloset` | Penumbra and Glamourer |

Forma edits your own character in the live game. Use `/forma stop` to end a preview. This build targets game version `2026.11.25.0000.0000`. Forma Closet previews outfits and lets you adjust the underlying equipment and mod settings. Use **Revert** to end a try-on. **Keep** changes your active collection. Optional assistant connections are off by default.

## Pair the plugins

Save a whole-character preset in [Forma](https://github.com/Coasted-create/Forma), then open `/forma closet` and enable wardrobe access. In [Forma Closet](https://github.com/Coasted-create/FormaCloset), use `/formacloset studio` to choose the preset on an outfit. **Try on** previews both. **Save** records the look for later. **Keep** asks for confirmation before changing equipment, mod settings and the shape worn by Forma. **Revert** ends the preview.

Forma 3.6 and Forma Closet 2.8 can compare up to three looks, inspect fit and apply temporary outfit adjustments. For fit, enable the extra permission under **Forma → Settings → Editing**. For a three-angle inspection, enable body views and angles in Forma, then choose **Inspect front, side and back** in Closet Studio. Temporary views clear when you close Closet. Only **Save to lookbook** stores matching pictures on this PC. The two share codes keep pictures private.

For a single assistant connection, open `/formacloset setup`. After updating, prepare a new project for the current tool definitions. You can grant optional access to saved shapes, character views and shape edits separately. Views and edits also require an active Forma editor with matching permissions. In-game verification is still pending for this release. See the [Forma checklist](https://github.com/Coasted-create/Forma/blob/main/docs/IN_GAME_TEST.md) and [Closet test report](https://github.com/Coasted-create/FormaCloset/blob/main/docs/TESTING.md).

These are third-party development builds for Windows x64 and Dalamud API 15. Both ZIPs include license and attribution notices for the original projects and contributors. Neither plugin is affiliated with Square Enix.
