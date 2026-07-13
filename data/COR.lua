-- Original: Motenten / Modified: Arislan
-- Haste/DW Detection Requires Gearinfo Addon

-------------------------------------------------------------------------------------------------------------------
--  Keybinds
-------------------------------------------------------------------------------------------------------------------

--  Modes:      [ F9 ]              Cycle Offense Modes
--              [ CTRL+F9 ]         Cycle Hybrid Modes
--              [ ALT+F9 ]          Cycle Ranged Modes
--              [ WIN+F9 ]          Cycle Weapon Skill Modes
--              [ F10 ]             Emergency -PDT Mode
--              [ ALT+F10 ]         Toggle Kiting Mode
--              [ F11 ]             Emergency -MDT Mode
--              [ F12 ]             Update Current Gear / Report Current Status
--              [ CTRL+F12 ]        Cycle Idle Modes
--              [ ALT+F12 ]         Cancel Emergency -PDT/-MDT Mode
--              [ WIN+C ]           Toggle Capacity Points Mode
--              [ WIN+` ]           Toggle use of Luzaf Ring.
--              [ WIN+Q ]           Quick Draw shot mode selector.
--
--  Abilities:  [ CTRL+- ]          Quick Draw primary shot element cycle forward.
--              [ CTRL+= ]          Quick Draw primary shot element cycle backward.
--              [ ALT+- ]           Quick Draw secondary shot element cycle forward.
--              [ ALT+= ]           Quick Draw secondary shot element cycle backward.
--              [ CTRL+[ ]          Quick Draw toggle target type.
--              [ CTRL+] ]          Quick Draw toggle use secondary shot.
--
--              [ CTRL+C ]          Crooked Cards
--              [ CTRL+` ]          Double-Up
--              [ CTRL+X ]          Fold
--              [ CTRL+S ]          Snake Eye
--              [ CTRL+NumLock ]    Triple Shot
--              [ CTRL+Numpad/ ]    Berserk
--              [ CTRL+Numpad* ]    Warcry
--              [ CTRL+Numpad- ]    Aggressor
--
--  Spells:     [ WIN+, ]           Utsusemi: Ichi
--              [ WIN+. ]           Utsusemi: Ni
--
--  Weapons:    [ WIN+E/R ]         Cycles between available Weapon Sets
--              [ WIN+W ]           Toggle Ranged Weapon Lock
--
--  WS:         [ CTRL+Numpad7 ]    Savage Blade
--              [ CTRL+Numpad8 ]    Last Stand
--              [ CTRL+Numpad4 ]    Leaden Salute
--              [ CTRL+Numpad5 ]    Requiescat
--              [ CTRL+Numpad6 ]    Wildfire
--              [ CTRL+Numpad1 ]    Aeolian Edge
--              [ CTRL+Numpad2 ]    Evisceration
--
--  RA:         [ Numpad0 ]         Ranged Attack
--
--
--              (Global-Binds.lua contains additional non-job-related keybinds)


-------------------------------------------------------------------------------------------------------------------
--  Custom Commands (preface with /console to use these in macros)
-------------------------------------------------------------------------------------------------------------------

--  gs c qd                         Uses the currently configured shot on the target, with either <t> or
--                                  <stnpc> depending on setting.
--  gs c qd t                       Uses the currently configured shot on the target, but forces use of <t>.
--
--  gs c cycle mainqd               Cycles through the available steps to use as the primary shot when using
--                                  one of the above commands.
--  gs c cycle altqd                Cycles through the available steps to use for alternating with the
--                                  configured main shot.
--  gs c toggle usealtqd            Toggles whether or not to use an alternate shot.
--  gs c toggle selectqdtarget      Toggles whether or not to use <stnpc> (as opposed to <t>) when using a shot.
--
--  gs c toggle LuzafRing           Toggles use of Luzaf Ring on and off


-------------------------------------------------------------------------------------------------------------------
-- Setup functions for this job.  Generally should not be modified.
-------------------------------------------------------------------------------------------------------------------

-- Initialization function for this job file.
function get_sets()
    mote_include_version = 2

    -- Load and initialize the include file.
    include('Mote-Include.lua')
end

-- Setup vars that are user-independent.  state.Buff vars initialized here will automatically be tracked.
function job_setup()
    -- QuickDraw Selector
    state.Mainqd = M{['description']='Primary Shot', 'Fire Shot', 'Ice Shot', 'Wind Shot', 'Earth Shot', 'Thunder Shot', 'Water Shot'}
    state.Altqd = M{['description']='Secondary Shot', 'Fire Shot', 'Ice Shot', 'Wind Shot', 'Earth Shot', 'Thunder Shot', 'Water Shot'}
    state.UseAltqd = M(false, 'Use Secondary Shot')
    state.SelectqdTarget = M(false, 'Select Quick Draw Target')
    state.IgnoreTargetting = M(false, 'Ignore Targetting')

    state.QDMode = M{['description']='Quick Draw Mode', 'STP', 'Enhance', 'Potency', 'TH'}

    state.Currentqd = M{['description']='Current Quick Draw', 'Main', 'Alt'}

    -- Whether to use Luzaf's Ring
    state.LuzafRing = M(false, "Luzaf's Ring")
    -- Whether a warning has been given for low ammo
    state.warned = M(false)

    no_swap_gear = S{"Warp Ring", "Dim. Ring (Dem)", "Dim. Ring (Holla)", "Dim. Ring (Mea)",
              "Trizek Ring", "Echad Ring", "Facility Ring", "Capacity Ring",
              "Dev. Bul. Pouch", "Chr. Bul. Pouch", "Liv. Bul. Pouch"}
    elemental_ws = S{"Aeolian Edge", "Leaden Salute", "Wildfire"}
    no_shoot_ammo = S{"Animikii Bullet", "Hauksbok Bullet"}

    -- Sub jobs that grant the Dual Wield trait (lets us equip a weapon in the sub slot).
    dw_subjobs = {['NIN']=true, ['DNC']=true}

    include('Mote-TreasureHunter')

    -- For th_action_check():
    -- JA IDs for actions that always have TH: Provoke, Animated Flourish
    info.default_ja_ids = S{35, 204}
    -- Unblinkable JA IDs for actions that always have TH: Quick/Box/Stutter Step, Desperate/Violent Flourish
    info.default_u_ja_ids = S{201, 202, 203, 205, 207}

    define_roll_values()

    lockstyleset = 1
end

-------------------------------------------------------------------------------------------------------------------
-- User setup functions for this job.  Recommend that these be overridden in a sidecar file.
-------------------------------------------------------------------------------------------------------------------

-- Setup vars that are user-dependent.  Can override this function in a sidecar file.
function user_setup()
    state.OffenseMode:options('Normal', 'LowAcc', 'MidAcc', 'HighAcc', 'STP')
    state.HybridMode:options('Normal', 'DT')
    state.RangedMode:options('STP', 'Normal', 'Acc', 'HighAcc', 'Critical')
    state.WeaponskillMode:options('Normal', 'Acc')
    state.IdleMode:options('Normal', 'DT', 'Refresh')

    state.WeaponSet = M{['description']='Weapon Set', 'Naegling', 'Dagger'}
    -- state.CP = M(false, "Capacity Points Mode")
    state.WeaponLock = M(false, 'Weapon Lock')

    -- Ammo: only Adlivun Bullet is owned (Devastating/Living bullets are not).
    gear.RAbullet = "Adlivun Bullet"
    gear.RAccbullet = "Adlivun Bullet"
    gear.WSbullet = "Adlivun Bullet"
    gear.MAbullet = "Adlivun Bullet"
    gear.QDbullet = "Adlivun Bullet"
    options.ammo_warning_limit = 10

    -- Additional local binds

    send_command('bind @t gs c cycle treasuremode')
    send_command('bind ^` input /ja "Double-up" <me>')
    send_command('bind ^c input /ja "Crooked Cards" <me>')
    send_command('bind ^s input /ja "Snake Eye" <me>')
    send_command('bind ^f input /ja "Fold" <me>')
    send_command('bind !` input /ja "Bolter\'s Roll" <me>')
    send_command ('bind @` gs c toggle LuzafRing')

    send_command('bind ^insert gs c cycleback mainqd')
    send_command('bind ^delete gs c cycle mainqd')
    send_command('bind ^home gs c cycle altqd')
    send_command('bind ^end gs c cycleback altqd')
    send_command('bind ^pageup gs c toggle selectqdtarget')
    send_command('bind ^pagedown gs c toggle usealtqd')

    -- send_command('bind @c gs c toggle CP')
    send_command('bind @q gs c cycle QDMode')
    send_command('bind @e gs c cycleback WeaponSet')
    send_command('bind @r gs c cycle WeaponSet')
    send_command('bind @w gs c toggle WeaponLock')

    send_command('bind ^numlock input /ja "Triple Shot" <me>')

    if player.sub_job == 'WAR' then
        send_command('bind ^numpad/ input /ja "Berserk" <me>')
        send_command('bind ^numpad* input /ja "Warcry" <me>')
        send_command('bind ^numpad- input /ja "Aggressor" <me>')
    end

    send_command('bind ^numpad7 input /ws "Savage Blade" <t>')
    send_command('bind ^numpad8 input /ws "Last Stand" <t>')
    send_command('bind ^numpad4 input /ws "Leaden Salute" <t>')
    send_command('bind ^numpad5 input /ws "Requiescat" <t>')
    send_command('bind ^numpad6 input /ws "Wildfire" <t>')
    send_command('bind ^numpad1 input /ws "Aeolian Edge" <t>')
    send_command('bind ^numpad2 input /ws "Evisceration" <t>')

    send_command('bind %numpad0 input /ra <t>')

    select_default_macro_book()
    set_lockstyle()

    state.Auto_Kite = M(false, 'Auto_Kite')
    Haste = 0
    DW_needed = 0
    DW = false
    moving = false
    update_combat_form()
    determine_haste_group()
end


-- Called when this job file is unloaded (eg: job change)
function user_unload()
    send_command('unbind ^`')
    send_command('unbind ^c')
    send_command('unbind ^s')
    send_command('unbind ^f')
    send_command('unbind !`')
    send_command('unbind @t')
    send_command('unbind @`')
    send_command('unbind ^insert')
    send_command('unbind ^delete')
    send_command('unbind ^home')
    send_command('unbind ^end')
    send_command('unbind ^pageup')
    send_command('unbind ^pagedown')
    send_command('unbind ^,')
    -- send_command('unbind @c')
    send_command('unbind @q')
    send_command('unbind @w')
    send_command('unbind @e')
    send_command('unbind @r')
    send_command('unbind ^numlock')
    send_command('unbind ^numpad/')
    send_command('unbind ^numpad*')
    send_command('unbind ^numpad-')
    send_command('unbind ^numpad8')
    send_command('unbind ^numpad4')
    send_command('unbind ^numpad5')
    send_command('unbind ^numpad6')
    send_command('unbind ^numpad1')
    send_command('unbind ^numpad2')
    send_command('unbind numpad0')

    send_command('unbind #`')
    send_command('unbind #1')
    send_command('unbind #2')
    send_command('unbind #3')
    send_command('unbind #4')
    send_command('unbind #5')
    send_command('unbind #6')
    send_command('unbind #7')
    send_command('unbind #8')
    send_command('unbind #9')
    send_command('unbind #0')
end

-- Define sets and vars used by this job file.
function init_gear_sets()

    ------------------------------------------------------------------------------------------------
    -- Augmented / variable gear definitions (based on items actually owned by Oldoldman).
    -- NOTE: The original template referenced many items/augments not in this character's
    -- inventory (Malignance, Lanun +3, Laksamana +3, Chasseur +1, Oshosi +1, Death Penalty,
    -- Armageddon, Fomalhaut, Ataktos, Devastating/Living bullets, multiple capes, etc.).
    -- Everything below uses only owned gear, optimized for what is available.
    ------------------------------------------------------------------------------------------------

    -- Ammo: only Adlivun Bullet is owned. RAcc/WS/MA/QD bullets all default to it.
    -- (gear.RAbullet / RAccbullet / WSbullet / MAbullet / QDbullet are set in user_setup())
    gear.MeleeAmmo = "Adlivun Bullet"  -- sword/dagger WS do not consume ammo; keep a real bullet equipped (NOT Aurgelmir Orb, a throwing weapon that displaces the gun)

    -- Capes: a single Rosmerta's Cape is owned (STR+20 / Acc+20 Atk+20 / WSD+10% / PDT-10%).
    local Cape_WSD = {name="Camulus's Cape"}
    gear.COR_WS1_Cape = Cape_WSD  -- magical WS (Wildfire / Leaden Salute / Aeolian Edge)
    gear.COR_WS2_Cape = Cape_WSD  -- Savage Blade
    gear.COR_WS3_Cape = Cape_WSD  -- Last Stand
    gear.COR_TP_Cape  = Cape_WSD
    gear.COR_RA_Cape  = Cape_WSD
    gear.COR_SNP_Cape = "Navarch's Mantle"  -- "Enhances Snapshot" effect (owned)
    gear.COR_DW_Cape  = Cape_WSD

    -- Herculean (owned augments)
    gear.Herc_WSD_head = {name="Herculean Helm", augments={'Weapon skill damage +5%','DEX+1','Accuracy+2','Attack+14'}}
    gear.Herc_MAB_head = gear.Herc_WSD_head            -- helm has base MAB+10; no dedicated MAB head owned
    gear.Herc_STP_head = "Meghanada Visor +2"
    gear.Herc_Idle_head = "Meghanada Visor +2"
    gear.Herc_TH_hands = "Meg. Gloves +2"              -- no TH Herculean gloves owned
    gear.Herc_MAB_legs = {name="Herculean Trousers", augments={'Accuracy+22','STR+10','Accuracy+1 Attack+1','Mag. Acc.+18 "Mag.Atk.Bns."+18'}}
    gear.Herc_WSD_legs = gear.Herc_MAB_legs
    gear.Herc_WS_legs  = gear.Herc_MAB_legs
    gear.Herc_RA_legs  = "Meg. Chausses +2"
    gear.Herc_TA_feet  = {name="Herculean Boots", augments={'Accuracy+25 Attack+25','Weapon skill damage +4%','DEX+3','Accuracy+11','Attack+12'}}

    -- Adhemar (owned: Jacket +1 body, Wrist. +1 hands; head/legs not owned)
    gear.Adhemar_B_head = "Meghanada Visor +2"
    gear.Adhemar_B_body = {name="Adhemar Jacket +1", augments={'DEX+12','AGI+12','Accuracy+20'}}
    gear.Adhemar_B_hands = {name="Adhemar Wrist. +1", augments={'DEX+12','AGI+12','Accuracy+20'}}
    gear.Adhemar_A_hands = gear.Adhemar_B_hands
    gear.Adhemar_D_legs = "Meg. Chausses +2"

    -- Taeon (only unaugmented Boots owned)
    gear.Taeon_FC_body = "Ayanmo Corazza +2"
    gear.Taeon_Phalanx_body = "Meg. Cuirie +2"
    gear.Taeon_Phalanx_feet = "Meg. Jam. +2"
    gear.Taeon_DW_feet = "Taeon Boots"  -- base "Dual Wield"+4

    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Precast Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    -- Job ability enhancement gear. The Lanun +3 pieces that enhance these are not owned,
    -- so these are left empty (current TP/idle gear is kept).
    sets.precast.JA['Snake Eye'] = {}
    sets.precast.JA['Wild Card'] = {}
    sets.precast.JA['Random Deal'] = {}

    sets.precast.CorsairRoll = {
        head="Lanun Tricorne +1",          -- "Phantom Roll" effects +50 (owned)
        body="Ayanmo Corazza +2",          -- Damage taken-6%, Haste+4%
        hands="Aya. Manopolas +2",
        legs="Aya. Cosciales +2",          -- Fast Cast+6
        feet="Aya. Gambieras +2",
        neck="Sanctity Necklace",
        ear1="Mache Earring +1",
        ear2="Mache Earring +1",
        ring1="Ayanmo Ring",               -- Damage taken-3
        ring2="Murky Ring",                -- Damage taken-10
        back="Camulus's Mantle",
        waist="Flume Belt",                -- Physical Damage taken-4
        }

    sets.precast.CorsairRoll.Duration = {sub="Rostam"}       -- used when sub job grants Dual Wield (/NIN, /DNC): Rostam offhand
    sets.precast.CorsairRoll.DurationSolo = {main="Rostam"}  -- used when NOT dual wielding: Rostam in main hand
    sets.precast.CorsairRoll.LowerDelay = {}               -- Gunslinger's Cape not owned
    sets.precast.LuzafRing = {ring1="Luzaf's Ring"}        -- acquire to use Luzaf's Ring toggle
    sets.precast.FoldDoubleBust = {}                       -- Lanun Gants +3 not owned

    sets.precast.Waltz = {
        body="Ayanmo Corazza +2",
        ring1="Chirich Ring",
        waist="Flume Belt",
        }
    sets.precast.Waltz['Healing Waltz'] = {}

    sets.precast.FC = {
        head="Herculean Helm",          -- base Fast Cast+7
        body="Ayanmo Corazza +2",
        hands="Aya. Manopolas +2",
        legs="Aya. Cosciales +2",       -- Fast Cast+6
        feet="Aya. Gambieras +2",
        neck="Sanctity Necklace",
        ear1="Mache Earring +1",
        ear2="Sortiarius Earring",
        ring1="Chirich Ring",
        ring2="Epona's Ring",
        back=gear.COR_TP_Cape,
        waist="Windbuffet Belt +1",
        }

    sets.precast.FC.Utsusemi = set_combine(sets.precast.FC, {
        legs="Aya. Cosciales +2",
        })

    -- (10% Snapshot from JP Gifts)
    sets.precast.RA = {
        ammo=gear.RAbullet,
        head="Lanun Tricorne +1",       -- Snapshot (AF head)
        body=gear.Adhemar_B_body,
        hands="Iuitl Wristbands",       -- Enhances "Snapshot" effect
        legs="Meg. Chausses +2",
        feet="Meg. Jam. +2",            -- Snapshot+10
        neck="Ocachi Gorget",           -- Ranged Attack+25, Store TP+5
        ear1="Mache Earring +1",
        ear2="Mache Earring +1",
        ring1="Chirich Ring",
        ring2="Epona's Ring",
        back=gear.COR_SNP_Cape,         -- Navarch's Mantle (Snapshot)
        waist="Windbuffet Belt +1",
        }

    sets.precast.RA.Flurry1 = set_combine(sets.precast.RA, {
        body=gear.Adhemar_B_body,
        })
    sets.precast.RA.Flurry2 = set_combine(sets.precast.RA.Flurry1, {
        feet="Meg. Jam. +2",
        })


    ------------------------------------------------------------------------------------------------
    ------------------------------------- Weapon Skill Sets ----------------------------------------
    ------------------------------------------------------------------------------------------------

    -- Physical melee WS base (Savage Blade / Swift Blade). Sword/dagger WS do not consume
    -- ammo, so a real bullet is kept equipped. Do NOT use Aurgelmir Orb here: it is a
    -- throwing weapon and putting it in ammo displaces the gun.
    sets.precast.WS = {
        ammo=gear.MeleeAmmo,
        head=gear.Herc_WSD_head,        -- WSD+5%
        body="Herculean Vest",          -- WSD+5% / MAB+16 / Acc+18 Atk+18
        hands="Meg. Gloves +2",         -- Weapon skill damage +7%
        legs=gear.Herc_WS_legs,         -- Str+10 / Acc+22
        feet=gear.Herc_TA_feet,         -- WSD+4%
        neck="Sanctity Necklace",       -- Acc+10 Atk+10 MAB+10
        ear1="Moonshade Earring",       -- TP bonus
        ear2="Mache Earring +1",        -- DEX+8 Acc+10
        ring1="Epona's Ring",             -- Acc+6 / Store TP+5 (no STR ring owned)
        ring2="Ayanmo Ring",            -- Acc+6 Atk+6 Damage taken-3
        back=gear.COR_WS2_Cape,         -- WSD+10%
        waist="Caudata Belt",           -- Attack+15 / WS Acc+10
        }

    sets.precast.WS.Acc = set_combine(sets.precast.WS, {
        ammo=gear.RAccbullet,
        ear2="Mache Earring +1",
        ring2="Ayanmo Ring",
        })

    sets.precast.WS['Last Stand'] = {
        ammo=gear.WSbullet,
        head=gear.Herc_WSD_head,        -- WSD+5% / Rng.Atk+15
        body=gear.Adhemar_B_body,       -- Acc/Rng.Acc+35
        hands=gear.Adhemar_B_hands,     -- Rng.Acc+32 / Store TP+7
        legs="Meg. Chausses +2",        -- Rng.Acc+49
        feet=gear.Herc_TA_feet,         -- WSD+4% / Rng.Acc+10
        neck="Ocachi Gorget",           -- Ranged Attack+25
        ear1="Moonshade Earring",
        ear2="Mache Earring +1",
        ring1="Epona's Ring",
        ring2="Ayanmo Ring",
        back=gear.COR_WS3_Cape,         -- WSD+10%
        waist="Caudata Belt",
        }
    sets.precast.WS['Last Stand'].Acc = set_combine(sets.precast.WS['Last Stand'], {
        head="Meghanada Visor +2",      -- Rng.Acc+48
        legs="Meg. Chausses +2",
        ring2="Ayanmo Ring",
        })

    -- Magical WS base (Wildfire / Hot Shot). Full MAB loadout.
    sets.precast.WS['Wildfire'] = {
        ammo=gear.MAbullet,
        head="Jhakri Coronal +2",       -- MAB+41
        body="Jhakri Robe +2",          -- MAB+43
        hands="Jhakri Cuffs +2",        -- MAB+40 / WSD+7%
        legs="Jhakri Slops +2",         -- MAB+42
        feet="Amalric Nails +1",        -- MAB+32 / Magic Damage+20
        neck="Sanctity Necklace",       -- MAB+10 / MACC+10
        ear1="Moonshade Earring",       -- TP bonus
        ear2="Friomisi Earring",        -- MAB+10
        ring1="Moon Ring",              -- MAB+7
        ring2="Shiva Ring +1",          -- INT+9 / MAB+3
        back=gear.COR_WS1_Cape,         -- WSD+10%
        waist="Aswang Sash",            -- MAB+3 / Magic Crit+5%
        }
    sets.precast.WS['Hot Shot'] = sets.precast.WS['Wildfire']

    sets.precast.WS['Leaden Salute'] = set_combine(sets.precast.WS['Wildfire'], {
        head="Jhakri Coronal +2",       -- no Pixie Hairpin +1 owned; keep MAB head
        ear1="Moonshade Earring",
        })

    sets.precast.WS['Evisceration'] = {
        ammo=gear.MeleeAmmo,
        head="Mummu Bonnet +2",         -- Crit rate+5
        body="Mummu Jacket +2",         -- Crit rate+9 / Store TP+6
        hands="Mummu Wrists +2",        -- DA+6 / Crit rate+6
        legs="Mummu Kecks +2",          -- Crit rate+7 / Damage taken-5
        feet="Mummu Gamash. +2",        -- Crit rate+5
        neck="Sanctity Necklace",
        ear1="Moonshade Earring",
        ear2="Mache Earring +1",
        ring1="Epona's Ring",
        ring2="Mummu Ring",             -- Crit rate+3
        back=gear.COR_WS2_Cape,
        waist="Caudata Belt",
        }
    sets.precast.WS['Evisceration'].Acc = set_combine(sets.precast.WS['Evisceration'], {
        head="Meghanada Visor +2",
        body=gear.Adhemar_B_body,
        })

    sets.precast.WS['Savage Blade'] = sets.precast.WS
    sets.precast.WS['Savage Blade'].Acc = set_combine(sets.precast.WS['Savage Blade'], {
        head="Meghanada Visor +2",      -- more Acc
        ear2="Mache Earring +1",
        })

    sets.precast.WS['Swift Blade'] = set_combine(sets.precast.WS, {
        head=gear.Herc_WSD_head,
        hands="Meg. Gloves +2",
        legs=gear.Herc_WS_legs,
        ear2="Mache Earring +1",
        ring2="Ayanmo Ring",
        })
    sets.precast.WS['Swift Blade'].Acc = set_combine(sets.precast.WS['Swift Blade'], {
        head="Meghanada Visor +2",
        })

    sets.precast.WS['Requiescat'] = set_combine(sets.precast.WS['Swift Blade'], {
        ear1="Moonshade Earring",
        ear2="Mache Earring +1",
        }) -- MND mod; limited MND gear owned

    sets.precast.WS['Aeolian Edge'] = set_combine(sets.precast.WS['Wildfire'], {
        ammo=gear.QDbullet,
        ear1="Moonshade Earring",
        })

    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Midcast Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    sets.midcast.FastRecast = sets.precast.FC

    sets.midcast.SpellInterrupt = {
        body="Ayanmo Corazza +2",
        hands="Aya. Manopolas +2",
        legs="Aya. Cosciales +2",
        feet="Aya. Gambieras +2",
        neck="Sanctity Necklace",
        ear1="Mache Earring +1",
        ear2="Sortiarius Earring",
        ring1="Chirich Ring",
        ring2="Murky Ring",
        waist="Flume Belt",
        }
    sets.midcast.Utsusemi = sets.midcast.SpellInterrupt

    sets.midcast.Cure = {
        neck="Sanctity Necklace",
        ear1="Mache Earring +1",
        ear2="Sortiarius Earring",
        ring1="Chirich Ring",
        ring2="Epona's Ring",
        waist="Flume Belt",
        }

    -- Quick Draw (magical JA). Pure MAB; WSD does not apply to QD, so use Argocham. Mantle (MAB+12).
    sets.midcast.CorsairShot = {
        ammo=gear.QDbullet,
        head="Jhakri Coronal +2",       -- MAB+41
        body="Jhakri Robe +2",          -- MAB+43
        hands="Jhakri Cuffs +2",        -- MAB+40
        legs="Jhakri Slops +2",         -- MAB+42
        feet="Jhakri Pigaches +2",      -- MAB+39
        neck="Sanctity Necklace",       -- MAB+10 / MACC+10
        ear1="Friomisi Earring",        -- MAB+10
        ear2="Sortiarius Earring",      -- MAB+6
        ring1="Moon Ring",              -- MAB+7
        ring2="Shiva Ring +1",          -- MAB+3 / INT+9
        back="Argocham. Mantle",        -- MAB+12
        waist="Aswang Sash",            -- MAB+3
        }

    sets.midcast.CorsairShot.STP = {
        ammo=gear.QDbullet,
        head="Meghanada Visor +2",
        body="Ayanmo Corazza +2",
        hands=gear.Adhemar_B_hands,     -- Store TP+7
        legs="Meg. Chausses +2",
        feet="Meg. Jam. +2",
        neck="Ocachi Gorget",           -- Store TP+5
        ear1="Mache Earring +1",
        ear2="Mache Earring +1",
        ring1="Chirich Ring",           -- Store TP+5
        ring2="Epona's Ring",             -- Store TP+5
        back=gear.COR_RA_Cape,
        waist="Windbuffet Belt +1",
        }

    sets.midcast.CorsairShot['Light Shot'] = {
        ammo=gear.RAccbullet,
        head="Meghanada Visor +2",      -- high MACC/Acc
        body="Ayanmo Corazza +2",
        hands=gear.Adhemar_B_hands,
        legs="Meg. Chausses +2",
        feet="Meg. Jam. +2",
        neck="Sanctity Necklace",       -- MACC+10
        ear1="Mache Earring +1",
        ear2="Sortiarius Earring",
        ring1="Ayanmo Ring",
        ring2="Chirich Ring",
        back=gear.COR_RA_Cape,
        waist="Windbuffet Belt +1",
        }
    sets.midcast.CorsairShot['Dark Shot'] = sets.midcast.CorsairShot['Light Shot']
    sets.midcast.CorsairShot.Enhance = {body="Ayanmo Corazza +2", feet="Meg. Jam. +2"}  -- no QD-enhance body owned

    -- Ranged (midcast) TP gear
    sets.midcast.RA = {
        ammo=gear.RAbullet,
        head="Meghanada Visor +2",      -- Rng.Acc+48 / Rng.Atk+44
        body=gear.Adhemar_B_body,       -- Rng.Acc+35
        hands=gear.Adhemar_B_hands,     -- Rng.Acc+32 / Store TP+7
        legs="Meg. Chausses +2",        -- Rng.Acc+49
        feet="Meg. Jam. +2",            -- Rng.Acc+46 / Snapshot+10
        neck="Ocachi Gorget",           -- Rng.Atk+25 / Store TP+5
        ear1="Mache Earring +1",
        ear2="Mache Earring +1",
        ring1="Chirich Ring",           -- Store TP+5
        ring2="Epona's Ring",             -- Store TP+5
        back=gear.COR_RA_Cape,
        waist="Windbuffet Belt +1",     -- TA+2 / QA+2
        }

    sets.midcast.RA.Acc = set_combine(sets.midcast.RA, {
        ammo=gear.RAccbullet,
        head="Aya. Zucchetto +2",
        body="Ayanmo Corazza +2",
        legs="Aya. Cosciales +2",
        ring2="Ayanmo Ring",
        })

    sets.midcast.RA.HighAcc = set_combine(sets.midcast.RA.Acc, {
        head="Shned. Chapeau +1",
        body="Shned. Tabard +1",
        hands="Shned. Gloves +1",
        legs="Shned. Tights +1",
        feet="Shned. Boots +1",
        neck="Peacock Amulet",          -- Acc+10 / Rng.Acc+10
        ring1="Ayanmo Ring",
        })

    sets.midcast.RA.Critical = set_combine(sets.midcast.RA, {
        head="Mummu Bonnet +2",
        body="Mummu Jacket +2",
        hands="Mummu Wrists +2",
        legs="Mummu Kecks +2",
        feet="Mummu Gamash. +2",
        ring1="Mummu Ring",
        ring2="Epona's Ring",
        waist="Windbuffet Belt +1",
        })

    sets.midcast.RA.STP = set_combine(sets.midcast.RA, {
        neck="Ocachi Gorget",
        ring1="Chirich Ring",
        ring2="Epona's Ring",
        })

    sets.TripleShot = {
        head="Meghanada Visor +2",
        body=gear.Adhemar_B_body,
        hands=gear.Adhemar_B_hands,
        legs="Meg. Chausses +2",
        feet="Meg. Jam. +2",
        back="Camulus's Mantle",        -- Triple Shot+5
        }

    sets.TripleShotCritical = {
        head="Mummu Bonnet +2",
        body="Mummu Jacket +2",
        hands="Mummu Wrists +2",
        legs="Mummu Kecks +2",
        feet="Mummu Gamash. +2",
        waist="Windbuffet Belt +1",
        }

    sets.TrueShot = {}  -- Nisroch Jerkin / Osh. Trousers +1 not owned


    ------------------------------------------------------------------------------------------------
    ----------------------------------------- Idle Sets --------------------------------------------
    ------------------------------------------------------------------------------------------------

    sets.resting = {}

    sets.idle = {
        head="Meghanada Visor +2",
        body="Meg. Cuirie +2",          -- set Regen
        hands="Meg. Gloves +2",
        legs="Meg. Chausses +2",
        feet="Herald's Gaiters",        -- Movement speed +12%
        neck="Sanctity Necklace",
        waist="Windbuffet Belt +1",
        ear1="Mache Earring +1",
        ear2="Mache Earring +1",
        ring1="Chirich Ring",           -- Regen+1
        ring2="Shneddick Ring",          -- Movement speed +18% (caps at +25% w/ Herald's Gaiters)
        back=gear.COR_TP_Cape,
        }

    sets.idle.DT = set_combine(sets.idle, {
        head="Aya. Zucchetto +2",       -- Damage taken-3
        body="Ayanmo Corazza +2",       -- Damage taken-6
        hands="Aya. Manopolas +2",      -- Damage taken-3
        legs="Aya. Cosciales +2",       -- Damage taken-5
        feet="Aya. Gambieras +2",       -- Damage taken-3
        neck="Sanctity Necklace",
        ring1="Murky Ring",             -- Damage taken-10
        ring2="Ayanmo Ring",            -- Damage taken-3
        back=gear.COR_WS2_Cape,         -- Phys. dmg. taken-10
        waist="Flume Belt",             -- Physical Damage taken-4
        })

    sets.idle.Refresh = set_combine(sets.idle, {
        body="Jhakri Robe +2",          -- Refresh+4
        head="Meghanada Visor +2",
        legs="Aya. Cosciales +2",
        ring1="Chirich Ring",
        ring2="Epona's Ring",
        })

    sets.idle.Town = set_combine(sets.idle, {
        head="Meghanada Visor +2",
        body=gear.Adhemar_B_body,
        hands=gear.Adhemar_B_hands,
        legs="Meg. Chausses +2",
        feet="Herald's Gaiters",        -- Movement speed +12% in town
        neck="Ocachi Gorget",
        ear1="Mache Earring +1",
        ear2="Mache Earring +1",
        waist="Windbuffet Belt +1",
        })


    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Defense Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    sets.defense.PDT = sets.idle.DT

    sets.defense.MDT = {
        head="Aya. Zucchetto +2",
        body="Ayanmo Corazza +2",
        hands="Aya. Manopolas +2",
        legs="Aya. Cosciales +2",
        feet="Aya. Gambieras +2",
        neck="Sanctity Necklace",
        ear1="Mache Earring +1",
        ear2="Sortiarius Earring",
        ring1="Murky Ring",             -- Damage taken-10
        ring2="Ayanmo Ring",            -- Damage taken-3
        back=gear.COR_WS2_Cape,         -- Phys. dmg. taken-10
        waist="Flume Belt",
        }

    sets.Kiting = {feet="Herald's Gaiters"}  -- Movement speed +12% (Carmine Cuisses not owned)


    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Engaged Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    sets.engaged = {
        ammo=gear.RAbullet,
        head="Meghanada Visor +2",      -- Acc+48 Atk+44
        body=gear.Adhemar_B_body,       -- TA+4 / DW+6 / Acc+35
        hands=gear.Adhemar_B_hands,     -- TA+4 / Store TP+7 / Acc+32
        legs="Meg. Chausses +2",        -- TA+5 / Acc+49
        feet="Meg. Jam. +2",            -- Snapshot+10 / Acc+46
        neck="Sanctity Necklace",       -- Acc+10 Atk+10
        ear1="Mache Earring +1",        -- Acc+10 DEX+8
        ear2="Mache Earring +1",
        ring1="Epona's Ring",             -- Store TP+5
        ring2="Epona's Ring",           -- DA+3 / TA+3
        back=gear.COR_TP_Cape,          -- Acc+20 Atk+20
        waist="Windbuffet Belt +1",     -- TA+2 / QA+2
        }

    sets.engaged.LowAcc = set_combine(sets.engaged, {
        head="Mummu Bonnet +2",
        ring1="Chirich Ring",
        })

    sets.engaged.MidAcc = set_combine(sets.engaged.LowAcc, {
        head="Aya. Zucchetto +2",
        body="Ayanmo Corazza +2",
        legs="Aya. Cosciales +2",
        ear2="Mache Earring +1",
        ring1="Ayanmo Ring",
        ring2="Chirich Ring",
        })

    sets.engaged.HighAcc = set_combine(sets.engaged.MidAcc, {
        head="Shned. Chapeau +1",
        body="Shned. Tabard +1",
        hands="Shned. Gloves +1",
        legs="Shned. Tights +1",
        feet="Shned. Boots +1",
        neck="Peacock Amulet",
        ring1="Ayanmo Ring",
        ring2="Ayanmo Ring",
        })

    sets.engaged.STP = set_combine(sets.engaged, {
        head="Meghanada Visor +2",
        neck="Ocachi Gorget",
        ring1="Chirich Ring"
        })

    -- Dual Wield (Naegling + Rostam). DW from Adhemar body (+6) and, when more DW is
    -- needed (lower magic haste tiers), Taeon Boots (+4).
    sets.engaged.DW = {
        ammo=gear.RAbullet,
        head="Meghanada Visor +2",
        body=gear.Adhemar_B_body,       -- Dual Wield+6
        hands=gear.Adhemar_B_hands,
        legs="Meg. Chausses +2",
        feet="Meg. Jam. +2",
        neck="Sanctity Necklace",
        ear1="Mache Earring +1",
        ear2="Mache Earring +1",
        ring1="Epona's Ring",
        ring2="Epona's Ring",
        back=gear.COR_TP_Cape,
        waist="Windbuffet Belt +1",
        }

    sets.engaged.DW.LowAcc = set_combine(sets.engaged.DW, {
        head="Mummu Bonnet +2",
        ring1="Chirich Ring",
        })
    sets.engaged.DW.MidAcc = set_combine(sets.engaged.DW.LowAcc, {
        head="Aya. Zucchetto +2",
        body="Ayanmo Corazza +2",
        legs="Aya. Cosciales +2",
        ring1="Ayanmo Ring",
        ring2="Chirich Ring",
        })
    sets.engaged.DW.HighAcc = set_combine(sets.engaged.DW.MidAcc, {
        head="Shned. Chapeau +1",
        body="Shned. Tabard +1",
        hands="Shned. Gloves +1",
        legs="Shned. Tights +1",
        feet="Shned. Boots +1",
        neck="Peacock Amulet",
        ring1="Ayanmo Ring",
        ring2="Ayanmo Ring",
        })
    sets.engaged.DW.STP = set_combine(sets.engaged.DW, {
        neck="Ocachi Gorget",
        ring1="Chirich Ring",
        ring2="Epona's Ring",
        })

    -- 15% Magic Haste (more DW needed): add Taeon Boots (DW+4)
    sets.engaged.DW.LowHaste = set_combine(sets.engaged.DW, {feet=gear.Taeon_DW_feet})
    sets.engaged.DW.LowAcc.LowHaste = set_combine(sets.engaged.DW.LowAcc, {feet=gear.Taeon_DW_feet})
    sets.engaged.DW.MidAcc.LowHaste = set_combine(sets.engaged.DW.MidAcc, {feet=gear.Taeon_DW_feet})
    sets.engaged.DW.HighAcc.LowHaste = set_combine(sets.engaged.DW.HighAcc, {feet=gear.Taeon_DW_feet})
    sets.engaged.DW.STP.LowHaste = set_combine(sets.engaged.DW.STP, {feet=gear.Taeon_DW_feet})

    -- 30% Magic Haste: still use Taeon Boots for DW
    sets.engaged.DW.MidHaste = set_combine(sets.engaged.DW, {feet=gear.Taeon_DW_feet})
    sets.engaged.DW.LowAcc.MidHaste = set_combine(sets.engaged.DW.LowAcc, {feet=gear.Taeon_DW_feet})
    sets.engaged.DW.MidAcc.MidHaste = set_combine(sets.engaged.DW.MidAcc, {feet=gear.Taeon_DW_feet})
    sets.engaged.DW.HighAcc.MidHaste = set_combine(sets.engaged.DW.HighAcc, {feet=gear.Taeon_DW_feet})
    sets.engaged.DW.STP.MidHaste = set_combine(sets.engaged.DW.STP, {feet=gear.Taeon_DW_feet})

    -- 35% Magic Haste: borderline; keep DW feet
    sets.engaged.DW.HighHaste = set_combine(sets.engaged.DW, {feet=gear.Taeon_DW_feet})
    sets.engaged.DW.LowAcc.HighHaste = set_combine(sets.engaged.DW.LowAcc, {feet=gear.Taeon_DW_feet})
    sets.engaged.DW.MidAcc.HighHaste = set_combine(sets.engaged.DW.MidAcc, {feet=gear.Taeon_DW_feet})
    sets.engaged.DW.HighAcc.HighHaste = set_combine(sets.engaged.DW.HighAcc, {feet=gear.Taeon_DW_feet})
    sets.engaged.DW.STP.HighHaste = set_combine(sets.engaged.DW.STP, {feet=gear.Taeon_DW_feet})

    -- 45%+ Magic Haste (DW nearly capped from haste): drop DW feet, use Meghanada feet
    sets.engaged.DW.MaxHaste = set_combine(sets.engaged.DW, {feet="Meg. Jam. +2"})
    sets.engaged.DW.LowAcc.MaxHaste = set_combine(sets.engaged.DW.LowAcc, {feet="Meg. Jam. +2"})
    sets.engaged.DW.MidAcc.MaxHaste = set_combine(sets.engaged.DW.MidAcc, {feet="Meg. Jam. +2"})
    sets.engaged.DW.HighAcc.MaxHaste = set_combine(sets.engaged.DW.HighAcc, {feet="Meg. Jam. +2"})
    sets.engaged.DW.STP.MaxHaste = set_combine(sets.engaged.DW.STP, {feet="Meg. Jam. +2"})

    sets.engaged.DW.MaxHastePlus = set_combine(sets.engaged.DW.MaxHaste, {back=gear.COR_DW_Cape})
    sets.engaged.DW.LowAcc.MaxHastePlus = set_combine(sets.engaged.DW.LowAcc.MaxHaste, {back=gear.COR_DW_Cape})
    sets.engaged.DW.MidAcc.MaxHastePlus = set_combine(sets.engaged.DW.MidAcc.MaxHaste, {back=gear.COR_DW_Cape})
    sets.engaged.DW.HighAcc.MaxHastePlus = set_combine(sets.engaged.DW.HighAcc.MaxHaste, {back=gear.COR_DW_Cape})
    sets.engaged.DW.STP.MaxHastePlus = set_combine(sets.engaged.DW.STP.MaxHaste, {back=gear.COR_DW_Cape})


    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Hybrid Sets -------------------------------------------
    ------------------------------------------------------------------------------------------------

    sets.engaged.Hybrid = {
        head="Aya. Zucchetto +2",       -- Damage taken-3
        body="Ayanmo Corazza +2",       -- Damage taken-6
        hands="Aya. Manopolas +2",      -- Damage taken-3
        legs="Aya. Cosciales +2",       -- Damage taken-5
        feet="Aya. Gambieras +2",       -- Damage taken-3
        }

    sets.engaged.DT = set_combine(sets.engaged, sets.engaged.Hybrid)
    sets.engaged.LowAcc.DT = set_combine(sets.engaged.LowAcc, sets.engaged.Hybrid)
    sets.engaged.MidAcc.DT = set_combine(sets.engaged.MidAcc, sets.engaged.Hybrid)
    sets.engaged.HighAcc.DT = set_combine(sets.engaged.HighAcc, sets.engaged.Hybrid)
    sets.engaged.STP.DT = set_combine(sets.engaged.STP, sets.engaged.Hybrid)

    sets.engaged.DW.DT = set_combine(sets.engaged.DW, sets.engaged.Hybrid)
    sets.engaged.DW.LowAcc.DT = set_combine(sets.engaged.DW.LowAcc, sets.engaged.Hybrid)
    sets.engaged.DW.MidAcc.DT = set_combine(sets.engaged.DW.MidAcc, sets.engaged.Hybrid)
    sets.engaged.DW.HighAcc.DT = set_combine(sets.engaged.DW.HighAcc, sets.engaged.Hybrid)
    sets.engaged.DW.STP.DT = set_combine(sets.engaged.DW.STP, sets.engaged.Hybrid)

    sets.engaged.DW.DT.LowHaste = set_combine(sets.engaged.DW.LowHaste, sets.engaged.Hybrid)
    sets.engaged.DW.LowAcc.DT.LowHaste = set_combine(sets.engaged.DW.LowAcc.LowHaste, sets.engaged.Hybrid)
    sets.engaged.DW.MidAcc.DT.LowHaste = set_combine(sets.engaged.DW.MidAcc.LowHaste, sets.engaged.Hybrid)
    sets.engaged.DW.HighAcc.DT.LowHaste = set_combine(sets.engaged.DW.HighAcc.LowHaste, sets.engaged.Hybrid)
    sets.engaged.DW.STP.DT.LowHaste = set_combine(sets.engaged.DW.STP.LowHaste, sets.engaged.Hybrid)

    sets.engaged.DW.DT.MidHaste = set_combine(sets.engaged.DW.MidHaste, sets.engaged.Hybrid)
    sets.engaged.DW.LowAcc.DT.MidHaste = set_combine(sets.engaged.DW.LowAcc.MidHaste, sets.engaged.Hybrid)
    sets.engaged.DW.MidAcc.DT.MidHaste = set_combine(sets.engaged.DW.MidAcc.MidHaste, sets.engaged.Hybrid)
    sets.engaged.DW.HighAcc.DT.MidHaste = set_combine(sets.engaged.DW.HighAcc.MidHaste, sets.engaged.Hybrid)
    sets.engaged.DW.STP.DT.MidHaste = set_combine(sets.engaged.DW.STP.MidHaste, sets.engaged.Hybrid)

    sets.engaged.DW.DT.HighHaste = set_combine(sets.engaged.DW.HighHaste, sets.engaged.Hybrid)
    sets.engaged.DW.LowAcc.DT.HighHaste = set_combine(sets.engaged.DW.LowAcc.HighHaste, sets.engaged.Hybrid)
    sets.engaged.DW.MidAcc.DT.HighHaste = set_combine(sets.engaged.DW.MidAcc.HighHaste, sets.engaged.Hybrid)
    sets.engaged.DW.HighAcc.DT.HighHaste = set_combine(sets.engaged.DW.HighAcc.HighHaste, sets.engaged.Hybrid)
    sets.engaged.DW.STP.DT.HighHaste = set_combine(sets.engaged.DW.STP.HighHaste, sets.engaged.Hybrid)

    sets.engaged.DW.DT.MaxHaste = set_combine(sets.engaged.DW.MaxHaste, sets.engaged.Hybrid)
    sets.engaged.DW.LowAcc.DT.MaxHaste = set_combine(sets.engaged.DW.LowAcc.MaxHaste, sets.engaged.Hybrid)
    sets.engaged.DW.MidAcc.DT.MaxHaste = set_combine(sets.engaged.DW.MidAcc.MaxHaste, sets.engaged.Hybrid)
    sets.engaged.DW.HighAcc.DT.MaxHaste = set_combine(sets.engaged.DW.HighAcc.MaxHaste, sets.engaged.Hybrid)
    sets.engaged.DW.STP.DT.MaxHaste = set_combine(sets.engaged.DW.STP.MaxHaste, sets.engaged.Hybrid)

    sets.engaged.DW.DT.MaxHastePlus = set_combine(sets.engaged.DW.MaxHastePlus, sets.engaged.Hybrid)
    sets.engaged.DW.LowAcc.DT.MaxHastePlus = set_combine(sets.engaged.DW.LowAcc.MaxHastePlus, sets.engaged.Hybrid)
    sets.engaged.DW.MidAcc.DT.MaxHastePlus = set_combine(sets.engaged.DW.MidAcc.MaxHastePlus, sets.engaged.Hybrid)
    sets.engaged.DW.HighAcc.DT.MaxHastePlus = set_combine(sets.engaged.DW.HighAcc.MaxHastePlus, sets.engaged.Hybrid)
    sets.engaged.DW.STP.DT.MaxHastePlus = set_combine(sets.engaged.DW.STP.MaxHastePlus, sets.engaged.Hybrid)


    ------------------------------------------------------------------------------------------------
    ---------------------------------------- Special Sets ------------------------------------------
    ------------------------------------------------------------------------------------------------

    sets.buff.Doom = {
        ammo="Staunch Tathlum",         -- Resistance to all status ailments +10
        neck="Sanctity Necklace",
        ring1="Murky Ring",
        ring2="Ayanmo Ring",
        waist="Flume Belt",
        }
    sets.FullTP = {ear1="Crematio Earring"}  -- Crematio not owned; harmless no-op when missing
    sets.Obi = {waist="Hachirin-no-Obi"}     -- not owned; obi logic becomes a no-op
    -- sets.CP = {back="Mecisto. Mantle"}
    --sets.Reive = {neck="Ygnas's Resolve +1"}

    sets.TreasureHunter = {ammo="Per. Lucky Egg"}  -- TH+1 (Volte/Chaac/Herc TH not owned)

    -- Weapon sets. Only Rostam (sword), Naegling (sword), Crepuscular Knife (dagger),
    -- and Compensator (gun) are owned. No Death Penalty/Armageddon/Fomalhaut/Ataktos/Tauret.
    sets.Naegling = {main="Naegling", sub="Rostam"}
    sets.Naegling.Acc = {main="Naegling", sub="Rostam"}
    sets.Dagger = {main="Crepuscular Knife", sub="Rostam"}
    sets.Dagger.Acc = {main="Crepuscular Knife", sub="Rostam"}

    sets.DefaultShield = {}  -- keep Rostam offhand; do not override with a shield

end


-------------------------------------------------------------------------------------------------------------------
-- Job-specific hooks for standard casting events.
-------------------------------------------------------------------------------------------------------------------

-- Set eventArgs.handled to true if we don't want any automatic gear equipping to be done.
-- Set eventArgs.useMidcastGear to true if we want midcast gear equipped on precast.
function job_precast(spell, action, spellMap, eventArgs)
    -- Check that proper ammo is available if we're using ranged attacks or similar.
    if spell.action_type == 'Ranged Attack' or spell.type == 'WeaponSkill' or spell.type == 'CorsairShot' then
        do_bullet_checks(spell, spellMap, eventArgs)
    end

    if spell.english == 'Fold' and buffactive['Bust'] == 2 then
        if sets.precast.FoldDoubleBust then
            equip(sets.precast.FoldDoubleBust)
            eventArgs.handled = true
        end
    end
    if spellMap == 'Utsusemi' then
        if buffactive['Copy Image (3)'] or buffactive['Copy Image (4+)'] then
            cancel_spell()
            add_to_chat(123, '**!! '..spell.english..' Canceled: [3+ IMAGES] !!**')
            eventArgs.handled = true
            return
        elseif buffactive['Copy Image'] or buffactive['Copy Image (2)'] then
            send_command('cancel 66; cancel 444; cancel Copy Image; cancel Copy Image (2)')
        end
    end
end

function job_post_precast(spell, action, spellMap, eventArgs)
    if (spell.type == 'CorsairRoll' or spell.english == "Double-Up") then
        -- Equip Rostam for its Phantom Roll bonus. Placement depends on whether the
        -- sub job grants Dual Wield (only /NIN and /DNC can offhand a weapon).
        if dw_subjobs[player.sub_job] then
            if player.equipment.sub ~= "Rostam" then
                equip(sets.precast.CorsairRoll.Duration)       -- {sub="Rostam"}
            end
        else
            if player.equipment.main ~= "Rostam" then
                equip(sets.precast.CorsairRoll.DurationSolo)   -- {main="Rostam"}
            end
        end
        if state.LuzafRing.value then
            equip(sets.precast.LuzafRing)
        end
    end
    if spell.action_type == 'Ranged Attack' then
        special_ammo_check()
        if flurry == 2 then
            equip(sets.precast.RA.Flurry2)
        elseif flurry == 1 then
            equip(sets.precast.RA.Flurry1)
        end
    elseif spell.type == 'WeaponSkill' then
        if spell.skill == 'Marksmanship' then
            special_ammo_check()
        end
        -- Replace TP-bonus gear if not needed.
        if spell.english == 'Leaden Salute' or spell.english == 'Aeolian Edge' and player.tp > 2900 then
            equip(sets.FullTP)
        end
        if elemental_ws:contains(spell.name) then
            -- Matching double weather (w/o day conflict).
            if spell.element == world.weather_element and (get_weather_intensity() == 2 and spell.element ~= elements.weak_to[world.day_element]) then
                equip({waist="Hachirin-no-Obi"})
            -- Target distance under 1.7 yalms.
            elseif spell.target.distance < (1.7 + spell.target.model_size) then
                equip({waist="Orpheus's Sash"})
            -- Matching day and weather.
            elseif spell.element == world.day_element and spell.element == world.weather_element then
                equip({waist="Hachirin-no-Obi"})
            -- Target distance under 8 yalms.
            elseif spell.target.distance < (8 + spell.target.model_size) then
                equip({waist="Orpheus's Sash"})
            -- Match day or weather.
            elseif spell.element == world.day_element or spell.element == world.weather_element then
                equip({waist="Hachirin-no-Obi"})
            end
        end
    end
end

function job_post_midcast(spell, action, spellMap, eventArgs)
    if spell.type == 'CorsairShot' then
        if (spell.english ~= 'Light Shot' and spell.english ~= 'Dark Shot') then
            -- Matching double weather (w/o day conflict).
            if spell.element == world.weather_element and (get_weather_intensity() == 2 and spell.element ~= elements.weak_to[world.day_element]) then
                equip({waist="Hachirin-no-Obi"})
            -- Target distance under 1.7 yalms.
            elseif spell.target.distance < (1.7 + spell.target.model_size) then
                equip({waist="Orpheus's Sash"})
            -- Matching day and weather.
            elseif spell.element == world.day_element and spell.element == world.weather_element then
                equip({waist="Hachirin-no-Obi"})
            -- Target distance under 8 yalms.
            elseif spell.target.distance < (8 + spell.target.model_size) then
                equip({waist="Orpheus's Sash"})
            -- Match day or weather.
            elseif spell.element == world.day_element or spell.element == world.weather_element then
                equip({waist="Hachirin-no-Obi"})
            end
            if state.QDMode.value == 'Enhance' then
                equip(sets.midcast.CorsairShot.Enhance)
            elseif state.QDMode.value == 'TH' then
                equip(sets.midcast.CorsairShot)
                equip(sets.TreasureHunter)
            elseif state.QDMode.value == 'STP' then
                equip(sets.midcast.CorsairShot.STP)
            end
        end
    elseif spell.action_type == 'Ranged Attack' then
        if buffactive['Triple Shot'] then
            equip(sets.TripleShot)
            if buffactive['Aftermath: Lv.3'] and player.equipment.ranged == "Armageddon" then
                equip(sets.TripleShotCritical)
                if (spell.target.distance < (7 + spell.target.model_size)) and (spell.target.distance > (5 + spell.target.model_size)) then
                    equip(sets.TrueShot)
                end
            end
        elseif buffactive['Aftermath: Lv.3'] and player.equipment.ranged == "Armageddon" then
            equip(sets.midcast.RA.Critical)
            if (spell.target.distance < (7 + spell.target.model_size)) and (spell.target.distance > (5 + spell.target.model_size)) then
                equip(sets.TrueShot)
            end
        end
    end
end

-- Set eventArgs.handled to true if we don't want any automatic gear equipping to be done.
function job_aftercast(spell, action, spellMap, eventArgs)
    if (spell.type == 'CorsairRoll' or spell.english == "Double-Up") and not spell.interrupted then
        display_roll_info(spell)
    end
    if spell.english == "Light Shot" then
        send_command('@timers c "Light Shot ['..spell.target.name..']" 60 down abilities/00195.png')
    end
    if player.status ~= 'Engaged' and state.WeaponLock.value == false then
        check_weaponset()
    end
end

function job_buff_change(buff,gain)
-- If we gain or lose any flurry buffs, adjust gear.
    if S{'flurry'}:contains(buff:lower()) then
        if not gain then
            flurry = nil
            --add_to_chat(122, "Flurry status cleared.")
        end
        if not midaction() then
            handle_equipping_gear(player.status)
        end
    end

--    if buffactive['Reive Mark'] then
--        if gain then
--            equip(sets.Reive)
--            disable('neck')
--        else
--            enable('neck')
--        end
--    end

    if buff == "doom" then
        if gain then
            equip(sets.buff.Doom)
            --send_command('@input /p Doomed.')
            disable('ring1','ring2','waist')
        else
            enable('ring1','ring2','waist')
            handle_equipping_gear(player.status)
        end
    end

end

-- Handle notifications of general user state change.
function job_state_change(stateField, newValue, oldValue)
    if state.WeaponLock.value == true then
        disable('ranged')
    else
        enable('ranged')
    end

    check_weaponset()
end

-------------------------------------------------------------------------------------------------------------------
-- User code that supplements standard library decisions.
-------------------------------------------------------------------------------------------------------------------

-- Called by the 'update' self-command, for common needs.
-- Set eventArgs.handled to true if we don't want automatic equipping of gear.
function job_handle_equipping_gear(playerStatus, eventArgs)
    check_gear()
    update_combat_form()
    determine_haste_group()
    check_moving()
end

function job_update(cmdParams, eventArgs)
    handle_equipping_gear(player.status)
end

function update_combat_form()
    -- Dual Wield capability comes from the sub job (/NIN or /DNC), not from gear.
    if dw_subjobs[player.sub_job] then
        state.CombatForm:set('DW')
    else
        state.CombatForm:reset()
    end
end

-- Modify the default melee set after it was constructed.
function customize_melee_set(meleeSet)
    check_weaponset()

    return meleeSet
end

function get_custom_wsmode(spell, action, spellMap)
    local wsmode
    if spell.skill == 'Marksmanship' then
        if state.RangedMode.value == 'Acc' or state.RangedMode.value == 'HighAcc' then
            wsmode = 'Acc'
        end
    else
        if state.OffenseMode.value == 'Acc' or state.OffenseMode.value == 'HighAcc' then
            wsmode = 'Acc'
        end
    end

    return wsmode
end

-- Modify the default idle set after it was constructed.
function customize_idle_set(idleSet)
    -- if state.CP.current == 'on' then
    --     equip(sets.CP)
    --     disable('back')
    -- else
    --     enable('back')
    -- end
    if state.Auto_Kite.value == true then
       idleSet = set_combine(idleSet, sets.Kiting)
    end

    return idleSet
end

-- Handle auto-targetting based on local setup.
function job_auto_change_target(spell, action, spellMap, eventArgs)
    if spell.type == 'CorsairShot' then
        if state.IgnoreTargetting.value == true then
            state.IgnoreTargetting:reset()
            eventArgs.handled = true
        end

        eventArgs.SelectNPCTargets = state.SelectqdTarget.value
    end
end

-- Set eventArgs.handled to true if we don't want the automatic display to be run.
function display_current_job_state(eventArgs)
    local cf_msg = ''
    if state.CombatForm.has_value then
        cf_msg = ' (' ..state.CombatForm.value.. ')'
    end

    local m_msg = state.OffenseMode.value
    if state.HybridMode.value ~= 'Normal' then
        m_msg = m_msg .. '/' ..state.HybridMode.value
    end

    local ws_msg = state.WeaponskillMode.value

    local qd_msg = '(' ..string.sub(state.QDMode.value,1,1).. ')'

    local e_msg = state.Mainqd.current
    if state.UseAltqd.value == true then
        e_msg = e_msg .. '/'..state.Altqd.current
    end

    local d_msg = 'None'
    if state.DefenseMode.value ~= 'None' then
        d_msg = state.DefenseMode.value .. state[state.DefenseMode.value .. 'DefenseMode'].value
    end

    local i_msg = state.IdleMode.value

    local msg = ''
    if state.Kiting.value then
        msg = msg .. ' Kiting: On |'
    end

    add_to_chat(002, '| ' ..string.char(31,210).. 'Melee' ..cf_msg.. ': ' ..string.char(31,001)..m_msg.. string.char(31,002)..  ' |'
        ..string.char(31,207).. ' WS: ' ..string.char(31,001)..ws_msg.. string.char(31,002)..  ' |'
        ..string.char(31,060).. ' QD' ..qd_msg.. ': '  ..string.char(31,001)..e_msg.. string.char(31,002)..  ' |'
        ..string.char(31,004).. ' Defense: ' ..string.char(31,001)..d_msg.. string.char(31,002)..  ' |'
        ..string.char(31,008).. ' Idle: ' ..string.char(31,001)..i_msg.. string.char(31,002)..  ' |'
        ..string.char(31,002)..msg)

    eventArgs.handled = true
end

-------------------------------------------------------------------------------------------------------------------
-- Utility functions specific to this job.
-------------------------------------------------------------------------------------------------------------------

--Read incoming packet to differentiate between Haste/Flurry I and II
windower.register_event('action',
    function(act)
        --check if you are a target of spell
        local actionTargets = act.targets
        playerId = windower.ffxi.get_player().id
        isTarget = false
        for _, target in ipairs(actionTargets) do
            if playerId == target.id then
                isTarget = true
            end
        end
        if isTarget == true then
            if act.category == 4 then
                local param = act.param
                if param == 845 and flurry ~= 2 then
                    --add_to_chat(122, 'Flurry Status: Flurry I')
                    flurry = 1
                elseif param == 846 then
                    --add_to_chat(122, 'Flurry Status: Flurry II')
                    flurry = 2
              end
            end
        end
    end)

function determine_haste_group()
    classes.CustomMeleeGroups:clear()
    if DW == true then
        if DW_needed <= 11 then
            classes.CustomMeleeGroups:append('MaxHaste')
        elseif DW_needed > 11 and DW_needed <= 21 then
            classes.CustomMeleeGroups:append('MaxHastePlus')
        elseif DW_needed > 21 and DW_needed <= 27 then
            classes.CustomMeleeGroups:append('HighHaste')
        elseif DW_needed > 27 and DW_needed <= 31 then
            classes.CustomMeleeGroups:append('MidHaste')
        elseif DW_needed > 31 and DW_needed <= 42 then
            classes.CustomMeleeGroups:append('LowHaste')
        elseif DW_needed > 42 then
            classes.CustomMeleeGroups:append('')
        end
    end
end

function job_self_command(cmdParams, eventArgs)
    if cmdParams[1] == 'qd' then
        if cmdParams[2] == 't' then
            state.IgnoreTargetting:set()
        end

        local doqd = ''
        if state.UseAltqd.value == true then
            doqd = state[state.Currentqd.current..'qd'].current
            state.Currentqd:cycle()
        else
            doqd = state.Mainqd.current
        end

        send_command('@input /ja "'..doqd..'" <t>')
    end

    gearinfo(cmdParams, eventArgs)
end

function gearinfo(cmdParams, eventArgs)
    if cmdParams[1] == 'gearinfo' then
        if type(tonumber(cmdParams[2])) == 'number' then
            if tonumber(cmdParams[2]) ~= DW_needed then
            DW_needed = tonumber(cmdParams[2])
            DW = true
            end
        elseif type(cmdParams[2]) == 'string' then
            if cmdParams[2] == 'false' then
                DW_needed = 0
                DW = false
            end
        end
        if type(tonumber(cmdParams[3])) == 'number' then
            if tonumber(cmdParams[3]) ~= Haste then
                Haste = tonumber(cmdParams[3])
            end
        end
        if type(cmdParams[4]) == 'string' then
            if cmdParams[4] == 'true' then
                moving = true
            elseif cmdParams[4] == 'false' then
                moving = false
            end
        end
        if not midaction() then
            job_update()
        end
    end
end

function define_roll_values()
    rolls = {
        ["Corsair's Roll"] =    {lucky=5, unlucky=9, bonus="Experience Points"},
        ["Ninja Roll"] =        {lucky=4, unlucky=8, bonus="Evasion"},
        ["Hunter's Roll"] =     {lucky=4, unlucky=8, bonus="Accuracy"},
        ["Chaos Roll"] =        {lucky=4, unlucky=8, bonus="Attack"},
        ["Magus's Roll"] =      {lucky=2, unlucky=6, bonus="Magic Defense"},
        ["Healer's Roll"] =     {lucky=3, unlucky=7, bonus="Cure Potency Received"},
        ["Drachen Roll"] =      {lucky=4, unlucky=8, bonus="Pet Magic Accuracy/Attack"},
        ["Choral Roll"] =       {lucky=2, unlucky=6, bonus="Spell Interruption Rate"},
        ["Monk's Roll"] =       {lucky=3, unlucky=7, bonus="Subtle Blow"},
        ["Beast Roll"] =        {lucky=4, unlucky=8, bonus="Pet Attack"},
        ["Samurai Roll"] =      {lucky=2, unlucky=6, bonus="Store TP"},
        ["Evoker's Roll"] =     {lucky=5, unlucky=9, bonus="Refresh"},
        ["Rogue's Roll"] =      {lucky=5, unlucky=9, bonus="Critical Hit Rate"},
        ["Warlock's Roll"] =    {lucky=4, unlucky=8, bonus="Magic Accuracy"},
        ["Fighter's Roll"] =    {lucky=5, unlucky=9, bonus="Double Attack Rate"},
        ["Puppet Roll"] =       {lucky=3, unlucky=7, bonus="Pet Magic Attack/Accuracy"},
        ["Gallant's Roll"] =    {lucky=3, unlucky=7, bonus="Defense"},
        ["Wizard's Roll"] =     {lucky=5, unlucky=9, bonus="Magic Attack"},
        ["Dancer's Roll"] =     {lucky=3, unlucky=7, bonus="Regen"},
        ["Scholar's Roll"] =    {lucky=2, unlucky=6, bonus="Conserve MP"},
        ["Naturalist's Roll"] = {lucky=3, unlucky=7, bonus="Enh. Magic Duration"},
        ["Runeist's Roll"] =    {lucky=4, unlucky=8, bonus="Magic Evasion"},
        ["Bolter's Roll"] =     {lucky=3, unlucky=9, bonus="Movement Speed"},
        ["Caster's Roll"] =     {lucky=2, unlucky=7, bonus="Fast Cast"},
        ["Courser's Roll"] =    {lucky=3, unlucky=9, bonus="Snapshot"},
        ["Blitzer's Roll"] =    {lucky=4, unlucky=9, bonus="Attack Delay"},
        ["Tactician's Roll"] =  {lucky=5, unlucky=8, bonus="Regain"},
        ["Allies' Roll"] =      {lucky=3, unlucky=10, bonus="Skillchain Damage"},
        ["Miser's Roll"] =      {lucky=5, unlucky=7, bonus="Save TP"},
        ["Companion's Roll"] =  {lucky=2, unlucky=10, bonus="Pet Regain and Regen"},
        ["Avenger's Roll"] =    {lucky=4, unlucky=8, bonus="Counter Rate"},
    }
end

function display_roll_info(spell)
    rollinfo = rolls[spell.english]
    local rollsize = (state.LuzafRing.value and string.char(129,157)) or ''

    if rollinfo then
        add_to_chat(001, string.char(129,115).. '  ' ..string.char(31,210)..spell.english..string.char(31,001)..
            ' : '..rollinfo.bonus.. ' ' ..string.char(129,116).. ' ' ..string.char(129,195)..
            '  Lucky: ' ..string.char(31,204).. tostring(rollinfo.lucky)..string.char(31,001).. ' /' ..
            ' Unlucky: ' ..string.char(31,167).. tostring(rollinfo.unlucky)..string.char(31,002)..
            '  ' ..rollsize)
    end
end


-- Determine whether we have sufficient ammo for the action being attempted.
function do_bullet_checks(spell, spellMap, eventArgs)
    local bullet_name
    local bullet_min_count = 1

    if spell.type == 'WeaponSkill' then
        if spell.skill == "Marksmanship" then
            if spell.english == 'Wildfire' or spell.english == 'Leaden Salute' then
                -- magical weaponskills
                bullet_name = gear.MAbullet
            else
                -- physical weaponskills
                bullet_name = gear.WSbullet
            end
        else
            -- Ignore non-ranged weaponskills
            return
        end
    elseif spell.type == 'CorsairShot' then
        bullet_name = gear.QDbullet
    elseif spell.action_type == 'Ranged Attack' then
        bullet_name = gear.RAbullet
        if buffactive['Triple Shot'] then
            bullet_min_count = 3
        end
    end

    -- Search inventory and all wardrobe bags for the ammo (bullets may live in any wardrobe).
    local available_bullets
    for _, bag in ipairs({'inventory','wardrobe','wardrobe2','wardrobe3','wardrobe4','wardrobe5','wardrobe6','wardrobe7','wardrobe8'}) do
        if player[bag] and player[bag][bullet_name] then
            available_bullets = player[bag][bullet_name]
            break
        end
    end

    -- If no ammo is available, give appropriate warning and end.
    if not available_bullets then
        if spell.type == 'CorsairShot' and player.equipment.ammo ~= 'empty' then
            add_to_chat(104, 'No Quick Draw ammo left.  Using what\'s currently equipped ('..player.equipment.ammo..').')
            return
        elseif spell.type == 'WeaponSkill' and player.equipment.ammo == gear.RAbullet then
            add_to_chat(104, 'No weaponskill ammo left.  Using what\'s currently equipped (standard ranged bullets: '..player.equipment.ammo..').')
            return
        else
            add_to_chat(104, 'No ammo ('..tostring(bullet_name)..') available for that action.')
            eventArgs.cancel = true
            return
        end
    end

    -- Don't allow shooting or weaponskilling with ammo reserved for quick draw.
    if spell.type ~= 'CorsairShot' and bullet_name == gear.QDbullet and available_bullets.count <= bullet_min_count then
        add_to_chat(104, 'No ammo will be left for Quick Draw.  Cancelling.')
        eventArgs.cancel = true
        return
    end

    -- Low ammo warning.
    if spell.type ~= 'CorsairShot' and state.warned.value == false
        and available_bullets.count > 1 and available_bullets.count <= options.ammo_warning_limit then
        local msg = '*****  LOW AMMO WARNING: '..bullet_name..' *****'
        --local border = string.repeat("*", #msg)
        local border = ""
        for i = 1, #msg do
            border = border .. "*"
        end

        add_to_chat(104, border)
        add_to_chat(104, msg)
        add_to_chat(104, border)

        state.warned:set()
    elseif available_bullets.count > options.ammo_warning_limit and state.warned then
        state.warned:reset()
    end
end

function special_ammo_check()
    -- Stop if Animikii/Hauksbok equipped
    if no_shoot_ammo:contains(player.equipment.ammo) then
        cancel_spell()
        add_to_chat(123, '** Action Canceled: [ '.. player.equipment.ammo .. ' equipped!! ] **')
        return
    end
end

-- Check for various actions that we've specified in user code as being used with TH gear.
-- This will only ever be called if TreasureMode is not 'None'.
-- Category and Param are as specified in the action event packet.
function th_action_check(category, param)
    if category == 2 or -- any ranged attack
        --category == 4 or -- any magic action
        (category == 3 and param == 30) or -- Aeolian Edge
        (category == 6 and info.default_ja_ids:contains(param)) or -- Provoke, Animated Flourish
        (category == 14 and info.default_u_ja_ids:contains(param)) -- Quick/Box/Stutter Step, Desperate/Violent Flourish
        then return true
    end
end

function check_moving()
    if state.DefenseMode.value == 'None'  and state.Kiting.value == false then
        if state.Auto_Kite.value == false and moving then
            state.Auto_Kite:set(true)
        elseif state.Auto_Kite.value == true and moving == false then
            state.Auto_Kite:set(false)
        end
    end
end

function check_gear()
    if no_swap_gear:contains(player.equipment.left_ring) then
        disable("ring1")
    else
        enable("ring1")
    end
    if no_swap_gear:contains(player.equipment.right_ring) then
        disable("ring2")
    else
        enable("ring2")
    end
    if no_swap_gear:contains(player.equipment.waist) then
        disable("waist")
    else
        enable("waist")
    end
end

function check_weaponset()
    local ws = sets[state.WeaponSet.current]
    if (state.OffenseMode.value == 'LowAcc' or state.OffenseMode.value == 'MidAcc' or state.OffenseMode.value == 'HighAcc') and ws.Acc then
        ws = ws.Acc
    end
    if dw_subjobs[player.sub_job] then
        -- Sub job grants Dual Wield: equip main + Rostam offhand + ranged.
        equip(ws)
    else
        -- No Dual Wield from sub job: single-wield the main weapon + ranged (no offhand).
        equip({main=ws.main, ranged=ws.ranged})
    end
end

windower.register_event('zone change',
    function()
        if no_swap_gear:contains(player.equipment.left_ring) then
            enable("ring1")
            equip(sets.idle)
        end
        if no_swap_gear:contains(player.equipment.right_ring) then
            enable("ring2")
            equip(sets.idle)
        end
        if no_swap_gear:contains(player.equipment.waist) then
            enable("waist")
            equip(sets.idle)
        end
    end
)

-- Select default macro book on initial load or subjob change.
function select_default_macro_book()
    if player.sub_job == 'DNC' then
        set_macro_page(1, 7)
    else
        set_macro_page(1, 7)
    end
end

function set_lockstyle()
    send_command('wait 2; input /lockstyleset ' .. lockstyleset)
end