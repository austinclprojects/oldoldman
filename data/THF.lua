include('organizer-lib')

function get_sets()
    TP_Index = 1
    Idle_Index = 1

    
    ta_hands = {name="Adhemar Wristbands +1"}
    acc_hands = {name="Adhemar Wristbands +1"}
    wsd_hands = {name="Meg. Gloves +1",}
    crit_hands = {name="Adhemar Wristbands +1"}
    dt_hands = { name="Herculean Gloves", augments={'Accuracy+30','Damage taken-4%','STR+9','Attack+4',}}
    waltz_hands = { name="Herculean Gloves", augments={'Accuracy+22','"Waltz" potency +11%','STR+9',}}
    
    sets.weapons = {}
    sets.weapons[1] = {main="Taming Sari"}
    sets.weapons[2]={main="Twashtar"}
    sets.weapons[3]={main="Atoyac"}
    
    sets.JA = {}
--    sets.JA.Conspirator = {body="Raider's Vest +2"}
--    sets.JA.Accomplice = {head="Raider's Bonnet +2"}
--    sets.JA.Collaborator = {head="Raider's Bonnet +2"}
    sets.JA['Perfect Dodge'] = {hands="Plun. Armlets +1"}
    sets.JA.Steal = {ammo="Barathrum",neck="Pentagalus Charm",hands="Thief's Kote",
        waist="Key Ring Belt",legs="Pillager's Culottes +1",feet="Pillager's Poulaines +1"}
    sets.JA.Flee = {feet="Pillager's Poulaines +1"}
    sets.JA.Despoil = {ammo="Barathrum",legs="Raider's Culottes +2",feet="Skulker's Poulaines"}
--    sets.JA.Mug = {head="Assassin's Bonnet +2"}
    sets.JA.Waltz = {    head="Mummu Bonnet",
    body="Meg. Cuirie +1",
    hands="Mummu Wrists +1",
    legs="Meg. Chausses +1",

    feet="Mummu Gamashes +1",
    neck="Sanctity Necklace",
    waist="Phos Belt",
    left_ear="Bloodbead Earring",
    left_ring="Enlivened Ring",
    right_ring="Mummu Ring",
    back="Sharpeye Mantle",
    }
    
    sets.WS = {}
    sets.WS.SA = {}
    sets.WS.TA = {}
    sets.WS.SATA = {}

    sets.WS["Aeolian Edge"] = {    
    ammo="Ghastly Tathlum",
    head="Mummu Bonnet +2",
    body={ name="Herculean Vest", augments={'Accuracy+5','Enmity+5','Weapon skill damage +5%','Accuracy+18 Attack+18','Mag. Acc.+16 "Mag.Atk.Bns."+16',}},
    hands="Meg. Gloves +2",
    legs="Shned. Tights +1",
    feet="Trotter Boots",
    neck="Sanctity Necklace",
    waist="Aquiline Belt",
    left_ear="Hecate's Earring",
    right_ear="Friomisi Earring",
    left_ring="Enlivened Ring",
    right_ring="Shiva Ring +1",
    back="Toutatis's Cape", }

    sets.WS.Evisceration = {
    ammo="Aurgelmir Orb",
    head="Meghanada Visor +2",
    body={ name="Herculean Vest", augments={'Accuracy+5','Enmity+5','Weapon skill damage +5%','Accuracy+18 Attack+18','Mag. Acc.+16 "Mag.Atk.Bns."+16',}},
    hands="Meg. Gloves +2",
    legs="Meg. Chausses +2",
    feet="Mummu Gamash. +2",
    neck="Sanctity Necklace",
    waist="Windbuffet Belt +1",
    left_ear="Dudgeon Earring",
    right_ear="Heartseeker Earring",
    left_ring="Epona's Ring",
    right_ring="Chirich Ring",
    back={ name="Toutatis's Cape", augments={'Weapon skill damage +10%',}},
  }

    sets.WS["Rudra's Storm"] = {    
    ammo="Aurgelmir Orb",
    head="Meghanada Visor +2",
    body={ name="Herculean Vest", augments={'Accuracy+5','Enmity+5','Weapon skill damage +5%','Accuracy+18 Attack+18','Mag. Acc.+16 "Mag.Atk.Bns."+16',}},
    hands="Meg. Gloves +2",
    legs="Meg. Chausses +2",
    feet="Mummu Gamash. +2",
    neck="Sanctity Necklace",
    waist="Windbuffet Belt +1",
    left_ear="Dudgeon Earring",
    right_ear="Heartseeker Earring",
    left_ring="Epona's Ring",
    right_ring="Chirich Ring",
    back={ name="Toutatis's Cape", augments={'Weapon skill damage +10%',}},
  }
        
    sets.WS.SA["Rudra's Storm"] = set_combine(sets.WS["Rudra's Storm"],{    
    ammo="Aurgelmir Orb",
    head="Meghanada Visor +2",
    body={ name="Herculean Vest", augments={'Accuracy+5','Enmity+5','Weapon skill damage +5%','Accuracy+18 Attack+18','Mag. Acc.+16 "Mag.Atk.Bns."+16',}},
    hands="Meg. Gloves +2",
    legs="Meg. Chausses +2",
    feet="Mummu Gamash. +2",
    neck="Sanctity Necklace",
    waist="Windbuffet Belt +1",
    left_ear="Dudgeon Earring",
    right_ear="Heartseeker Earring",
    left_ring="Epona's Ring",
    right_ring="Chirich Ring",
    back={ name="Toutatis's Cape", augments={'Weapon skill damage +10%',}},
}
    )
        
    sets.WS.TA["Rudra's Storm"] = set_combine(sets.WS["Rudra's Storm"],{    
    ammo="Aurgelmir Orb",
    head="Meghanada Visor +2",
    body={ name="Herculean Vest", augments={'Accuracy+5','Enmity+5','Weapon skill damage +5%','Accuracy+18 Attack+18','Mag. Acc.+16 "Mag.Atk.Bns."+16',}},
    hands="Meg. Gloves +2",
    legs="Meg. Chausses +2",
    feet="Mummu Gamash. +2",
    neck="Sanctity Necklace",
    waist="Windbuffet Belt +1",
    left_ear="Dudgeon Earring",
    right_ear="Heartseeker Earring",
    left_ring="Epona's Ring",
    right_ring="Chirich Ring",
    back={ name="Toutatis's Cape", augments={'Weapon skill damage +10%',}},

        }
    )
    
    sets.WS["Mandalic Stab"] = sets.WS["Rudra's Storm"]
        
    sets.WS.SA["Mandalic Stab"] = sets.WS.SA["Rudra's Storm"]
        
    sets.WS.TA["Mandalic Stab"] = sets.WS.TA["Rudra's Storm"]

    sets.WS.Exenterator = {ammo="Seething Bomblet +1",
    head="Mummu Bonnet",
    body="Meg. Cuirie +1",
    hands="Mummu Wrists +1",
    legs="Meg. Chausses +1",

    feet="Mummu Gamashes +1",
    neck="Sanctity Necklace",
    waist="Phos Belt",
    left_ear="Bloodbead Earring",
    left_ring="Enlivened Ring",
    right_ring="Mummu Ring",
    back="Sharpeye Mantle",
    }
        
    TP_Set_Names = {"Low Man","Delay Cap","Evasion","TH","Acc","DT"}
    sets.TP = {}
    sets.TP['Low Man'] = {

    ammo="Aurgelmir Orb",
    head="Mummu Bonnet +2",
    body="Mummu Jacket +2",
    hands="Mummu Wrists +2",
    legs="Meg. Chausses +2",
    feet="Mummu Gamash. +2",
    neck="Sanctity Necklace",
    waist="Windbuffet Belt +1",
    left_ear="Dudgeon Earring",
    right_ear="Heartseeker Earring",
    left_ring="Epona's Ring",
    right_ring="Chirich Ring",
    back={ name="Toutatis's Cape", augments={'Weapon skill damage +10%',}},  
    }
        
    sets.TP['TH'] = set_combine(sets.TP['Low Man'],{
        hands={ name="Plun. Armlets +1", augments={'Enhances "Perfect Dodge" effect',}},
        feet="Espial Socks",
    })
        
    sets.TP['Acc'] = {


    ammo="Aurgelmir Orb",
    head="Mummu Bonnet +2",
    body="Mummu Jacket +2",
    hands="Mummu Wrists +2",
    legs="Meg. Chausses +2",
    feet="Mummu Gamash. +2",
    neck="Sanctity Necklace",
    waist="Windbuffet Belt +1",
    left_ear="Dudgeon Earring",
    right_ear="Heartseeker Earring",
    left_ring="Epona's Ring",
    right_ring="Chirich Ring",
    back={ name="Toutatis's Cape", augments={'Weapon skill damage +10%',}}, 
    }
        
    sets.TP['Delay Cap'] = {
    ammo="Aurgelmir Orb",
    head="Mummu Bonnet +2",
    body="Mummu Jacket +2",
    hands="Mummu Wrists +2",
    legs="Meg. Chausses +2",
    feet="Mummu Gamash. +2",
    neck="Sanctity Necklace",
    waist="Windbuffet Belt +1",
    left_ear="Dudgeon Earring",
    right_ear="Heartseeker Earring",
    left_ring="Epona's Ring",
    right_ring="Chirich Ring",
    back={ name="Toutatis's Cape", augments={'Weapon skill damage +10%',}},
    }        
    sets.TP.Evasion = {
    ammo="Aurgelmir Orb",
    head="Mummu Bonnet +2",
    body="Mummu Jacket +2",
    hands="Mummu Wrists +2",
    legs="Meg. Chausses +2",
    feet="Mummu Gamash. +2",
    neck="Sanctity Necklace",
    waist="Windbuffet Belt +1",
    left_ear="Dudgeon Earring",
    right_ear="Heartseeker Earring",
    left_ring="Epona's Ring",
    right_ring="Chirich Ring",
    back={ name="Toutatis's Cape", augments={'Weapon skill damage +10%',}},
    }
                
    sets.TP.DT = {
    ammo="Aurgelmir Orb",
    head="Mummu Bonnet +2",
    body="Mummu Jacket +2",
    hands="Mummu Wrists +2",
    legs="Meg. Chausses +2",
    feet="Mummu Gamash. +2",
    neck="Sanctity Necklace",
    waist="Windbuffet Belt +1",
    left_ear="Dudgeon Earring",
    right_ear="Heartseeker Earring",
    left_ring="Epona's Ring",
    right_ring="Chirich Ring",
    back={ name="Toutatis's Cape", augments={'Weapon skill damage +10%',}},
    }
    
    Idle_Set_Names = {'Normal','MDT',"STP"}
    sets.Idle = {}
    sets.Idle.Normal = {

    ammo="Aurgelmir Orb",
    head="Mummu Bonnet +2",
    body="Mummu Jacket +2",
    hands="Mummu Wrists +2",
    legs="Meg. Chausses +2",
    feet="Mummu Gamash. +2",
    neck="Sanctity Necklace",
    waist="Windbuffet Belt +1",
    left_ear="Dudgeon Earring",
    right_ear="Heartseeker Earring",
    left_ring="Epona's Ring",
    right_ring="Shneddick Ring",
    back={ name="Toutatis's Cape", augments={'Weapon skill damage +10%',}},
    }
                
    sets.Idle.MDT = {    
    ammo="Aurgelmir Orb",
    head="Mummu Bonnet +2",
    body="Mummu Jacket +2",
    hands="Mummu Wrists +2",
    legs="Meg. Chausses +2",
    feet="Mummu Gamash. +2",
    neck="Sanctity Necklace",
    waist="Windbuffet Belt +1",
    left_ear="Dudgeon Earring",
    right_ear="Heartseeker Earring",
    left_ring="Epona's Ring",
    right_ring="Shneddick Ring",
    back={ name="Toutatis's Cape", augments={'Weapon skill damage +10%',}},
    }
    
    sets.Idle['STP'] = {
    ammo="Aurgelmir Orb",
    head="Mummu Bonnet +2",
    body="Mummu Jacket +2",
    hands="Mummu Wrists +2",
    legs="Meg. Chausses +2",
    feet="Mummu Gamash. +2",
    neck="Sanctity Necklace",
    waist="Windbuffet Belt +1",
    left_ear="Dudgeon Earring",
    right_ear="Heartseeker Earring",
    left_ring="Epona's Ring",
    right_ring="Shneddick Ring",
    back={ name="Toutatis's Cape", augments={'Weapon skill damage +10%',}},
    }
    
    
        
    sets.FastCast = {
    ammo="Aurgelmir Orb",
    head="Mummu Bonnet +2",
    body="Mummu Jacket +2",
    hands="Mummu Wrists +2",
    legs="Meg. Chausses +2",
    feet="Trotter Boots",
    neck="Sanctity Necklace",
    waist="Windbuffet Belt +1",
    left_ear="Dudgeon Earring",
    right_ear="Heartseeker Earring",
    left_ring="Epona's Ring",
    right_ring="Chirich Ring",
    back={ name="Toutatis's Cape", augments={'Weapon skill damage +10%',}},
        }
    
    
    sets.frenzy = {head="Frenzy Sallet"}
end

function precast(spell)
    if sets.JA[spell.english] then
        equip(sets.JA[spell.english])
    elseif spell.type=="WeaponSkill" then
        send_command('@input /echo '..spell.english)
        if sets.WS[spell.english] then equip(sets.WS[spell.english]) end
        if buffactive['sneak attack'] and buffactive['trick attack'] and sets.WS.SATA[spell.english] then equip(sets.WS.SATA[spell.english])
        elseif buffactive['sneak attack'] and sets.WS.SA[spell.english] then equip(sets.WS.SA[spell.english])
        elseif buffactive['trick attack'] and sets.WS.TA[spell.english] then equip(sets.WS.TA[spell.english]) end
    elseif string.find(spell.english,'Waltz') then
        equip(sets.JA.Waltz)
    elseif spell.action_type == "Magic" then
        equip(sets.FastCast)
    end
end

function aftercast(spell)
    if player.status=='Engaged' then
        equip(sets.TP[TP_Set_Names[TP_Index]])
    else
        equip(sets.Idle[Idle_Set_Names[Idle_Index]])
    end
end

function status_change(new,old)
    if T{'Idle','Resting'}:contains(new) then
        equip(sets.Idle[Idle_Set_Names[Idle_Index]])
    elseif new == 'Engaged' then
        equip(sets.TP[TP_Set_Names[TP_Index]])
    end
end

function buff_change(buff,gain_or_loss)
    if buff=="Sneak Attack" then
        soloSA = gain_or_loss
    elseif buff=="Trick Attack" then
        soloTA = gain_or_loss
    elseif gain_or_loss and buff == 'Sleep' and player.hp > 99 then
        print('putting on Frenzy sallet!')
        equip(sets.frenzy)
    end
end

function self_command(command)
    if command == 'toggle TP set' then
        TP_Index = TP_Index +1
        if TP_Index > #TP_Set_Names then TP_Index = 1 end
        send_command('@input /echo ----- TP Set changed to '..TP_Set_Names[TP_Index]..' -----')
        equip(sets.TP[TP_Set_Names[TP_Index]])
    elseif command == 'toggle Idle set' then
        Idle_Index = Idle_Index +1
        if Idle_Index > #Idle_Set_Names then Idle_Index = 1 end
        send_command('@input /echo ----- Idle Set changed to '..Idle_Set_Names[Idle_Index]..' -----')
        equip(sets.Idle[Idle_Set_Names[Idle_Index]])
    end
end