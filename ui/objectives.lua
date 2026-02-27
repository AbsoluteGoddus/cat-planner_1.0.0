local ui = require("ui.base")
local magic = require("utility.magic")

ui.setup.objectives = {
    objectives = {},
    scroll_pane_mode = "none",
    scroll_pane_mode_element = 0
}
ui.objectives = {
    on_click = {},                   -- Button
    on_elem_changed = {},            -- Choose Button
    on_selection_state_changed = {}, -- Dropdown
    on_text_changed = {}             -- Textfield
}

function ui.destroy_objectives(player, parent)
    parent = parent or player.gui.screen.cpln_body.flow
    if parent.objectives then
        parent.objectives.destroy()
    end
end

-- Creates the outer frame + scroll pane + inner flow structure (called only once)
function ui.build_objectives(player, parent)
    local objectives = parent.add { type = "frame", style = "cpln_vertical_content_frame", name = "objectives" }
    objectives.style.top_padding = 0
    objectives.style.left_padding = 0
    objectives.style.bottom_padding = 0
    objectives.style.right_padding = 0
    objectives.style.maximal_height = 200

    local scroll = objectives.add { type = "scroll-pane", name = "scroll" }
    scroll.style.width = 970 * 1.25 * magic.gui_scale_ratio
    scroll.style.extra_top_padding_when_activated = 0
    scroll.style.extra_left_padding_when_activated = 0
    scroll.style.extra_bottom_padding_when_activated = 0
    scroll.style.extra_right_padding_when_activated = 0

    local oflow = scroll.add { type = "flow", direction = "vertical", name = "oflow" }
    oflow.style.left_padding = 5
    oflow.style.top_padding = 10
    oflow.style.right_padding = 10
    oflow.style.bottom_padding = 10
    oflow.style.vertical_spacing = 5
end

-- Populates the inner flow with objective rows and the add button
function ui.populate_objectives_content(player, oflow)
    local player_storage = storage.players[player.index]
    local objective_storage = player_storage.objectives

    player.clear_console()

    for i, v in ipairs(objective_storage.objectives) do
        player.print("[" .. i .. "] = {" .. v.recipe .. "}")
        local flow = oflow.add { type = "flow" }

        local item_selector = flow.add { type = "choose-elem-button", name = "cpln_choose_objective_recipe", tags = { objective_index = i }, elem_type = "item" }
        local prototype_name = v.recipe

        if v.recipe and v.recipe ~= "nil" and v.recipe ~= "" then
            item_selector.elem_value = v.recipe
            local item_prototype = prototypes.item[v.recipe]
            if item_prototype then
                prototype_name = item_prototype.localised_name
            end
        end

        -- Recipe label
        local label = flow.add { type = "label", caption = prototype_name }
        label.style.height = 50 * magic.gui_scale_ratio
        label.style.width = 200 * magic.gui_scale_ratio
        label.style.top_padding = 0
        label.style.bottom_padding = 0
        label.style.vertical_align = "center"
        label.style.horizontal_align = "center"
        label.style.font = "heading-2"
        label.style.single_line = true

        -- Objective Amount
        local objective_amount = flow.add { name = "cpln_textfield_objective_amount", type = "textfield",
            text = v.amount, numeric = true, allow_decimal = true, lose_focus_on_confirm = true,
            tags = { objective_index = i } }
        objective_amount.style.width = 75 * magic.gui_scale_ratio
        objective_amount.style.height = 50 * magic.gui_scale_ratio

        -- Objective Value type
        if v.objective_type ~= 2 then -- If Objective Type is Maximize, this should not be rendered
            local dropdown_objective_value_type = flow.add { name = "cpln_dropdown_objective_value_type", type = "drop-down", items = {
                { "cpln.objective_value_belts" },
                { "cpln.objective_value_machines" },
                { "cpln.objective_value_items_per_second" },
                { "cpln.objective_value_items_per_minute" },
                { "cpln.objective_value_items_per_hour" },
            }, selected_index = v.objective_value_type, tags = { objective_index = i } } -- Default is cpln.objective_value_items_per_minute
            dropdown_objective_value_type.style.height = 50 * magic.gui_scale_ratio
            dropdown_objective_value_type.style.minimal_width = 150 * magic.gui_scale_ratio
        end

        -- Objective Type
        local dropdown_objective_type = flow.add { name = "cpln_dropdown_objective_type", type = "drop-down", items = {
            { "cpln.objective_type_output" },
            { "cpln.objective_type_maximize" },
            { "cpln.objective_type_external_limit" },
            { "cpln.objective_type_absolute_limit" }
        }, selected_index = v.objective_type, tags = { objective_index = i } } -- Default is cpln.objective_type_output
        dropdown_objective_type.style.height = 50 * magic.gui_scale_ratio
        dropdown_objective_type.style.minimal_width = 150 * magic.gui_scale_ratio
        if v.objective_type == 2 then                                                          -- Only if objective type is maximize this should be larger
            dropdown_objective_type.style.minimal_width = ((5 * 1.25 + 10 * 1.25 + 2 * 1.25) + -- 15 is the left padding + the right padding of the two dorpdowns combined, but I have no Idea why that isn't enougth
                    2 * 150) *
                magic.gui_scale_ratio                                                          -- 145 the the size of a single dropdown
        end

        local trash_button = flow.add { type = "sprite-button", name = "cpln_delete_objective", tags = { objective_index = i }, sprite = "utility.trash" }
    end

    -- Old
    -- local add_objective_button = oflow.add { type = "button", caption = { "cpln.add_new_objective" }, name = "cpln_add_new_objective_button" }
    local add_objective_button = oflow.add { type = "choose-elem-button", name = "cpln_add_new_objective_button", elem_type = "item", style = "button" }
    add_objective_button.style.height = 50 * magic.gui_scale_ratio

    local add_objective_button_label = add_objective_button.add { type = "label", caption = { "cpln.add_new_objective" } }
    add_objective_button_label.style.height = 40 * magic.gui_scale_ratio
    add_objective_button_label.style.font = "heading-2"
    add_objective_button_label.style.vertical_align = "center"
    add_objective_button_label.style.horizontal_align = "center"
    add_objective_button_label.style.font_color = { 0, 0, 0 }
end

function ui.rebuild_objectives(player, parent)
    parent = parent or player.gui.screen.cpln_body.flow
    local player_storage = storage.players[player.index]
    local objective_storage = player_storage.objectives

    if parent.objectives then
        -- Scroll pane already exists — just clear and repopulate content
        local oflow = parent.objectives.scroll.oflow
        oflow.clear()
        ui.populate_objectives_content(player, oflow)
    else
        -- First time — build the full structure, then populate
        ui.build_objectives(player, parent)
        local oflow = parent.objectives.scroll.oflow
        ui.populate_objectives_content(player, oflow)
    end

    -- Defer scroll to next tick (scroll pane persists, so layout is known)
    if objective_storage.scroll_pane_mode and objective_storage.scroll_pane_mode ~= "none" then
        storage.pending_scrolls = storage.pending_scrolls or {}
        storage.pending_scrolls[player.index] = {
            mode = objective_storage.scroll_pane_mode,
            element_index = objective_storage.scroll_pane_mode_element or 0
        }
        objective_storage.scroll_pane_mode = "none"
        objective_storage.scroll_pane_mode_element = 0
    end
end

function ui.objectives.on_click.trash_objective_button(player, player_storage, event)
    local element = event.element
    local objective_storage = player_storage.objectives

    table.remove(objective_storage.objectives, element.tags.objective_index)
    ui.rebuild_objectives(player, player.gui.screen.cpln_body.flow)
end

function ui.objectives.on_elem_changed.choose_objective_recipe(player, player_storage, event)
    local element = event.element
    local objective_storage = player_storage.objectives
    local objective = objective_storage.objectives[element.tags.objective_index]
    if not objective then return end

    local selected = element.elem_value
    if type(selected) == "table" then
        objective.recipe = selected.name or ""
    else
        objective.recipe = selected or ""
    end
    ui.rebuild_objectives(player, player.gui.screen.cpln_body.flow)
end

function ui.objectives.on_elem_changed.add_new_objective_button(player, player_storage, event)
    local element = event.element
    local objective_storage = player_storage.objectives

    local selected = element.elem_value
    local recipe_name
    if type(selected) == "table" then
        recipe_name = selected.name
    else
        recipe_name = selected
    end

    if not recipe_name or recipe_name == "" then
        return
    end

    table.insert(objective_storage.objectives, {
        recipe = recipe_name,
        amount = 0,
        objective_value_type = 4,
        objective_type = 1
    })

    objective_storage.scroll_pane_mode = "last"
    ui.rebuild_objectives(player, player.gui.screen.cpln_body.flow)
end

function ui.objectives.on_selection_state_changed.objective_value_type_dropdown(player, player_storage, event)
    local element = event.element
    local objective = player_storage.objectives.objectives[element.tags.objective_index]

    objective.objective_value_type = element.selected_index
end

function ui.objectives.on_selection_state_changed.objective_type_dropdown(player, player_storage, event)
    local element = event.element
    local objective = player_storage.objectives.objectives[element.tags.objective_index]
    local needs_rebuild = false

    if (element.selected_index == 2 and objective.objective_type ~= 2) or objective.objective_type == 2 then
        needs_rebuild = true
    end

    objective.objective_type = element.selected_index

    if needs_rebuild then
        ui.rebuild_objectives(player)
    end
end

function ui.objectives.on_text_changed.objective_amount(player, player_storage, event)
    local element = event.element
    local objective = player_storage.objectives.objectives[element.tags.objective_index]

    objective.amount = element.text
end

return ui
