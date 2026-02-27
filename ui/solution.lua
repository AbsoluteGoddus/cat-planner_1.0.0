local ui = require("ui.base")

function ui.destroy_solution(player, parent)
    if not parent.cpln_frame_solution_body then return end
    parent.cpln_frame_solution_body.destroy()
end

function ui.build_solution(player, parent)
    local solution_body = parent.add { type = "frame", style = "cpln_vertical_content_frame", name = "cpln_frame_solution_body" }
end

function ui.rebuild_solution(player, parent)
    parent = parent or player.gui.screen.cpln_body.flow
    ui.destroy_solution(player, parent)
    ui.build_solution(player, parent)
end

return ui
