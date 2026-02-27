local util = {}
storage.players = {}

function util.initialize_storage(player, setup_table)
    if storage.players[player.index] then return end
    storage.players[player.index] = setup_table
end

return util
