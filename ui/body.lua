local ui = require("ui.base")
require("ui.objectives")
require("ui.solution")


function ui.destroy_body(player)
    if player.gui.screen.cpln_body then
        player.gui.screen.cpln_body.destroy()
    end
end

function ui.build_body(player)
    local player_data = storage.players[player.index]

    local body_frame = player.gui.screen.add { type = "frame", name = "cpln_body", caption = { "cpln.body_caption" } }
    body_frame.auto_center = true
    body_frame.style.minimal_width = 800
    body_frame.style.minimal_height = 600
    body_frame.style.maximal_width = 1000
    body_frame.style.maximal_height = 1000

    local body_flow = body_frame.add { type = "flow", direction = "vertical", name = "flow" }
    body_flow.style.vertical_spacing = 15 -- To create a border between objectives and the solution

    ui.rebuild_objectives(player, body_flow)
    ui.rebuild_solution(player, body_flow)
end

function ui.rebuild_body(player)
    ui.destroy_body(player)
    ui.build_body(player)
end

return ui
