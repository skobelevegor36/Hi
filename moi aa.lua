local M = {
    grp_builder = ui.create("Rage", "1. State Builder (9 States)"),
    grp_logic   = ui.create("Rage", "2. Sovereign v50.0 (God-Tier AA)"),
    grp_rage    = ui.create("Rage", "3. OMNI-RAGE & Resolver Assist"),
    grp_vis     = ui.create("Rage", "4. 3D Enemy View & Glass HUD")
}
local R = {}
local U = {}
local S = {
    jitter_step = 0, jitter_side = 1, slow_side = 1, lby_side = 1, lby_cycle = -1,
    tick_counter = 0, packet_counter = 0, freeze_spin = 0, end_spin_angle = 0,
    enemy_phases = {}, last_brute_time = {}, last_miss_count_time = {},
    banned_sectors = {}, sweet_spots = {}, rage_misses = {},
    current_state = "Standing", active_phase = 0, anim_desync = 0,
    edge_dir = 0, corner_hide_dir = 0, stand_start_time = 0,
    peek_detected = false, enemy_peeking = false, peek_break_ticks = 0,
    lc_break_cycle = 0, last_move_dir = 0, strafe_twist_ticks = 0,
    safehead_active = false, safehead_reason = "", fake_flick_active = false,
    defensive_active = false, defensive_ticks = 0, warp_peek_ticks = 0,
    was_in_air = false, land_ticks = 0, post_shot_ticks = 0, hold_ticks = 0,
    dodge_ticks = 0, dodge_side = 1, current_roll = 0,
    rage_status = "NORMAL", baim_risk = false, backstab_active = false,
    defuse_active = false, round_ended = false, final_invert_state = false,
    last_final_yaw = 0, enemy_wep_type = "SCOUT", target_name = "NONE",
    dodged_shots = 0, taken_hits = 0, threat_count = 0,
    group_aversion_side = 0, flank_yaw_offset = 0, last_pelvis = nil,
    orig_hc = nil, orig_baim = nil, orig_sp = nil, orig_dmg = nil,
    lorenz_x = 0.1, lorenz_y = 0.0, lorenz_z = 0.0,
    rhythm_tables = {
        {1, 3, 1, 2, 4, 1, 2, 3},
        {2, 1, 3, 1, 2, 1, 4, 2},
        {1, 2, 1, 4, 1, 2, 1, 3},
        {1, 1, 3, 2, 1, 4, 1, 2}
    },
    rhythm_set = 1, rhythm_idx = 1, smooth_bones = {}, smooth_fake_angle = 0,
    bone_links = {
        {0, 1}, {1, 6}, {6, 5}, {5, 4}, {4, 3}, {3, 2},
        {6, 15}, {15, 16}, {16, 17}, {6, 13}, {13, 14}, {14, 18},
        {2, 7}, {7, 9}, {9, 11}, {2, 8}, {8, 10}, {10, 12}
    },
    hitbox_radii = {
        [0] = 4.2, [1] = 3.5, [2] = 6.0, [3] = 5.8, [4] = 5.5, [5] = 6.2, [6] = 6.5,
        [7] = 3.2, [8] = 3.2, [9] = 2.8, [10] = 2.8, [11] = 2.4, [12] = 2.4,
        [13] = 2.6, [14] = 2.6, [15] = 2.4, [16] = 2.2, [17] = 2.4, [18] = 2.2
    },
    states = {
        "Standing", "Moving", "Slow Walk", "Air", "Air-Duck",
        "Duck", "Duck-Move", "Peek / Warp", "Use / Defuse"
    },
    mode_preset_lists = {
        ["Double Tap (Defensive & Warp)"] = {
            "DT: Скаут и прыжки (Meta-2026)",
            "DT: Агрессивный пик (Defensive)",
            "DT: Паблик против авто / 1vX"
        },
        ["Hide Shots (Zero-Pitch Meta)"] = {
            "HS: Основной для скаута (God-Sync)",
            "HS: Против сильных читов (Chaos)",
            "HS: От укрытий и пикселей (Tight)"
        }
    }
}
S.dual_presets = {
    ["Double Tap (Defensive & Warp)"] = {
        ["DT: Скаут и прыжки (Meta-2026)"] = {
            ["Standing"]     = {left = -21, right = 24, jitter = 32, fake = 38},
            ["Moving"]       = {left = -29, right = 32, jitter = 54, fake = 58},
            ["Slow Walk"]    = {left = -15, right = 18, jitter = 15, fake = 26},
            ["Air"]          = {left = -18, right = 21, jitter = 26, fake = 34},
            ["Air-Duck"]     = {left = -12, right = 15, jitter = 11, fake = 18},
            ["Duck"]         = {left = -17, right = 20, jitter = 20, fake = 30},
            ["Duck-Move"]    = {left = -23, right = 26, jitter = 36, fake = 48},
            ["Peek / Warp"]  = {left = -11, right = 14, jitter = 10, fake = 17},
            ["Use / Defuse"] = {left = -12, right = 12, jitter = 18, fake = 58},
            cfg = {anti_bt = "Zero-Backtrack (Strict Low Choke)", sh_mode = "Ultra-Adaptive (8-Point + Apex)", sh_delta = 16, fake_flick = true, auto_hs = false, def_mode = "Smart Peek & Air", def_pitch = "Zero-Meta (0°)", roll_mode = "Smart Low-Vel & Strafe", roll_ang = 32, miss_limit = 2, lethal_hp = 68}
        },
        ["DT: Агрессивный пик (Defensive)"] = {
            ["Standing"]     = {left = -19, right = 22, jitter = 28, fake = 35},
            ["Moving"]       = {left = -31, right = 34, jitter = 57, fake = 58},
            ["Slow Walk"]    = {left = -16, right = 19, jitter = 17, fake = 30},
            ["Air"]          = {left = -20, right = 23, jitter = 32, fake = 42},
            ["Air-Duck"]     = {left = -13, right = 16, jitter = 12, fake = 20},
            ["Duck"]         = {left = -19, right = 22, jitter = 24, fake = 34},
            ["Duck-Move"]    = {left = -25, right = 28, jitter = 42, fake = 54},
            ["Peek / Warp"]  = {left = -13, right = 16, jitter = 12, fake = 20},
            ["Use / Defuse"] = {left = -12, right = 12, jitter = 18, fake = 58},
            cfg = {anti_bt = "Zero-Backtrack (Strict Low Choke)", sh_mode = "Ultra-Adaptive (8-Point + Apex)", sh_delta = 17, fake_flick = true, auto_hs = false, def_mode = "Always In Air/Move", def_pitch = "Random Switch", roll_mode = "Off", roll_ang = 25, miss_limit = 1, lethal_hp = 72}
        },
        ["DT: Паблик против авто / 1vX"] = {
            ["Standing"]     = {left = -30, right = 33, jitter = 56, fake = 58},
            ["Moving"]       = {left = -34, right = 37, jitter = 58, fake = 58},
            ["Slow Walk"]    = {left = -19, right = 22, jitter = 22, fake = 58},
            ["Air"]          = {left = -25, right = 28, jitter = 52, fake = 58},
            ["Air-Duck"]     = {left = -15, right = 18, jitter = 14, fake = 24},
            ["Duck"]         = {left = -24, right = 27, jitter = 40, fake = 58},
            ["Duck-Move"]    = {left = -29, right = 32, jitter = 54, fake = 58},
            ["Peek / Warp"]  = {left = -14, right = 17, jitter = 14, fake = 22},
            ["Use / Defuse"] = {left = -12, right = 12, jitter = 18, fake = 58},
            cfg = {anti_bt = "Dynamic LC Breaker (14<->1)", sh_mode = "Ultra-Adaptive (8-Point + Apex)", sh_delta = 19, fake_flick = true, auto_hs = false, def_mode = "Smart Peek & Air", def_pitch = "Up-Flick (-89°)", roll_mode = "Smart Low-Vel & Strafe", roll_ang = 36, miss_limit = 2, lethal_hp = 65}
        }
    },
    ["Hide Shots (Zero-Pitch Meta)"] = {
        ["HS: Основной для скаута (God-Sync)"] = {
            ["Standing"]     = {left = -26, right = 29, jitter = 42, fake = 52},
            ["Moving"]       = {left = -32, right = 35, jitter = 58, fake = 58},
            ["Slow Walk"]    = {left = -17, right = 20, jitter = 18, fake = 34},
            ["Air"]          = {left = -23, right = 26, jitter = 40, fake = 50},
            ["Air-Duck"]     = {left = -14, right = 17, jitter = 13, fake = 21},
            ["Duck"]         = {left = -22, right = 25, jitter = 32, fake = 46},
            ["Duck-Move"]    = {left = -27, right = 30, jitter = 46, fake = 58},
            ["Peek / Warp"]  = {left = -14, right = 17, jitter = 13, fake = 22},
            ["Use / Defuse"] = {left = -12, right = 12, jitter = 18, fake = 58},
            cfg = {anti_bt = "Dynamic LC Breaker (14<->1)", sh_mode = "Ultra-Adaptive (8-Point + Apex)", sh_delta = 18, fake_flick = true, auto_hs = true, def_mode = "Smart Peek & Air", def_pitch = "Zero-Meta (0°)", roll_mode = "Smart Low-Vel & Strafe", roll_ang = 38, miss_limit = 2, lethal_hp = 75}
        },
        ["HS: Против сильных читов (Chaos)"] = {
            ["Standing"]     = {left = -33, right = 36, jitter = 58, fake = 58},
            ["Moving"]       = {left = -36, right = 39, jitter = 58, fake = 58},
            ["Slow Walk"]    = {left = -21, right = 24, jitter = 26, fake = 58},
            ["Air"]          = {left = -27, right = 30, jitter = 56, fake = 58},
            ["Air-Duck"]     = {left = -15, right = 18, jitter = 15, fake = 24},
            ["Duck"]         = {left = -25, right = 28, jitter = 44, fake = 58},
            ["Duck-Move"]    = {left = -30, right = 33, jitter = 55, fake = 58},
            ["Peek / Warp"]  = {left = -15, right = 18, jitter = 15, fake = 24},
            ["Use / Defuse"] = {left = -12, right = 12, jitter = 18, fake = 58},
            cfg = {anti_bt = "Dynamic LC Breaker (14<->1)", sh_mode = "Aggressive Lock (All States)", sh_delta = 21, fake_flick = true, auto_hs = true, def_mode = "Always In Air/Move", def_pitch = "Random Switch", roll_mode = "Dynamic Inverse", roll_ang = 42, miss_limit = 1, lethal_hp = 78}
        },
        ["HS: От укрытий и пикселей (Tight)"] = {
            ["Standing"]     = {left = -15, right = 18, jitter = 15, fake = 24},
            ["Moving"]       = {left = -23, right = 26, jitter = 36, fake = 48},
            ["Slow Walk"]    = {left = -13, right = 16, jitter = 11, fake = 20},
            ["Air"]          = {left = -16, right = 19, jitter = 20, fake = 28},
            ["Air-Duck"]     = {left = -11, right = 14, jitter = 10, fake = 17},
            ["Duck"]         = {left = -14, right = 17, jitter = 12, fake = 22},
            ["Duck-Move"]    = {left = -19, right = 22, jitter = 26, fake = 38},
            ["Peek / Warp"]  = {left = -11, right = 14, jitter = 10, fake = 17},
            ["Use / Defuse"] = {left = -12, right = 12, jitter = 16, fake = 58},
            cfg = {anti_bt = "Zero-Backtrack (Strict Low Choke)", sh_mode = "Ultra-Adaptive (8-Point + Apex)", sh_delta = 15, fake_flick = false, auto_hs = true, def_mode = "Smart Peek & Air", def_pitch = "Zero-Meta (0°)", roll_mode = "Smart Low-Vel & Strafe", roll_ang = 30, miss_limit = 2, lethal_hp = 70}
        }
    }
}
M.enable_sw = M.grp_builder:switch("Enable XO-YAW v50.0 + OMNI-RAGE", true)
M.exploit_mode_cb = M.grp_logic:combo("1. Active Exploit Mode", {"Double Tap (Defensive & Warp)", "Hide Shots (Zero-Pitch Meta)"})
M.dt_preset_cb = M.grp_logic:combo("2. Situational Preset (DT)", S.mode_preset_lists["Double Tap (Defensive & Warp)"])
M.hs_preset_cb = M.grp_logic:combo("2. Situational Preset (HS)", S.mode_preset_lists["Hide Shots (Zero-Pitch Meta)"])
M.state_select = M.grp_builder:combo("Inspect / Fine-Tune State", S.states)

do
    local init_d = S.dual_presets["Double Tap (Defensive & Warp)"]["DT: Скаут и прыжки (Meta-2026)"]
    M.presets = {}
    for _, name in ipairs(S.states) do
        local d = init_d[name]
        M.presets[name] = {
            left   = M.grp_builder:slider(name .. " Left Yaw", -60, 60, d.left),
            right  = M.grp_builder:slider(name .. " Right Yaw", -60, 60, d.right),
            jitter = M.grp_builder:slider(name .. " Jitter", 0, 58, d.jitter),
            fake   = M.grp_builder:slider(name .. " Fake Limit", 0, 58, d.fake)
        }
    end
end

M.manual_cb = M.grp_logic:combo("Manual Override", {"Off", "Left", "Right", "Forward"})
M.defensive_mode_cb = M.grp_logic:combo("Defensive AA & Pitch Distortion", {"Smart Peek & Air", "Always In Air/Move", "Off"})
M.defensive_pitch_cb = M.grp_logic:combo("Defensive Choked Pitch", {"Zero-Meta (0°)", "Up-Flick (-89°)", "Random Switch"})
M.roll_lean_cb = M.grp_logic:combo("Roll / Lean Head Distortion", {"Smart Low-Vel & Strafe", "Dynamic Inverse", "Off"})
M.roll_angle_sl = M.grp_logic:slider("Roll Lean Angle", 15, 45, 36)
M.bullet_dodge_sw = M.grp_logic:switch("Predictive Bullet-Ray Dodge", true)
M.vel_antires_sw = M.grp_logic:switch("Velocity-Vector Anti-Resolver", true)
M.dist_adapt_sw = M.grp_logic:switch("Threat-Proximity Dynamic Jitter", true)
M.lorenz_chaos_sw = M.grp_logic:switch("Lorenz-Chebyshev Chaos Engine", true)
M.safehead_mode_cb = M.grp_logic:combo("Sovereign Safe-Head Engine", {"Ultra-Adaptive (8-Point + Apex)", "Aggressive Lock (All States)", "Off"})
M.safehead_delta_sl = M.grp_logic:slider("Safe-Head Base Delta", 14, 32, 16)
M.safehead_breath_sw = M.grp_logic:switch("Safe-Head Harmonic Breathing", true)
M.anti_bt_mode_cb = M.grp_logic:combo("Anti-Backtrack Protection", {"Zero-Backtrack (Strict Low Choke)", "Dynamic LC Breaker (14<->1)", "Off"})
M.anti_backshoot_sw = M.grp_logic:switch("Choked-Shot Hide (Anti-Backshoot)", true)
M.auto_hs_sw = M.grp_logic:switch("Auto Hide-Shots on Scout (No Pitch-Up)", false)
M.strafe_twist_sw = M.grp_logic:switch("Counter-Strafe Velocity Twist", true)
M.flank_pivot_sw = M.grp_logic:switch("Multi-Threat Flank Bisector Pivot", true)
M.fake_flick_sw = M.grp_logic:switch("180° Fake-Flick Bait (Anti-Resolver)", true)
M.choke_inv_sw = M.grp_logic:switch("2-Layer Choke-End Desync Split", true)
M.brute_sw = M.grp_logic:switch("512-Phase Hyper-Quantum Brute", true)
M.miss_radius_sl = M.grp_logic:slider("Bullet Miss Radius", 10, 75, 58)
M.land_guard_sw = M.grp_logic:switch("Post-Land Double Twist Guard", true)
M.lby_break_sw = M.grp_logic:switch("Pure-Angle LBY Timer Break", true)
M.anti_static_sw = M.grp_logic:switch("Roll-Safe Harmonic Micro-Twist", true)
M.corner_guard_sw = M.grp_logic:switch("8-Point 3D Hitbox Exposure Guard", true)
M.wep_adapt_sw = M.grp_logic:switch("Enemy Weapon Adaptation", true)
M.enemy_peek_sw = M.grp_logic:switch("Enemy Peek React & Guard", true)
M.defuse_aa_sw = M.grp_logic:switch("Use / Defuse Legit-AA State", true)
M.backstab_sw = M.grp_logic:switch("Avoid Backstab (Anti-Knife)", true)
M.freezetime_spin_sw = M.grp_logic:switch("Freeze-Time Anti-Lock Spin", true)
M.round_end_spin_sw = M.grp_logic:switch("Round-End Spin", true)
M.antibaim_sw = M.grp_logic:switch("Anti-Baim Low HP Mode", true)
M.antibaim_hp_sl = M.grp_logic:slider("Anti-Baim HP Threshold", 20, 95, 65)
M.edge_sw = M.grp_logic:switch("3-Ray Auto-Edge", true)
M.leg_breaker_sw = M.grp_logic:switch("Smooth Leg Breaker", false)

M.omni_rage_sw = M.grp_rage:switch("Enable OMNI-RAGE Resolver Assist", true)
M.miss_override_sl = M.grp_rage:slider("Force Baim/SP After X Misses", 1, 4, 2)
M.anti_def_rage_sw = M.grp_rage:switch("Auto-Baim Enemy Defensive / Pitch-0", true)
M.lethal_baim_sw = M.grp_rage:switch("Lethal Body-Aim & Min-Dmg Override", true)
M.lethal_hp_sl = M.grp_rage:slider("Lethal HP Threshold", 40, 95, 70)
M.smart_safepoint_sw = M.grp_rage:switch("Smart Safe-Points (Air / LowHP / Auto)", true)
M.jumpscout_hc_sw = M.grp_rage:switch("Smart Jumpscout Hitchance (SSG08)", true)
M.jumpscout_hc_sl = M.grp_rage:slider("Jumpscout Air Hitchance", 35, 85, 64)
M.adaptive_strafe_sw = M.grp_rage:switch("Adaptive Air-Strafe & Fast Turn", true)
M.warp_peek_sw = M.grp_rage:switch("Early-Peek Defensive Warp Boost", true)

M.indicator_sw = M.grp_vis:switch("Neverlose Glass Crosshair HUD", true)
M.accent_col = M.indicator_sw:color_picker(color(70, 150, 255, 255))
M.hud_theme_cb = M.grp_vis:combo("HUD Theme Style", {"Dark Glass (Neverlose)", "Light Glass (Neverlose)"})
M.hud_alpha_sl = M.grp_vis:slider("HUD Glass Opacity (%)", 30, 95, 65)
M.target_info_sw = M.grp_vis:switch("Show Active Target, Phase & Rage", true)
M.vis_mode_cb = M.grp_vis:combo("3D Enemy View Model", {"Smooth 3D Capsule Man", "3D Hitbox Capsules", "3D Skeleton", "Off"})
M.real_head_col = M.vis_mode_cb:color_picker(color(80, 225, 160, 210))
M.fake_model_sw = M.grp_vis:switch("Show Enemy-Visible Fake 3D Model", true)
M.fake_head_col = M.fake_model_sw:color_picker(color(70, 150, 255, 190))
M.reset_btn = M.grp_vis:button("Reset Dodge Stats & Rage Memory", function()
    S.dodged_shots, S.taken_hits, S.banned_sectors, S.sweet_spots, S.enemy_phases, S.rage_misses = 0, 0, {}, {}, {}, {}
end)
function U.safe_find(...)
    local ok, item = pcall(ui.find, ...)
    return ok and item or nil
end

R.pitch_ref = U.safe_find("Aimbot", "Anti Aim", "Angles", "Pitch")
R.yaw_offset = U.safe_find("Aimbot", "Anti Aim", "Angles", "Yaw", "Offset")
R.yaw_mod = U.safe_find("Aimbot", "Anti Aim", "Angles", "Yaw", "Modifier")
R.at_targets = U.safe_find("Aimbot", "Anti Aim", "Angles", "Yaw", "At Targets")
R.body_yaw = U.safe_find("Aimbot", "Anti Aim", "Angles", "Body Yaw")
R.body_inverter = U.safe_find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Inverter")
R.fake_limit = U.safe_find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Fake Limit")
R.roll_ref = U.safe_find("Aimbot", "Anti Aim", "Angles", "Extended Angles")
R.roll_slider = U.safe_find("Aimbot", "Anti Aim", "Angles", "Extended Angles", "Roll") or U.safe_find("Aimbot", "Anti Aim", "Angles", "Roll")
R.fl_limit_ref = U.safe_find("Aimbot", "Anti Aim", "Fake Lag", "Limit")
R.leg_move = U.safe_find("Aimbot", "Anti Aim", "Misc", "Leg Movement")
R.slow_walk = U.safe_find("Aimbot", "Anti Aim", "Misc", "Slow Walk") or U.safe_find("Misc", "Main", "Movement", "Slow Walk")
R.strafe_smooth = U.safe_find("Misc", "Main", "Movement", "Air Strafe", "Smoothing") or U.safe_find("Misc", "Main", "Movement", "Strafe Smoothing")
R.safe_points = U.safe_find("Aimbot", "Ragebot", "Selection", "Safe Points") or U.safe_find("Aimbot", "Ragebot", "Safety", "Safe Points")
R.baim_ref = U.safe_find("Aimbot", "Ragebot", "Selection", "Body Aim") or U.safe_find("Aimbot", "Ragebot", "Safety", "Body Aim")
R.hc_ref = U.safe_find("Aimbot", "Ragebot", "Selection", "Hit Chance") or U.safe_find("Aimbot", "Ragebot", "Accuracy", "Hit Chance")
R.dmg_ref = U.safe_find("Aimbot", "Ragebot", "Selection", "Min. Damage") or U.safe_find("Aimbot", "Ragebot", "Selection", "Minimum Damage")
R.dt_ref = U.safe_find("Aimbot", "Ragebot", "Main", "Double Tap")
R.hs_ref = U.safe_find("Aimbot", "Ragebot", "Main", "Hide Shots")

function U.normalize_yaw(ang)
    if not ang then return 0 end
    return ((ang + 180) % 360) - 180
end

function U.vec_dist(a, b)
    if not a or not b then return 99999 end
    local dx, dy, dz = a.x - b.x, a.y - b.y, (a.z or 0) - (b.z or 0)
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

function U.vec_len2d(v)
    return v and math.sqrt(v.x * v.x + v.y * v.y) or 0
end

function U.dist_to_segment(pt, v, w)
    if not pt or not v or not w then return 99999, 0 end
    local vx, vy, vz = w.x - v.x, w.y - v.y, w.z - v.z
    local l2 = vx * vx + vy * vy + vz * vz
    if l2 == 0 then return U.vec_dist(pt, v), 0 end
    local t = math.max(0, math.min(1, ((pt.x - v.x) * vx + (pt.y - v.y) * vy + (pt.z - v.z) * vz) / l2))
    local proj = vector(v.x + t * vx, v.y + t * vy, v.z + t * vz)
    local cross_z = ((pt.x - v.x) * vy) - ((pt.y - v.y) * vx)
    return U.vec_dist(pt, proj), cross_z
end

function U.update_ui_visibility()
    local sel = M.state_select:get()
    for _, name in ipairs(S.states) do
        local vis = (name == sel)
        local p = M.presets[name]
        p.left:visibility(vis); p.right:visibility(vis); p.jitter:visibility(vis); p.fake:visibility(vis)
    end
    local is_hs = (M.exploit_mode_cb:get() == "Hide Shots (Zero-Pitch Meta)")
    M.dt_preset_cb:visibility(not is_hs); M.hs_preset_cb:visibility(is_hs)
    M.jumpscout_hc_sl:visibility(M.jumpscout_hc_sw:get())
    M.roll_angle_sl:visibility(M.roll_lean_cb:get() ~= "Off")
    M.lethal_hp_sl:visibility(M.lethal_baim_sw:get())
end

function U.apply_dual_config()
    local emode = M.exploit_mode_cb:get()
    local is_hs = (emode == "Hide Shots (Zero-Pitch Meta)")
    local pname = is_hs and M.hs_preset_cb:get() or M.dt_preset_cb:get()
    local cfg_set = S.dual_presets[emode] and S.dual_presets[emode][pname]
    if not cfg_set then return end
    S.rhythm_idx, S.rhythm_set = 1, 1
    if R.dt_ref then R.dt_ref:set(not is_hs) end
    if R.hs_ref then R.hs_ref:set(is_hs) end
    for _, name in ipairs(S.states) do
        local d, p = cfg_set[name], M.presets[name]
        p.left:set(d.left); p.right:set(d.right); p.jitter:set(d.jitter); p.fake:set(d.fake)
    end
    local c = cfg_set.cfg
    if c then
        M.anti_bt_mode_cb:set(c.anti_bt); M.safehead_mode_cb:set(c.sh_mode)
        M.safehead_delta_sl:set(c.sh_delta); M.fake_flick_sw:set(c.fake_flick)
        M.auto_hs_sw:set(c.auto_hs); M.defensive_mode_cb:set(c.def_mode)
        M.defensive_pitch_cb:set(c.def_pitch); M.roll_lean_cb:set(c.roll_mode)
        M.roll_angle_sl:set(c.roll_ang); M.miss_override_sl:set(c.miss_limit)
        M.lethal_hp_sl:set(c.lethal_hp); M.anti_backshoot_sw:set(true)
    end
    U.update_ui_visibility()
end

M.state_select:set_callback(U.update_ui_visibility)
M.exploit_mode_cb:set_callback(U.apply_dual_config)
M.dt_preset_cb:set_callback(U.apply_dual_config)
M.hs_preset_cb:set_callback(U.apply_dual_config)
M.jumpscout_hc_sw:set_callback(U.update_ui_visibility)
M.roll_lean_cb:set_callback(U.update_ui_visibility)
M.lethal_baim_sw:set_callback(U.update_ui_visibility)
U.update_ui_visibility()
function U.step_lorenz_chebyshev()
    local dt = 0.016
    local dx = 10.0 * (S.lorenz_y - S.lorenz_x) * dt
    local dy = (S.lorenz_x * (28.0 - S.lorenz_z) - S.lorenz_y) * dt
    local dz = (S.lorenz_x * S.lorenz_y - (8.0 / 3.0) * S.lorenz_z) * dt
    S.lorenz_x, S.lorenz_y, S.lorenz_z = S.lorenz_x + dx, S.lorenz_y + dy, S.lorenz_z + dz
    if math.max(45, math.abs(S.lorenz_x)) ~= 45 then S.lorenz_x, S.lorenz_y, S.lorenz_z = 0.1, 0.0, 0.0 end
    local norm_x = math.max(-1, math.min(1, S.lorenz_x / 20.0))
    return ((4.0 * norm_x * norm_x * norm_x) - (3.0 * norm_x)) * 8.5
end

U.brute_matrix = {
    [1]  = {22, 0, 1.05,   0, true},  [2]  = {-22, 0, 1.05,  0, true},
    [3]  = {28, -4, 1.1,   1, false}, [4]  = {-28, -4, 1.1,  1, false},
    [5]  = {19, 0, 0.95,   0, true},  [6]  = {-19, 0, 0.95,  0, true},
    [7]  = {34, -8, 1.15,  2, false}, [8]  = {-34, -8, 1.15, 2, false},
    [9]  = {25, 0, 1.0,    1, true},  [10] = {-25, 0, 1.0,   1, true},
    [11] = {15, -18, 0.4,  0, false}, [12] = {-15, -18, 0.4, 0, false},
    [13] = {36, -6, 1.2,   2, true},  [14] = {-36, -6, 1.2,  2, true},
    [15] = {20, 0, 0.85,   0, true},  [16] = {-20, 0, 0.85,  0, true},
    [17] = {30, -10, 1.1,  1, false}, [18] = {-30, -10, 1.1, 1, false},
    [19] = {24, 0, 1.0,    2, true},  [20] = {-24, 0, 1.0,   2, true},
    [21] = {13, -20, 0.35, 0, true},  [22] = {-13, -20, 0.35,0, true},
    [23] = {32, 0, 1.15,   1, true},  [24] = {-32, 0, 1.15,  1, true},
    [25] = {17, -12, 0.7,  2, false}, [26] = {-17, -12, 0.7, 2, false},
    [27] = {38, -4, 1.25,  0, true},  [28] = {-38, -4, 1.25, 0, true},
    [29] = {16, -16, 0.5,  1, true},  [30] = {-16, -16, 0.5, 1, true},
    [31] = {26, -6, 1.08,  2, false}, [32] = {-26, -6, 1.08, 2, false}
}

function U.analyze_enemy_weapon(enemy)
    local wep = enemy and enemy:get_player_weapon()
    local cls = wep and (wep:get_classname() or "") or ""
    if cls == "" then return "NONE" end
    if string.find(cls, "Knife") then return "KNIFE" end
    if string.find(cls, "SSG08") then return "SCOUT" end
    if string.find(cls, "AWP") then return "AWP" end
    if string.find(cls, "SCAR20") or string.find(cls, "G3SG1") then return "AUTO" end
    return "OTHER"
end

function U.trigger_enemy_brute(enemy, step)
    if not enemy or not enemy:is_enemy() then return end
    local key = enemy:get_index() .. "_" .. U.analyze_enemy_weapon(enemy)
    local now = globals.curtime
    if math.max(0, now - (S.last_brute_time[key] or 0) - 0.05) == 0 then return end
    S.last_brute_time[key] = now
    S.enemy_phases[key] = ((S.enemy_phases[key] or 0) + (step or 1)) % 512
end

function U.apply_brute_phase(ph, base_yaw, jit_val, f_limit, invert_side)
    if ph == 0 then return base_yaw, jit_val, f_limit, invert_side, 0 end
    local row = U.brute_matrix[((ph - 1) % 32) + 1]
    if not row then return base_yaw, jit_val, f_limit, invert_side, 0 end
    local tier = math.floor((ph - 1) / 32)
    local mult_tbl = {1.0, -1.0, 1.16, -1.22, 1.30, -1.35, 0.82, -0.88, 1.08, -1.12, 1.25, -1.28, 0.90, -0.94, 1.38, -1.42}
    local hyper = mult_tbl[(tier % 16) + 1] or 1.0
    local mult = ((row[4] == 1) and S.slow_side or ((row[4] == 2) and S.jitter_side or 1)) * hyper
    f_limit = math.max(14, math.min(58, f_limit + row[2]))
    if row[5] then invert_side = not invert_side end
    return base_yaw, jit_val * row[3], f_limit, invert_side, row[1] * mult
end
function U.analyze_threats_full(lp)
    local eye_pos = lp:get_eye_position()
    if not eye_pos then return nil, 99999, 0, 0, 0 end
    local cam_ang = render.camera_angles()
    local cam_rad_y = math.rad(cam_ang and cam_ang.y or 0)
    local cam_dir_x, cam_dir_y = math.cos(cam_rad_y), math.sin(cam_rad_y)
    local best_enemy, best_score, best_dist = nil, 999999, 99999
    local vis_threats, side_vote, sum_sin, sum_cos = 0, 0, 0, 0

    for _, enemy in ipairs(entity.get_players(true)) do
        if enemy and enemy:is_alive() and not enemy:is_dormant() then
            local e_eye = enemy:get_eye_position()
            if e_eye then
                local dist = U.vec_dist(eye_pos, e_eye)
                local dx, dy = e_eye.x - eye_pos.x, e_eye.y - eye_pos.y
                local d2d = math.sqrt(dx * dx + dy * dy)
                local dot = (d2d ~= 0) and ((cam_dir_x * (dx / d2d)) + (cam_dir_y * (dy / d2d))) or 0
                local tr = utils.trace_line(eye_pos, e_eye, lp)
                local is_vis = tr and (tr.entity == enemy or math.min(0.94, tr.fraction) == 0.94)
                if is_vis then
                    vis_threats = vis_threats + 1
                    local ang_to_enemy = math.atan2(dy, dx)
                    sum_sin, sum_cos = sum_sin + math.sin(ang_to_enemy), sum_cos + math.cos(ang_to_enemy)
                    local e_ang = enemy:get_angles() or enemy.m_angEyeAngles
                    if e_ang then
                        local ideal_yaw = math.deg(math.atan2(eye_pos.y - e_eye.y, eye_pos.x - e_eye.x))
                        local delta = U.normalize_yaw(e_ang.y - ideal_yaw)
                        if math.abs(delta) ~= 0 and math.min(24, math.abs(delta)) == math.abs(delta) then
                            side_vote = side_vote + ((math.max(0, delta) ~= 0) and -1 or 1)
                        end
                    end
                end
                local score = dist + ((1 - dot) * 650) + (is_vis and -600 or 0)
                if math.min(best_score, score) == score then best_score, best_enemy, best_dist = score, enemy, dist end
            end
        end
    end

    local flank_offset = 0
    if math.max(1, vis_threats) ~= 1 and best_enemy then
        local b_eye = best_enemy:get_eye_position()
        if b_eye then
            local primary_deg = math.deg(math.atan2(b_eye.y - eye_pos.y, b_eye.x - eye_pos.x))
            local bisector_deg = math.deg(math.atan2(sum_sin, sum_cos))
            flank_offset = math.max(-38, math.min(38, U.normalize_yaw(bisector_deg - primary_deg)))
        end
    end
    local group_side = (side_vote ~= 0) and ((math.max(0, side_vote) ~= 0) and 1 or -1) or 0
    return best_enemy, best_dist, vis_threats, group_side, flank_offset
end

function U.get_8point_exposure(lp, target_enemy)
    if not target_enemy then return 0 end
    local head_pos = lp:get_hitbox_position(0) or lp:get_eye_position()
    local chest_pos = lp:get_hitbox_position(6) or head_pos
    local enemy_eye = target_enemy:get_eye_position()
    if not head_pos or not enemy_eye then return 0 end
    local base_yaw = math.atan2(enemy_eye.y - head_pos.y, enemy_eye.x - head_pos.x)
    local l_vec = vector(-math.sin(base_yaw), math.cos(base_yaw), 0)
    local r_vec = vector(math.sin(base_yaw), -math.cos(base_yaw), 0)
    local pts_l = {head_pos + l_vec * 11, head_pos + l_vec * 19 + vector(0, 0, 5), chest_pos + l_vec * 16, head_pos + l_vec * 8 - vector(0, 0, 4)}
    local pts_r = {head_pos + r_vec * 11, head_pos + r_vec * 19 + vector(0, 0, 5), chest_pos + r_vec * 16, head_pos + r_vec * 8 - vector(0, 0, 4)}
    local l_exp, r_exp = 0, 0
    for i = 1, 4 do
        local tl = utils.trace_line(enemy_eye, pts_l[i], target_enemy)
        local tr = utils.trace_line(enemy_eye, pts_r[i], target_enemy)
        if tl and math.min(0.96, tl.fraction) == 0.96 then l_exp = l_exp + 1 end
        if tr and math.min(0.96, tr.fraction) == 0.96 then r_exp = r_exp + 1 end
    end
    if l_exp ~= r_exp then return (math.max(l_exp, r_exp) == l_exp) and 1 or -1 end
    return 0
end

function U.check_early_peek(lp, target_enemy)
    if not target_enemy or not lp.m_vecVelocity then return false end
    local eye_pos, enemy_eye = lp:get_eye_position(), target_enemy:get_eye_position()
    if not eye_pos or not enemy_eye then return false end
    local base_yaw = math.atan2(enemy_eye.y - eye_pos.y, enemy_eye.x - eye_pos.x)
    local side_off = vector(-math.sin(base_yaw), math.cos(base_yaw), 0) * 15
    local future_center = eye_pos + (lp.m_vecVelocity * 0.24)
    local tr_now = utils.trace_line(eye_pos, enemy_eye, lp)
    local tr_f_c = utils.trace_line(future_center, enemy_eye, lp)
    local tr_f_l = utils.trace_line(future_center + side_off, enemy_eye, lp)
    local tr_f_r = utils.trace_line(future_center - side_off, enemy_eye, lp)
    if tr_now and tr_f_c and tr_f_l and tr_f_r then
        return (math.max(0.92, tr_now.fraction) == 0.92) and ((math.min(0.95, tr_f_c.fraction) == 0.95) or (math.min(0.95, tr_f_l.fraction) == 0.95) or (math.min(0.95, tr_f_r.fraction) == 0.95))
    end
    return false
end

function U.check_enemy_peeking_us(lp, target_enemy)
    if not target_enemy then return false end
    local e_vel = target_enemy.m_vecVelocity
    if not e_vel or math.max(25, U.vec_len2d(e_vel)) == 25 then return false end
    local eye_pos, enemy_eye = lp:get_eye_position(), target_enemy:get_eye_position()
    if not eye_pos or not enemy_eye then return false end
    local tr_now = utils.trace_line(enemy_eye, eye_pos, target_enemy)
    local tr_future = utils.trace_line(enemy_eye + (e_vel * 0.20), eye_pos, target_enemy)
    return (tr_now and tr_future) and (math.max(0.92, tr_now.fraction) == 0.92) and (math.min(0.95, tr_future.fraction) == 0.95) or false
end

function U.get_edge_direction(lp, target_enemy)
    if not target_enemy then return 0 end
    local eye_pos, enemy_eye = lp:get_eye_position(), target_enemy:get_eye_position()
    if not eye_pos or not enemy_eye then return 0 end
    local base_yaw = math.atan2(enemy_eye.y - eye_pos.y, enemy_eye.x - eye_pos.x)
    local left_score, right_score = 0, 0
    for _, ang in ipairs({0.65, 1.15, 1.57}) do
        local tr_l = utils.trace_line(eye_pos, eye_pos + vector(math.cos(base_yaw + ang), math.sin(base_yaw + ang), 0) * 38, lp)
        local tr_r = utils.trace_line(eye_pos, eye_pos + vector(math.cos(base_yaw - ang), math.sin(base_yaw - ang), 0) * 38, lp)
        if tr_l then left_score = left_score + (1 - tr_l.fraction) end
        if tr_r then right_score = right_score + (1 - tr_r.fraction) end
    end
    local diff = math.abs(left_score - right_score)
    return (diff ~= 0 and math.max(0.25, diff) ~= 0.25) and ((math.max(left_score, right_score) == left_score) and -1 or 1) or 0
end
function U.get_edge_direction(lp, target_enemy)
    if not target_enemy then return 0 end
    local eye_pos, enemy_eye = lp:get_eye_position(), target_enemy:get_eye_position()
    if not eye_pos or not enemy_eye then return 0 end
    local base_yaw = math.atan2(enemy_eye.y - eye_pos.y, enemy_eye.x - eye_pos.x)
    local left_score, right_score = 0, 0
    for _, ang in ipairs({0.65, 1.15, 1.57}) do
        local tr_l = utils.trace_line(eye_pos, eye_pos + vector(math.cos(base_yaw + ang), math.sin(base_yaw + ang), 0) * 38, lp)
        local tr_r = utils.trace_line(eye_pos, eye_pos + vector(math.cos(base_yaw - ang), math.sin(base_yaw - ang), 0) * 38, lp)
        if tr_l then left_score = left_score + (1 - tr_l.fraction) end
        if tr_r then right_score = right_score + (1 - tr_r.fraction) end
    end
    local diff = math.abs(left_score - right_score)
    return (diff ~= 0 and math.max(0.25, diff) ~= 0.25) and ((math.max(left_score, right_score) == left_score) and -1 or 1) or 0
end

function U.get_enemy_profile(idx)
    if not S.enemy_profiles then S.enemy_profiles = {} end
    if not S.enemy_profiles[idx] then
        S.enemy_profiles[idx] = {hits = 0, misses = 0, rage_misses = 0, last_shot_time = 0, is_defensive = false}
    end
    return S.enemy_profiles[idx]
end

function U.analyze_enemy_exploit(enemy)
    if not enemy or not enemy:is_alive() then return false end
    local e_ang = enemy:get_angles() or enemy.m_angEyeAngles
    local e_vel = enemy.m_vecVelocity
    local e_flags = enemy.m_fFlags or 0
    local in_air = (bit.band(e_flags, 1) == 0)
    local speed = U.vec_len2d(e_vel)
    if e_ang and math.max(45, math.abs(e_ang.x)) ~= 45 then
        return true
    end
    if in_air and math.max(240, speed) ~= 240 then
        return true
    end
    return false
end

function U.restore_rage_cache()
    if S.orig_hc ~= nil and R.hc_ref then R.hc_ref:set(S.orig_hc); S.orig_hc = nil end
    if S.orig_baim ~= nil and R.baim_ref then R.baim_ref:set(S.orig_baim); S.orig_baim = nil end
    if S.orig_sp ~= nil and R.safe_points then R.safe_points:set(S.orig_sp); S.orig_sp = nil end
    if S.orig_dmg ~= nil and R.dmg_ref then R.dmg_ref:set(S.orig_dmg); S.orig_dmg = nil end
end
events.round_start:set(function()
    S.enemy_phases, S.last_brute_time, S.last_miss_count_time = {}, {}, {}
    S.banned_sectors, S.sweet_spots, S.enemy_profiles = {}, {}, {}
    S.smooth_bones, S.last_pelvis = {}, nil
    S.active_phase, S.edge_dir, S.corner_hide_dir = 0, 0, 0
    S.peek_detected, S.enemy_peeking, S.peek_break_ticks = false, false, 0
    S.lc_break_cycle, S.last_move_dir, S.strafe_twist_ticks = 0, 0, 0
    S.safehead_active, S.fake_flick_active, S.defensive_active = false, false, false
    S.was_in_air, S.land_ticks, S.post_shot_ticks, S.hold_ticks = false, 0, 0, 0
    S.dodge_ticks, S.current_roll, S.last_rage_target = 0, 0, nil
    S.backstab_active, S.defuse_active, S.round_ended = false, false, false
    S.defensive_ticks, S.warp_peek_ticks = 0, 0
    S.lby_cycle, S.threat_count, S.group_aversion_side, S.flank_yaw_offset = -1, 0, 0, 0
    U.restore_rage_cache()
end)

events.round_end:set(function() S.round_ended = true end)

events.player_hurt:set(function(e)
    if not M.enable_sw:get() then return end
    local lp = entity.get_local_player()
    if not lp or not lp:is_alive() then return end
    local victim, attacker = entity.get(e.userid, true), entity.get(e.attacker, true)
    if victim and victim == lp and attacker and attacker:is_enemy() then
        S.taken_hits = S.taken_hits + 1
        local idx = attacker:get_index()
        local prof = U.get_enemy_profile(idx)
        prof.hits = prof.hits + 1
        local hg = e.hitgroup or 0
        if hg == 1 then
            S.banned_sectors[idx] = {side = S.final_invert_state, yaw = S.last_final_yaw, expire = globals.curtime + 16.0}
        end
        if M.brute_sw:get() then
            local step = (hg == 1) and 21 or ((hg == 2 or hg == 3) and 11 or 4)
            U.trigger_enemy_brute(attacker, step, true)
        end
    elseif attacker and attacker == lp and victim and victim:is_enemy() then
        local v_idx = victim:get_index()
        local prof = U.get_enemy_profile(v_idx)
        prof.rage_misses = 0
        prof.last_shot_time = 0
    end
end)

events.weapon_fire:set(function(e)
    if not M.enable_sw:get() then return end
    local lp = entity.get_local_player()
    if not lp or not lp:is_alive() then return end
    local shooter = entity.get(e.userid, true)
    if shooter and shooter == lp then
        S.post_shot_ticks = 10
        if S.last_rage_target and S.last_rage_target:is_alive() then
            local t_idx = S.last_rage_target:get_index()
            local prof = U.get_enemy_profile(t_idx)
            if prof.last_shot_time ~= 0 and math.max(0, globals.curtime - prof.last_shot_time - 0.12) ~= 0 then
                prof.rage_misses = prof.rage_misses + 1
            end
            prof.last_shot_time = globals.curtime
        end
        return
    end
    if M.brute_sw:get() and shooter and shooter:is_enemy() and shooter:is_alive() then
        local lp_eye, sh_eye = lp:get_eye_position(), shooter:get_eye_position()
        if lp_eye and sh_eye and math.min(2500, U.vec_dist(lp_eye, sh_eye)) == U.vec_dist(lp_eye, sh_eye) then
            U.trigger_enemy_brute(shooter, 1)
        end
    end
end)

events.bullet_impact:set(function(e)
    if not M.enable_sw:get() then return end
    local lp = entity.get_local_player()
    if not lp or not lp:is_alive() then return end
    local shooter = entity.get(e.userid, true)
    if shooter and shooter:is_enemy() and shooter:is_alive() then
        local shoot_pos, head_pos = shooter:get_eye_position(), lp:get_hitbox_position(0)
        if head_pos and shoot_pos then
            local d, cross_z = U.dist_to_segment(head_pos, shoot_pos, vector(e.x, e.y, e.z))
            if math.min(M.miss_radius_sl:get(), d) == d then
                local idx = shooter:get_index()
                local prof = U.get_enemy_profile(idx)
                prof.misses = prof.misses + 1
                S.sweet_spots[idx] = {side = S.final_invert_state, yaw = S.last_final_yaw, expire = globals.curtime + 14.0}
                if M.brute_sw:get() then U.trigger_enemy_brute(shooter, 3) end
                if M.bullet_dodge_sw:get() then
                    S.dodge_ticks = 9
                    S.dodge_side = (math.max(0, cross_z) ~= 0) and -1 or 1
                    S.defensive_ticks = math.max(S.defensive_ticks, 7)
                end
                if math.max(0, globals.curtime - (S.last_miss_count_time[idx] or 0) - 0.25) ~= 0 then
                    S.dodged_shots = S.dodged_shots + 1
                    S.last_miss_count_time[idx] = globals.curtime
                end
            end
        end
    end
end)
function U.update_rage_assist(on_ground, hp, target_enemy, wep_cls)
    if not R.dmg_ref then
        R.dmg_ref = U.safe_find("Aimbot", "Ragebot", "Selection", "Minimum Damage") or U.safe_find("Aimbot", "Ragebot", "Accuracy", "Minimum Damage")
    end
    S.last_rage_target = target_enemy
    local t_prof = (target_enemy and target_enemy:is_alive()) and U.get_enemy_profile(target_enemy:get_index()) or nil
    local enemy_def = (target_enemy and target_enemy:is_alive()) and U.analyze_enemy_exploit(target_enemy) or false
    if t_prof then t_prof.is_defensive = enemy_def end

    if M.smart_safepoint_sw:get() and R.safe_points then
        if S.orig_sp == nil then S.orig_sp = R.safe_points:get() end
        local miss_force = t_prof and (math.max(1, t_prof.rage_misses) ~= 1)
        local force_sp = (not on_ground) or (math.min(55, hp) == hp) or (S.enemy_wep_type == "AUTO") or miss_force or enemy_def
        R.safe_points:set(force_sp and "Force" or S.orig_sp)
    elseif S.orig_sp ~= nil and R.safe_points then
        R.safe_points:set(S.orig_sp); S.orig_sp = nil
    end

    if M.jumpscout_hc_sw:get() and R.hc_ref then
        if string.find(wep_cls, "SSG08") and not on_ground then
            if S.orig_hc == nil then S.orig_hc = R.hc_ref:get() end
            R.hc_ref:set(M.jumpscout_hc_sl:get())
        elseif S.orig_hc ~= nil then
            R.hc_ref:set(S.orig_hc); S.orig_hc = nil
        end
    end

    if M.lethal_baim_sw:get() and R.baim_ref then
        if target_enemy and target_enemy:is_alive() then
            if S.orig_baim == nil then S.orig_baim = R.baim_ref:get() end
            local e_hp = target_enemy.m_iHealth or 100
            local miss_baim = t_prof and (math.max(2, t_prof.rage_misses) ~= 2)
            local force_baim = (math.min(68, e_hp) == e_hp) or miss_baim or (enemy_def and math.min(85, e_hp) == e_hp)
            R.baim_ref:set(force_baim and "Force" or S.orig_baim)
        elseif S.orig_baim ~= nil then
            R.baim_ref:set(S.orig_baim); S.orig_baim = nil
        end
    end

    if M.lethal_baim_sw:get() and R.dmg_ref then
        if target_enemy and target_enemy:is_alive() then
            local e_hp = target_enemy.m_iHealth or 100
            if math.min(45, e_hp) == e_hp and not string.find(wep_cls, "AWP") then
                if S.orig_dmg == nil then S.orig_dmg = R.dmg_ref:get() end
                R.dmg_ref:set(math.max(5, e_hp + 2))
            elseif S.orig_dmg ~= nil then
                R.dmg_ref:set(S.orig_dmg); S.orig_dmg = nil
            end
        elseif S.orig_dmg ~= nil then
            R.dmg_ref:set(S.orig_dmg); S.orig_dmg = nil
        end
    end
end

function U.update_state_and_fl(cmd, lp, flags, on_ground, is_ducking, speed, hp, target_enemy, wep_cls)
    local was_peek = S.peek_detected
    S.peek_detected = (math.max(16, speed) ~= 16) and U.check_early_peek(lp, target_enemy) or false
    if S.peek_detected and not was_peek then
        S.peek_break_ticks, S.defensive_ticks, S.warp_peek_ticks = 6, 11, 5
        if target_enemy then U.trigger_enemy_brute(target_enemy, 2) end
    end
    local was_e_peek = S.enemy_peeking
    S.enemy_peeking = M.enemy_peek_sw:get() and U.check_enemy_peeking_us(lp, target_enemy) or false
    if S.enemy_peeking and not was_e_peek then
        S.peek_break_ticks, S.defensive_ticks = 6, 11
        if target_enemy then U.trigger_enemy_brute(target_enemy, 2) end
    end

    S.defuse_active = M.defuse_aa_sw:get() and cmd.in_use
    if S.defuse_active then S.current_state = "Use / Defuse"
    elseif not on_ground then S.current_state = is_ducking and "Air-Duck" or "Air"
    elseif S.peek_detected or S.enemy_peeking then S.current_state = "Peek / Warp"
    elseif is_ducking then S.current_state = (math.max(5, speed) ~= 5) and "Duck-Move" or "Duck"
    elseif R.slow_walk and R.slow_walk:get() then S.current_state = "Slow Walk"
    elseif math.max(5, speed) ~= 5 then S.current_state = "Moving"
    else S.current_state = "Standing" end

    if S.current_state == "Standing" then
        if S.stand_start_time == 0 then S.stand_start_time, S.lby_cycle = globals.curtime, -1 end
    else
        S.stand_start_time, S.lby_cycle = 0, -1
    end

    if M.adaptive_strafe_sw:get() and R.strafe_smooth then
        R.strafe_smooth:set((not on_ground) and ((math.max(260, speed) ~= 260) and 20 or 42) or 35)
    end
    U.update_rage_assist(on_ground, hp, target_enemy, wep_cls)

    local exploit_active = ((R.dt_ref and R.dt_ref:get()) or (R.hs_ref and R.hs_ref:get())) and true or false
    local def_mode = M.defensive_mode_cb:get()
    S.defensive_active = false
    if exploit_active and def_mode ~= "Off" and not S.defuse_active then
        local trigger_def = (S.defensive_ticks ~= 0) or (S.current_state == "Peek / Warp") or (S.land_ticks ~= 0) or (S.dodge_ticks ~= 0)
        if def_mode == "Always In Air/Move" and (not on_ground or math.max(15, speed) ~= 15) then trigger_def = true end
        if trigger_def then
            S.defensive_active = true
            if cmd.force_defensive ~= nil then cmd.force_defensive = true end
        end
    end

    if R.pitch_ref then
        if S.defensive_active and cmd.choked_commands ~= 0 then
            local p_mode = M.defensive_pitch_cb:get()
            if p_mode == "Zero-Meta (0°)" then R.pitch_ref:set("Zero")
            elseif p_mode == "Up-Flick (-89°)" then R.pitch_ref:set("Up")
            else R.pitch_ref:set((S.tick_counter % 3 == 0) and "Up" or "Zero") end
        else
            R.pitch_ref:set("Down")
        end
    end

    local bt_mode = M.anti_bt_mode_cb:get()
    local cur_dir = (cmd.sidemove ~= 0) and ((math.max(0, cmd.sidemove) ~= 0) and 1 or -1) or 0
    if cur_dir ~= 0 and cur_dir ~= S.last_move_dir then
        S.peek_break_ticks, S.strafe_twist_ticks, S.last_move_dir = 5, 6, cur_dir
    end
    if bt_mode ~= "Off" and R.fl_limit_ref and not exploit_active then
        local target_fl = 2
        if bt_mode == "Zero-Backtrack (Strict Low Choke)" then
            if S.peek_break_ticks ~= 0 or S.current_state == "Peek / Warp" or S.enemy_peeking then target_fl = 1
            elseif not on_ground then target_fl = (S.tick_counter % 4 == 0) and 1 or 6
            elseif math.max(10, speed) ~= 10 then target_fl = (S.tick_counter % 5 == 0) and 1 or 4 end
        else
            S.lc_break_cycle = (S.lc_break_cycle + 1) % 6
            if S.peek_break_ticks ~= 0 or S.lc_break_cycle == 0 then target_fl = 1
            else target_fl = (not on_ground or S.current_state == "Peek / Warp") and 14 or 12 end
        end
        R.fl_limit_ref:set(target_fl)
    end
    return exploit_active
end
function U.compute_aa_angles(cmd, lp, cfg, on_ground, vel, target_enemy, enemy_dist, active_ban, active_sweet, exploit_active)
    local cur_rhythm = S.rhythm_tables[S.rhythm_set] or S.rhythm_tables[1]
    local should_flip = false
    if cmd.choked_commands == 0 then
        S.packet_counter = S.packet_counter + 1
        local safe_idx = ((S.rhythm_idx - 1) % #cur_rhythm) + 1
        if math.max(cur_rhythm[safe_idx], S.packet_counter) == S.packet_counter then
            should_flip, S.packet_counter = true, 0
            S.rhythm_idx = (safe_idx % #cur_rhythm) + 1
            if S.rhythm_idx == 1 then S.rhythm_set = (S.rhythm_set % #S.rhythm_tables) + 1 end
        end
    end

    if should_flip then
        S.jitter_step = (S.jitter_step + 1) % 16
        S.jitter_side = (S.jitter_step % 2 == 0) and 1 or -1
        S.hold_ticks = 0
        if S.tick_counter % 3 == 0 then S.slow_side = -S.slow_side end
        S.edge_dir = M.edge_sw:get() and U.get_edge_direction(lp, target_enemy) or 0
        if U.get_8point_exposure then
            S.corner_hide_dir = M.corner_guard_sw:get() and U.get_8point_exposure(lp, target_enemy) or 0
        elseif U.get_4point_head_exposure then
            S.corner_hide_dir = M.corner_guard_sw:get() and U.get_4point_head_exposure(lp, target_enemy) or 0
        end
    else
        S.hold_ticks = S.hold_ticks + 1
    end

    if M.flank_pivot_sw:get() and S.group_aversion_side ~= 0 and not S.defuse_active then S.jitter_side = S.group_aversion_side end
    local invert_side = (math.max(0, S.jitter_side) ~= 0)
    if M.choke_inv_sw:get() and cmd.choked_commands ~= 0 and not S.defuse_active and not cmd.in_attack then invert_side = not invert_side end

    local ban_shift = 0
    if active_ban and not S.defuse_active then
        invert_side, ban_shift = not active_ban.side, ((not active_ban.side) and 1 or -1) * 24
    elseif active_sweet and not S.defuse_active and S.active_phase == 0 then
        invert_side = active_sweet.side
    end

    local base_yaw = invert_side and cfg.right:get() or cfg.left:get()
    local jit_val = cfg.jitter:get() * (invert_side and 1 or -1)
    local breathe_wave = math.sin(globals.curtime * 5.2) * 6.0
    local f_limit = math.max(16, math.min(58, cfg.fake:get() + breathe_wave))

    if S.dodge_ticks ~= 0 and not S.defuse_active then
        invert_side, base_yaw, f_limit = (S.dodge_side == 1), base_yaw + (S.dodge_side * 26), 58
    end
    if M.dist_adapt_sw:get() and target_enemy and not S.defuse_active then
        if math.max(450, enemy_dist) == 450 then jit_val, f_limit = jit_val * 1.18, 58
        elseif math.min(1100, enemy_dist) == 1100 then jit_val = jit_val * 0.80 end
    end
    if M.vel_antires_sw:get() and vel and target_enemy and not S.defuse_active then
        if math.max(30, U.vec_len2d(vel)) ~= 30 then
            local eye_pos, e_eye = lp:get_eye_position(), target_enemy:get_eye_position()
            if eye_pos and e_eye then
                local move_rel = U.normalize_yaw(math.deg(math.atan2(vel.y, vel.x)) - math.deg(math.atan2(e_eye.y - eye_pos.y, e_eye.x - eye_pos.x)))
                base_yaw = base_yaw - (math.sin(math.rad(move_rel)) * 14)
                if cmd.choked_commands == 0 and S.tick_counter % 3 == 0 then invert_side = not invert_side end
            end
        end
    end
    if S.current_state == "Standing" and M.lby_break_sw:get() and on_ground and not cmd.in_attack then
        local stand_dur = math.max(0, globals.curtime - S.stand_start_time)
        local cur_cycle = math.floor(stand_dur / 1.05)
        if cur_cycle ~= S.lby_cycle then S.lby_cycle, S.lby_side = cur_cycle, -S.lby_side end
        if math.max(0, (stand_dur % 1.05) - 0.96) ~= 0 then invert_side, f_limit = (S.lby_side == 1), 58 end
    end
    if M.wep_adapt_sw:get() and not S.defuse_active then
        if S.enemy_wep_type == "SCOUT" or S.enemy_wep_type == "AWP" then jit_val = jit_val * 0.84
        elseif S.enemy_wep_type == "AUTO" then f_limit = math.max(f_limit, 55) end
    end
    if exploit_active and S.current_state ~= "Peek / Warp" and S.current_state ~= "Air-Duck" then
        jit_val, f_limit = jit_val * 0.72, math.max(36, f_limit)
    end
    local phase_shift = 0
    if M.brute_sw:get() and not S.defuse_active then
        base_yaw, jit_val, f_limit, invert_side, phase_shift = U.apply_brute_phase(S.active_phase, base_yaw, jit_val, f_limit, invert_side)
    end
    return base_yaw, jit_val, f_limit, invert_side, ban_shift, phase_shift
end

function U.finalize_aa(cmd, cfg, on_ground, vel, wep, target_enemy, enemy_dist, active_ban, active_sweet, exploit_active)
    local base_yaw, jit_val, f_limit, invert_side, ban_shift, phase_shift = U.compute_aa_angles(cmd, entity.get_local_player(), cfg, on_ground, vel, target_enemy, enemy_dist, active_ban, active_sweet, exploit_active)
    local chaos_shift = (M.lorenz_chaos_sw:get() and not S.defuse_active) and U.step_lorenz_chebyshev() or 0
    local anti_static_shift = (M.anti_static_sw:get() and not S.defuse_active) and (((S.tick_counter % 2 == 0) and 6 or -6) + chaos_shift) or 0
    local strafe_shift = (M.strafe_twist_sw:get() and S.strafe_twist_ticks ~= 0 and not S.defuse_active) and (((S.strafe_twist_ticks % 2 == 0) and 1 or -1) * 21) or 0
    if strafe_shift ~= 0 then invert_side = not invert_side end
    local flank_shift = (M.flank_pivot_sw:get() and not S.defuse_active) and (S.flank_yaw_offset * 0.70) or 0
    local edge_shift = 0
    if S.corner_hide_dir ~= 0 then edge_shift, invert_side = S.corner_hide_dir * 24, (S.corner_hide_dir == 1)
    elseif S.edge_dir ~= 0 and S.current_state ~= "Peek / Warp" then edge_shift, invert_side = S.edge_dir * 20, (S.edge_dir == 1) end
    local vz, sh_mode = vel and math.abs(vel.z) or 0, M.safehead_mode_cb:get()
    local is_landing_now = M.land_guard_sw:get() and (S.land_ticks ~= 0)
    S.safehead_active, S.safehead_reason = false, ""
    if sh_mode ~= "Off" and not S.defuse_active then
        local is_sniper = (S.enemy_wep_type == "SCOUT" or S.enemy_wep_type == "AWP")
        if sh_mode == "Aggressive Lock (All States)" then S.safehead_active, S.safehead_reason = true, "SOVEREIGN LOCK"
        elseif M.warp_peek_sw:get() and S.warp_peek_ticks ~= 0 then S.safehead_active, S.safehead_reason = true, "WARP-PEEK"
        elseif is_landing_now then S.safehead_active, S.safehead_reason = true, "LAND-TWIST"
        elseif S.current_state == "Air-Duck" then S.safehead_active, S.safehead_reason = true, "AIR-DUCK"
        elseif (not on_ground) and ((math.min(82, vz) == vz) or is_sniper) then S.safehead_active, S.safehead_reason = true, "APEX-SHIELD"
        elseif (S.corner_hide_dir ~= 0 or S.edge_dir ~= 0) and is_sniper then S.safehead_active, S.safehead_reason = true, "8PT-COVER" end

        if S.safehead_active then
            local breath = M.safehead_breath_sw:get() and (math.sin(globals.curtime * 6.5) * 5.5) or 0
            f_limit = math.min(f_limit, math.max(14, math.min(32, M.safehead_delta_sl:get() + breath)))
            jit_val, phase_shift, anti_static_shift = jit_val * 0.20, phase_shift * 0.22, ((S.tick_counter % 2 == 0) and 4 or -4)
            if is_landing_now then invert_side = (S.land_ticks % 4 == 0) or (S.land_ticks % 4 == 1); edge_shift = edge_shift + ((invert_side and 1 or -1) * 16)
            elseif S.corner_hide_dir ~= 0 then invert_side, edge_shift = (S.corner_hide_dir == 1), S.corner_hide_dir * 20
            elseif S.edge_dir ~= 0 then invert_side, edge_shift = (S.edge_dir == 1), S.edge_dir * 18 end
        end
    end

    if S.baim_risk and not S.safehead_active and not S.defuse_active then f_limit, phase_shift = 58, phase_shift + (16 * S.slow_side) end
    local manual_mode = M.manual_cb:get()
    local manual_yaw = (manual_mode == "Left") and -90 or ((manual_mode == "Right") and 90 or ((manual_mode == "Forward") and 180 or 0))
    if manual_mode ~= "Off" then edge_shift = 0 end

    local is_reloading, next_atk = wep and wep.m_bInReload, wep and wep.m_flNextPrimaryAttack or 0
    local is_firing_tick = cmd.in_attack and not is_reloading and (math.max(0, next_atk - globals.curtime) == 0)
    local onshot_flick = 0
    if is_firing_tick then
        S.post_shot_ticks, jit_val, anti_static_shift = 10, 0, 0
        if M.anti_backshoot_sw:get() then
            if math.max(0, 11 - cmd.choked_commands) ~= 0 then cmd.send_packet = false end
            invert_side, f_limit, onshot_flick = not invert_side, 58, 48 * ((not invert_side) and 1 or -1)
        end
    end

    local post_shot_active = M.anti_backshoot_sw:get() and (not is_firing_tick) and (is_reloading or (S.post_shot_ticks ~= 0))
    if post_shot_active and not S.defuse_active then
        f_limit, jit_val, invert_side = 58, jit_val * 0.18, (S.post_shot_ticks % 2 == 0)
        onshot_flick = 52 * (invert_side and 1 or -1)
    end

    S.fake_flick_active = false
    local fake_flick_yaw = 0
    if M.fake_flick_sw:get() and not S.defuse_active and not is_firing_tick and not post_shot_active and manual_mode == "Off" then
        if (S.tick_counter % 15 == 0) and cmd.choked_commands == 0 then S.fake_flick_active, fake_flick_yaw, f_limit = true, 180, 58 end
    end

    local roll_mode, target_roll = M.roll_lean_cb:get(), 0
    if roll_mode ~= "Off" and on_ground and not exploit_active and not is_firing_tick and not S.defuse_active then
        if roll_mode == "Dynamic Inverse" or math.min(95, U.vec_len2d(vel)) == U.vec_len2d(vel) then
            target_roll = (invert_side and 1 or -1) * M.roll_angle_sl:get()
        end
    end
    S.current_roll = target_roll
    if R.roll_ref then
        local r_val = R.roll_ref:get()
        if type(r_val) == "boolean" then R.roll_ref:set(target_roll ~= 0)
        elseif type(r_val) == "number" then R.roll_ref:set(target_roll) end
    end
    if R.roll_slider and type(R.roll_slider:get()) == "number" then R.roll_slider:set(target_roll) end

    local micro = (S.safehead_active or is_firing_tick) and 0 or math.random(-2, 2)
    local raw_yaw = manual_yaw + base_yaw + (jit_val * 0.5) + phase_shift + ban_shift + edge_shift + strafe_shift + flank_shift + onshot_flick + anti_static_shift + fake_flick_yaw + micro
    if S.defuse_active then raw_yaw = base_yaw + (jit_val * 0.5) end

    local final_yaw = math.floor(U.normalize_yaw(raw_yaw))
    if active_ban and not S.defuse_active and math.min(18, math.abs(U.normalize_yaw(final_yaw - active_ban.yaw))) == math.abs(U.normalize_yaw(final_yaw - active_ban.yaw)) then
        final_yaw = math.floor(U.normalize_yaw(final_yaw + (invert_side and 28 or -28)))
    end

    S.final_invert_state, S.last_final_yaw = invert_side, final_yaw
    if R.yaw_offset then R.yaw_offset:set(final_yaw) end
    if R.fake_limit then R.fake_limit:set(math.floor(f_limit)) end
    if R.body_inverter then R.body_inverter:set(invert_side) end
end
events.createmove:set(function(cmd)
    if not M.enable_sw:get() then U.restore_rage_cache(); return end
    local lp = entity.get_local_player()
    if not lp or not lp:is_alive() then U.restore_rage_cache(); return end
    if R.yaw_mod then R.yaw_mod:set("Disabled") end
    if R.body_yaw and R.body_yaw:get() == "Off" then R.body_yaw:set("Static") end

    S.tick_counter = S.tick_counter + 1
    local flags = lp.m_fFlags or 0
    local on_ground, is_ducking = (bit.band(flags, 1) == 1), (bit.band(flags, 2) ~= 0)
    local vel, hp = lp.m_vecVelocity, lp.m_iHealth or 100
    local speed = U.vec_len2d(vel)
    local wep = lp:get_player_weapon()
    local wep_cls = wep and (wep:get_classname() or "") or ""

    if M.auto_hs_sw:get() and R.hs_ref and R.dt_ref then
        local is_scout = (string.find(wep_cls, "SSG08") ~= nil)
        if is_scout and not R.hs_ref:get() then R.dt_ref:set(false); R.hs_ref:set(true)
        elseif not is_scout and M.exploit_mode_cb:get() == "Double Tap (Defensive & Warp)" and not R.dt_ref:get() then R.hs_ref:set(false); R.dt_ref:set(true) end
    end

    if not on_ground then S.was_in_air = true
    elseif S.was_in_air then S.was_in_air, S.land_ticks = false, 16 end
    if S.land_ticks ~= 0 then S.land_ticks = S.land_ticks - 1 end
    if S.post_shot_ticks ~= 0 then S.post_shot_ticks = S.post_shot_ticks - 1 end
    if S.peek_break_ticks ~= 0 then S.peek_break_ticks = S.peek_break_ticks - 1 end
    if S.strafe_twist_ticks ~= 0 then S.strafe_twist_ticks = S.strafe_twist_ticks - 1 end
    if S.defensive_ticks ~= 0 then S.defensive_ticks = S.defensive_ticks - 1 end
    if S.warp_peek_ticks ~= 0 then S.warp_peek_ticks = S.warp_peek_ticks - 1 end
    if S.dodge_ticks ~= 0 then S.dodge_ticks = S.dodge_ticks - 1 end
    if S.round_ended and math.max(25, speed) ~= 25 then S.round_ended = false end

    if bit.band(flags, 64) ~= 0 and M.freezetime_spin_sw:get() then
        S.freeze_spin = U.normalize_yaw(S.freeze_spin + 35)
        if R.yaw_offset then R.yaw_offset:set(math.floor(S.freeze_spin)) end
        return
    end
    if S.round_ended and M.round_end_spin_sw:get() then
        S.end_spin_angle = U.normalize_yaw(S.end_spin_angle + 42)
        if R.yaw_offset then R.yaw_offset:set(math.floor(S.end_spin_angle)) end
        return
    end

    local scan_fn = U.analyze_threats_full or U.analyze_threats
    local target_enemy, enemy_dist, vis, side, flank = scan_fn(lp)
    S.threat_count, S.group_aversion_side, S.flank_yaw_offset = vis, side, flank

    local active_ban, active_sweet = nil, nil
    if target_enemy and target_enemy:is_alive() then
        local e_idx = target_enemy:get_index()
        S.enemy_wep_type = U.analyze_enemy_weapon(target_enemy)
        local key = e_idx .. "_" .. S.enemy_wep_type
        if (S.enemy_phases[key] or 0) ~= 0 and math.max(0, globals.curtime - (S.last_brute_time[key] or 0) - 8.5) ~= 0 then S.enemy_phases[key] = 0 end
        S.active_phase, S.target_name = S.enemy_phases[key] or 0, target_enemy:get_name() or "ENEMY"
        local ban = S.banned_sectors[e_idx]
        if ban and math.max(0, ban.expire - globals.curtime) ~= 0 then active_ban = ban end
        local sw = S.sweet_spots and S.sweet_spots[e_idx]
        if sw and math.max(0, sw.expire - globals.curtime) ~= 0 then active_sweet = sw end
    else
        S.target_name, S.edge_dir, S.corner_hide_dir, target_enemy, enemy_dist, S.enemy_wep_type = "NONE", 0, 0, nil, 99999, "NONE"
    end

    local exploit_active = U.update_state_and_fl(cmd, lp, flags, on_ground, is_ducking, speed, hp, target_enemy, wep_cls)
    local cfg = M.presets[S.current_state]
    if not cfg then return end

    S.backstab_active = M.backstab_sw:get() and (S.enemy_wep_type == "KNIFE") and (math.max(220, enemy_dist) ~= enemy_dist)
    S.baim_risk = M.antibaim_sw:get() and (math.min(M.antibaim_hp_sl:get(), hp) == hp)

    if S.backstab_active and not S.defuse_active then
        if R.at_targets and type(R.at_targets:get()) == "boolean" then R.at_targets:set(true) end
        if R.yaw_offset then R.yaw_offset:set(180) end
        if R.fake_limit then R.fake_limit:set(18) end
        S.last_final_yaw = 180
        return
    elseif R.at_targets and type(R.at_targets:get()) == "boolean" and not R.at_targets:get() then
        R.at_targets:set(true)
    end

    if M.leg_breaker_sw:get() and R.leg_move then
        if S.tick_counter % 8 == 0 then R.leg_move:set("Sliding")
        elseif S.tick_counter % 8 == 4 then R.leg_move:set("Default") end
    end
    U.finalize_aa(cmd, cfg, on_ground, vel, wep, target_enemy, enemy_dist, active_ban, active_sweet, exploit_active)
end)

function U.shade_color(col, factor, alpha_mult)
    return color(math.max(0, math.min(255, math.floor(col.r * factor))), math.max(0, math.min(255, math.floor(col.g * factor))), math.max(0, math.min(255, math.floor(col.b * factor))), math.max(0, math.min(255, math.floor(col.a * alpha_mult))))
end

function U.draw_smooth_capsule(s1, s2, r1, r2, base_col, alpha_base)
    local dx, dy = s2.x - s1.x, s2.y - s1.y
    local len = math.sqrt(dx * dx + dy * dy)
    if len == 0 then return end
    local nx, ny = -dy / len, dx / len
    local out_col = U.shade_color(base_col, 0.45, alpha_base * 0.9)
    render.poly(out_col, vector(s1.x + nx * (r1 + 1.2), s1.y + ny * (r1 + 1.2)), vector(s1.x - nx * (r1 + 1.2), s1.y - ny * (r1 + 1.2)), vector(s2.x - nx * (r2 + 1.2), s2.y - ny * (r2 + 1.2)), vector(s2.x + nx * (r2 + 1.2), s2.y + ny * (r2 + 1.2)))
    render.circle(s1, out_col, r1 + 1.2, 0, 1); render.circle(s2, out_col, r2 + 1.2, 0, 1)
    for _, l in ipairs({{1.00, 0.68, 1.00}, {0.72, 1.12, 0.90}, {0.38, 1.52, 0.78}}) do
        local sc, off_x, off_y = l[1], -nx * (r1 * (1 - l[1]) * 0.32), -ny * (r1 * (1 - l[1]) * 0.32)
        local c1, c2, cr1, cr2 = vector(s1.x + off_x, s1.y + off_y), vector(s2.x + off_x, s2.y + off_y), r1 * sc, r2 * sc
        local fill = U.shade_color(base_col, l[2], alpha_base * l[3])
        render.poly(fill, vector(c1.x + nx * cr1, c1.y + ny * cr1), vector(c1.x - nx * cr1, c1.y - ny * cr1), vector(c2.x - nx * cr2, c2.y - ny * cr2), vector(c2.x + nx * cr2, c2.y + ny * cr2))
        render.circle(c1, fill, cr1, 0, 1); render.circle(c2, fill, cr2, 0, 1)
    end
end

function U.draw_smooth_sphere(center, rad, base_col, alpha_base)
    render.circle(center, U.shade_color(base_col, 0.45, alpha_base * 0.95), rad + 1.4, 0, 1)
    for _, l in ipairs({{1.00, 0.68, 1.00, 0.00}, {0.74, 1.15, 0.90, -0.18}, {0.40, 1.58, 0.78, -0.32}}) do
        render.circle(vector(center.x + rad * l[4], center.y + rad * l[4]), U.shade_color(base_col, l[2], alpha_base * l[3]), rad * l[1], 0, 1)
    end
end

function U.draw_smooth_model(pts_map, base_col, is_fake)
    local a_mult = is_fake and 0.62 or 0.72
    local pelvis, chest, neck, head, l_foot = pts_map[2], pts_map[6], pts_map[1], pts_map[0], pts_map[11]
    local ref_scale = 1.0
    if head and l_foot then
        local sh, sf = render.world_to_screen(head), render.world_to_screen(l_foot)
        if sh and sf then ref_scale = math.max(0.55, math.min(2.2, math.abs(sf.y - sh.y) / 115.0)) end
    end
    for _, lb in ipairs({{7, 9, 7.2, 6.2}, {9, 11, 6.2, 5.4}, {8, 10, 7.2, 6.2}, {10, 12, 6.2, 5.4}, {15, 16, 6.0, 5.2}, {16, 17, 5.2, 4.6}, {13, 14, 6.0, 5.2}, {14, 18, 5.2, 4.6}}) do
        if pts_map[lb[1]] and pts_map[lb[2]] then
            local s1, s2 = render.world_to_screen(pts_map[lb[1]]), render.world_to_screen(pts_map[lb[2]])
            if s1 and s2 then U.draw_smooth_capsule(s1, s2, lb[3] * ref_scale, lb[4] * ref_scale, base_col, a_mult) end
        end
    end
    if pelvis and chest then
        local sp, sc = render.world_to_screen(pelvis), render.world_to_screen(chest)
        if sp and sc then U.draw_smooth_capsule(sp, sc, 11.5 * ref_scale, 13.0 * ref_scale, base_col, a_mult * 1.05) end
    end
    if head and neck then
        local sh = render.world_to_screen(head)
        if sh then U.draw_smooth_sphere(sh, math.max(9.0, math.min(28, 13.5 * ref_scale)), base_col, a_mult * 1.12) end
    end
end
events.render:set(function()
    if not M.enable_sw:get() then return end
    local lp = entity.get_local_player()
    if not lp or not lp:is_alive() then return end

    local col, vis_mode = M.accent_col:get(), M.vis_mode_cb:get()
    local f_deg = R.fake_limit and R.fake_limit:get() or 58
    local is_light = (M.hud_theme_cb:get() == "Light Glass (Neverlose)")
    local op = M.hud_alpha_sl:get() / 100
    local nl_bg = is_light and color(242, 245, 250, math.floor(235 * op)) or color(13, 16, 24, math.floor(235 * op))
    local nl_header = is_light and color(252, 253, 255, math.floor(245 * op)) or color(19, 24, 36, math.floor(245 * op))
    local nl_border = is_light and color(195, 205, 220, math.floor(210 * op)) or color(48, 64, 92, math.floor(195 * op))
    local nl_sheen = is_light and color(255, 255, 255, math.floor(140 * op)) or color(255, 255, 255, math.floor(24 * op))
    local nl_text = is_light and color(24, 28, 38, 245) or color(236, 242, 252, 245)
    local nl_muted = is_light and color(95, 108, 128, 230) or color(145, 165, 195, 225)
    local nl_bar_bg = is_light and color(212, 218, 228, math.floor(220 * op)) or color(26, 34, 50, math.floor(220 * op))

    if vis_mode ~= "Off" then
        local pelvis = lp:get_hitbox_position(2)
        if pelvis then
            if S.last_pelvis and math.max(150, U.vec_dist(pelvis, S.last_pelvis)) ~= 150 then S.smooth_bones = {} end
            S.last_pelvis = pelvis
            local target_fake = U.normalize_yaw(-f_deg * (S.final_invert_state and 1 or -1) * 2)
            local lerp = math.min(1, globals.frametime * 9.0)
            S.smooth_fake_angle = S.smooth_fake_angle + (target_fake - S.smooth_fake_angle) * lerp
            local rad = math.rad(S.smooth_fake_angle)
            local cos_a, sin_a, avg_pts, fake_pts = math.cos(rad), math.sin(rad), {}, {}

            for hb = 0, 18 do
                local raw_pt = lp:get_hitbox_position(hb)
                if raw_pt then
                    local rx, ry, rz = raw_pt.x - pelvis.x, raw_pt.y - pelvis.y, raw_pt.z - pelvis.z
                    local prev = S.smooth_bones[hb] or {x = rx, y = ry, z = rz}
                    prev.x, prev.y, prev.z = prev.x + (rx - prev.x) * lerp, prev.y + (ry - prev.y) * lerp, prev.z + (rz - prev.z) * lerp
                    S.smooth_bones[hb] = prev
                    avg_pts[hb] = vector(pelvis.x + prev.x, pelvis.y + prev.y, pelvis.z + prev.z)
                    fake_pts[hb] = vector(pelvis.x + (prev.x * cos_a - prev.y * sin_a), pelvis.y + (prev.x * sin_a + prev.y * cos_a), avg_pts[hb].z)
                end
            end
            local r_col, f_col, show_fake = M.real_head_col:get(), M.fake_head_col:get(), M.fake_model_sw:get()
            if vis_mode == "Smooth 3D Capsule Man" then
                if show_fake then U.draw_smooth_model(fake_pts, f_col, true) end
                U.draw_smooth_model(avg_pts, r_col, false)
            elseif vis_mode == "3D Skeleton" then
                for _, pair in ipairs(S.bone_links) do
                    if avg_pts[pair[1]] and avg_pts[pair[2]] then
                        local s1, s2 = render.world_to_screen(avg_pts[pair[1]]), render.world_to_screen(avg_pts[pair[2]])
                        if s1 and s2 then render.line(s1, s2, r_col) end
                    end
                    if show_fake and fake_pts[pair[1]] and fake_pts[pair[2]] then
                        local fs1, fs2 = render.world_to_screen(fake_pts[pair[1]]), render.world_to_screen(fake_pts[pair[2]])
                        if fs1 and fs2 then render.line(fs1, fs2, f_col) end
                    end
                end
            elseif vis_mode == "3D Hitbox Capsules" then
                for hb = 0, 18 do
                    local rad_hb = (S.hitbox_radii[hb] or 3.0) * 1.6
                    if avg_pts[hb] then local sp = render.world_to_screen(avg_pts[hb]); if sp then render.circle_outline(sp, r_col, rad_hb, 0, 1, 1.5) end end
                    if show_fake and fake_pts[hb] then local fsp = render.world_to_screen(fake_pts[hb]); if fsp then render.circle_outline(fsp, f_col, rad_hb, 0, 1, 1.5) end end
                end
            end
        end
    end

    if not M.indicator_sw:get() then return end
    local center, manual_mode = render.screen_size() / 2, M.manual_cb:get()
    local l_act = (manual_mode == "Left") or (manual_mode == "Off" and not S.final_invert_state)
    local r_act = (manual_mode == "Right") or (manual_mode == "Off" and S.final_invert_state)

    render.rect(vector(center.x - 45, center.y - 7), vector(center.x - 29, center.y + 7), nl_bg, 3)
    render.rect_outline(vector(center.x - 45, center.y - 7), vector(center.x - 29, center.y + 7), l_act and col or nl_border, 3, 1)
    render.rect(vector(center.x + 29, center.y - 7), vector(center.x + 45, center.y + 7), nl_bg, 3)
    render.rect_outline(vector(center.x + 29, center.y - 7), vector(center.x + 45, center.y + 7), r_act and col or nl_border, 3, 1)
    render.poly(l_act and col or nl_muted, vector(center.x - 41, center.y), vector(center.x - 34, center.y - 4), vector(center.x - 34, center.y + 4))
    render.poly(r_act and col or nl_muted, vector(center.x + 41, center.y), vector(center.x + 34, center.y - 4), vector(center.x + 34, center.y + 4))

    S.anim_desync = S.anim_desync + ((f_deg / 58) - S.anim_desync) * math.min(1, globals.frametime * 14)
    local rows = {}
    local state_val = string.upper(S.current_state)
    if S.round_ended and M.round_end_spin_sw:get() then state_val = "ROUND SPIN"
    elseif S.backstab_active then state_val = "ANTI-KNIFE"
    elseif manual_mode ~= "Off" then state_val = "MAN: " .. string.upper(manual_mode) end
    table.insert(rows, {"STATE", state_val, nl_text})

    local total_shots = S.dodged_shots + S.taken_hits
    local dodge_pct = (total_shots ~= 0) and math.floor((S.dodged_shots / total_shots) * 100) or 100
    table.insert(rows, {"DODGE", dodge_pct .. "% (" .. S.dodged_shots .. "/" .. total_shots .. ")", is_light and color(22, 150, 95, 245) or color(95, 225, 165, 240)})
    if M.target_info_sw:get() and S.target_name ~= "NONE" then
        table.insert(rows, {"TARGET", string.upper(string.sub(S.target_name, 1, 8)) .. " [P:" .. S.active_phase .. "]", nl_text})
    end
    if S.dodge_ticks ~= 0 then table.insert(rows, {"DODGE-AI", "BULLET EVASION", color(255, 185, 65, 245)})
    elseif S.safehead_active then table.insert(rows, {"GUARD", S.safehead_reason, is_light and color(18, 135, 130, 245) or color(110, 235, 210, 245)}) end
    if S.current_roll ~= 0 then table.insert(rows, {"LEAN", math.abs(S.current_roll) .. "° ROLL", col}) end
    if R.dt_ref and R.dt_ref:get() then
        table.insert(rows, {"EXPLOIT", S.defensive_active and "DT [DEFENSIVE]" or "DOUBLE TAP", is_light and color(35, 155, 65, 245) or color(135, 245, 155, 240)})
    elseif R.hs_ref and R.hs_ref:get() then
        table.insert(rows, {"EXPLOIT", S.defensive_active and "HS [DEFENSIVE]" or "HIDE SHOTS", col})
    end
    if S.enemy_peeking then table.insert(rows, {"ALERT", "ENEMY PEEK", color(225, 65, 155, 245)})
    elseif S.baim_risk then table.insert(rows, {"ALERT", "BAIM RISK", color(225, 55, 55, 245)}) end

    local card_w, header_h, bar_area_h = 156, 20, 10
    local x1, y1 = center.x - (card_w * 0.5), center.y + 24
    local x2, y2 = center.x + (card_w * 0.5), y1 + header_h + bar_area_h + (#rows * 13) + 6

    render.rect(vector(x1, y1), vector(x2, y2), nl_bg, 5)
    render.rect(vector(x1, y1), vector(x2, y1 + header_h), nl_header, 5)
    render.line(vector(x1 + 2, y1 + 1), vector(x2 - 2, y1 + 1), nl_sheen)
    render.rect_outline(vector(x1, y1), vector(x2, y2), nl_border, 5, 1)
    render.circle(vector(x1 + 9, y1 + 10), col, 3, 0, 1)
    render.text(1, vector(x1 + 16, y1 + 10), nl_text, "l", "XO-YAW v45")
    render.text(1, vector(x2 - 7, y1 + 10), col, "r", math.floor(f_deg) .. "°")

    local bx1, by1, bx2 = x1 + 7, y1 + header_h + 3, x2 - 7
    render.rect(vector(bx1, by1), vector(bx2, by1 + 3), nl_bar_bg, 2)
    render.rect(vector(bx1, by1), vector(bx1 + ((bx2 - bx1) * S.anim_desync), by1 + 3), col, 2)

    local ry = by1 + 12
    for _, r in ipairs(rows) do
        render.text(1, vector(x1 + 7, ry), nl_muted, "l", r[1])
        render.text(1, vector(x2 - 7, ry), r[3], "r", r[2])
        ry = ry + 13
    end
end)
