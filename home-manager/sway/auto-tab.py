#! /usr/bin/env nix-shell
#! nix-shell -i python3 -p python3Packages.i3ipc
import i3ipc

ipc = i3ipc.Connection()

def count_tiled_leaves(node):
    if node.type in ("con", "floating_con") and node.app_id or node.window:
        return 0 if node.type == "floating_con" else 1
    return sum(count_tiled_leaves(child) for child in node.nodes)

def on_window_new(ipc, event):
    tree = ipc.get_tree()
    focused = tree.find_focused()
    if not focused or focused.type == "floating_con":
        return

    workspace = focused.workspace()
    if not workspace:
        return

    tiled_count = count_tiled_leaves(workspace)

    # First 3 windows stay side-by-side in the root splith workspace.
    # On the 4th+ window, isolate the focused node into its own tabbed container.
    if tiled_count >= 4 and focused.parent.layout != "tabbed":
        # Wait: when window 4 spawns in a splith workspace, it becomes the 4th sibling.
        # Moving it into the previously focused column or splitting before spawn works best.
        # Moving 'left' merges it into the 3rd column if we first convert the target to tabbed:
        siblings = [n for n in workspace.nodes if n.nodes or n.app_id or n.window]
        if len(siblings) >= 4:
            # Focus previous window, turn it into a tabbed sub-container, then merge the new window in
            ipc.command("focus prev; splitv; layout tabbed; focus next; move left")

ipc.on("window::new", on_window_new)
ipc.main()
