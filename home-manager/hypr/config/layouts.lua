hl.config({
    scrolling = {
        column_width             = 0.3333,
        explicit_column_widths   = "0.3333, 0.5, 0.667",
        follow_min_visible       = 0.15,
        direction                = "right",
        fullscreen_on_one_column = false,
        wrap_focus               = false,
        wrap_swapcol             = false,
    },
})
hl.config({
    master = {
        new_status                    = "inherit",
        orientation                   = "center",
        slave_count_for_center_master = 0,
        mfact                         = 0.33333,
    },
})
-- 1. Register the layout (1 -> 2 -> 3 equal columns)
hl.layout.register("equal_row_from_2", {
    recalculate = function(ctx)
        local n = #ctx.targets
        if n == 0 then
            return
        end

        if n == 1 then
            ctx.targets[1]:place(ctx.area)
            return
        end

        local cols = math.min(n, 3)
        for i = 1, cols do
            ctx.targets[i]:place(ctx:column(i, cols))
        end

        -- Fallback: keep any ungrouped 4th+ target inside the 3rd column
        if n > 3 then
            local col3 = ctx:column(3, 3)
            for i = 4, n do
                ctx.targets[i]:place(col3)
            end
        end
    end,
})

hl.config({
    general = {
        layout = "scrolling",
        -- layout = "lua:equal_row_from_2",
    },
    group = {
        auto_group = true,
    },
})

-- 2. Make all windows tabbed on launch, keeping windows 1–3 in separate columns
hl.on("window.open", function(win)
    local ws = win.workspace
    if not ws or ws.tiled_layout ~= "lua:equal_row_from_2" or win.floating then
        return
    end

    local tiled = {}
    for _, w in pairs(hl.get_windows({ workspace = ws })) do
        if not w.floating then
            table.insert(tiled, w)
        end
    end

    local count = #tiled

    if count == 1 then
        -- 1st window: convert into a tabbed group
        if win.group == nil then
            hl.dispatch(hl.dsp.group.toggle({ window = win }))
        end
    elseif count == 2 or count == 3 then
        -- 2nd & 3rd windows: pop out of the previous window's group so they form a new column,
        -- then convert into their own standalone tabbed group
        if win.group ~= nil then
            hl.dispatch(hl.dsp.window.move({ window = win, out_of_group = true }))
        end
        if win.group == nil then
            hl.dispatch(hl.dsp.group.toggle({ window = win }))
        end
    else
        -- 4th+ windows: auto_group already merges them into the focused group;
        -- if somehow ungrouped, turn into a group as a fallback
        if win.group == nil then
            hl.dispatch(hl.dsp.group.toggle({ window = win }))
        end
    end
end)
