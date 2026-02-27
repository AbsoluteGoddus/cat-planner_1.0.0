local ui = require("ui.body")
ui.setup.control_setup = {
    ui_is_open = false
}
local setup = require("utility.player_setup")

script.on_init(function()
    for _, player in pairs(game.players) do
        setup.initialize_storage(player, ui.setup)
    end

    local freeplay = remote.interfaces["freeplay"]
    if freeplay then -- Disable freeplay popup-message
        if freeplay["set_skip_intro"] then remote.call("freeplay", "set_skip_intro", true) end
        if freeplay["set_disable_crashsite"] then remote.call("freeplay", "set_disable_crashsite", true) end
    end
end)

script.on_event(defines.events.on_lua_shortcut, function(event)
    local player = game.get_player(event.player_index)
    local player_storage = storage.players[player.index]

    if event.prototype_name == "cpln_toggle_gui" then
        player_storage.ui_is_open = not player_storage.ui_is_open
        if player_storage.ui_is_open then
            ui.rebuild_body(player)
        else
            ui.destroy_body(player)
        end
    end
end)

script.on_event(defines.events.on_player_created, function(event)
    local player = game.get_player(event.player_index)

    setup.initialize_storage(player, ui.setup)
end)

script.on_event(defines.events.on_gui_click, function(event)
    if not (event.element and event.element.valid) then return end

    local player = game.get_player(event.player_index)
    local player_storage = storage.players[player.index]
    local element = event.element

    if element.name == "cpln_delete_objective" then
        ui.objectives.on_click.trash_objective_button(player, player_storage, event)
    end
end)

script.on_event(defines.events.on_gui_elem_changed, function(event)
    if not (event.element and event.element.valid) then return end

    local player = game.get_player(event.player_index)
    local player_storage = storage.players[player.index]
    local element = event.element

    if element.name == "cpln_choose_objective_recipe" then
        ui.objectives.on_elem_changed.choose_objective_recipe(player, player_storage, event)
    elseif element.name == "cpln_add_new_objective_button" then
        ui.objectives.on_elem_changed.add_new_objective_button(player, player_storage, event)
    end
end)

script.on_event(defines.events.on_gui_selection_state_changed, function(event)
    if not (event.element and event.element.valid) then return end

    local player = game.get_player(event.player_index)
    local player_storage = storage.players[player.index]
    local element = event.element

    if element.name == "cpln_dropdown_objective_value_type" then
        ui.objectives.on_selection_state_changed.objective_value_type_dropdown(player, player_storage, event)
    elseif element.name == "cpln_dropdown_objective_type" then
        ui.objectives.on_selection_state_changed.objective_type_dropdown(player, player_storage, event)
    end
end)

script.on_event(defines.events.on_gui_text_changed, function(event)
    if not (event.element and event.element.valid) then return end

    local player = game.get_player(event.player_index)
    local player_storage = storage.players[player.index]
    local element = event.element

    if element.name == "cpln_textfield_objective_amount" then
        ui.objectives.on_text_changed.objective_amount(player, player_storage, event)
    end
end)

script.on_event(defines.events.on_tick, function(event)
    if not storage.pending_scrolls then return end

    for player_index, scroll_info in pairs(storage.pending_scrolls) do
        local player = game.get_player(player_index)
        if player and player.valid then
            local body = player.gui.screen.cpln_body
            if body and body.valid then
                local scroll = body.flow.objectives.scroll
                if scroll and scroll.valid then
                    if scroll_info.mode == "last" then
                        scroll.scroll_to_bottom()
                    elseif scroll_info.mode == "element" and scroll_info.element_index ~= 0 then
                        local child = scroll.children[scroll_info.element_index]
                        if child and child.valid then
                            scroll.scroll_to_element(child)
                        end
                    end
                end
            end
        end
    end

    storage.pending_scrolls = nil
end)
