_addon.name = 'AutoWS'
_addon.author = 'AI'
_addon.version = '1.0'

require('sets')

windower.register_event('tp change', function(new_tp, old_tp)
    local player = windower.ffxi.get_player()
    
    -- Check if you are in combat, have a target, and hit 1000+ TP
    if player and player.status == 1 and windower.ffxi.get_mob_by_target('t') and new_tp >= 1000 then
        -- Sends the command directly to the game console
       -- windower.send_command('input /ws "Savage Blade" <t>')
        windower.send_command('input /ws "Sniper Shot" <t>')
    end
end)
