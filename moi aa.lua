local grp_builder = ui.create("Rage", "State Builder (9 States)")
local grp_logic = ui.create("Rage", "Apex-Overlord v35.0 (AA Core)")
local grp_vis = ui.create("Rage", "3D Enemy View & Glass HUD")

local M = {}
local R = {}
local S = {
    jitter_step = 0, jitter_side = 1, slow_side = 1, lby_side = 1, lby_cycle = -1,
    tick_counter = 0, packet_counter = 0, freeze_spin = 0, end_spin_angle = 0,
    enemy_phases = {}, last_brute_time = {}, last_miss_count_time = {},
    banned_sectors = {},
    current_state = "Standing", active_phase = 0, anim_desync = 0,
    edge_dir = 0, corner_hide_dir = 0, kill_timer = 0,
    stand_start_time = 0, peek_detected = false, enemy_peeking = false,
    peek_break_ticks = 0, lc_break_cycle = 0, last_move_dir = 0, strafe_twist_ticks = 0,
    safehead_active = false, safehead_reason = "", fake_flick_active = false,
    was_in_air = false, land_ticks = 0, post_shot_ticks = 0, hold_ticks = 0,
    baim_risk = false, backstab_active = false, defuse_active = false,
    round_ended = false, final_invert_state = false, last_final_yaw = 0,
    enemy_wep_type = "SCOUT", target_name = "NONE", dodged_shots = 0, taken_hits = 0,
    threat_count = 0, group_aversion_side = 0, flank_yaw_offset = 0,
    rhythm_tables = {
        {1, 4, 1, 2, 5, 1, 3, 2},
        {2, 1, 4, 1, 2, 1, 5, 3},
        {1, 3, 1, 5, 1, 2, 1, 4}
    },
    rhythm_set = 1,
    rhythm_idx = 1,
    smooth_bones = {}, smooth_fake_angle = 0,
    bone_links = {
        {0, 1}, {1, 6}, {6, 5}, {5, 4}, {4, 3}, {3, 2},
        {6, 15}, {15, 16}, {16, 17}, {6, 13}, {13, 14}, {14, 18},
        {2, 7}, {7, 9}, {9, 11}, {2, 8}, {8, 10}, {10, 12}
    },
    hitbox_radii = {
        [0] = 4.2, [1] = 3.5, [2] = 6.0, [3] = 5.8, [4] = 5.5, [5] = 6.2, [6] = 6.5,
        [7] = 3.2, [8] = 3.2, [9] = 2.8, [10] = 2.8, [11] = 2.4, [12] = 2.4,
        [13] = 2.6, [14] = 2.6, [15] = 2.4, [16] = 2.2, [17] = 2.4, [18] = 2.2
    }
}

local states = {
    "Standing", "Moving", "Slow Walk",
    "Air", "Air-Duck", "Duck",
    "Duck-Move", "Peek / Warp", "Use / Defuse"
}

local mode_preset_lists = {
    ["Double Tap (Teleport & Warp)"] = {
        "DT: Скаут и прыжки (Roll-Fix)",
        "DT: Пики от стен (Auto-Peek)",
        "DT: Паблик против авто / 1vX"
    },
    ["Hide Shots (Zero-Pitch Meta)"] = {
        "HS: Основной для скаута",
        "HS: Против сильных читов",
        "HS: От укрытий и пикселей"
    }
}

local dual_presets = {
    ["Double Tap (Teleport & Warp)"] = {
        ["DT: Скаут и прыжки (Roll-Fix)"] = {
            ["Standing"]     = {left = -20, right = 23, jitter = 26, fake = 36},
            ["Moving"]       = {left = -26, right = 29, jitter = 48, fake = 58},
            ["Slow Walk"]    = {left = -15, right = 18, jitter = 14, fake = 26},
            ["Air"]          = {left = -17, right = 20, jitter = 24, fake = 34},
            ["Air-Duck"]     = {left = -12, right = 15, jitter = 11, fake = 19},
            ["Duck"]         = {left = -17, right = 20, jitter = 18, fake = 30},
            ["Duck-Move"]    = {left = -22, right = 25, jitter = 34, fake = 48},
            ["Peek / Warp"]  = {left = -11, right = 14, jitter = 10, fake = 18},
            ["Use / Defuse"] = {left = -12, right = 12, jitter = 18, fake = 58},
            cfg = {anti_bt = "Zero-Backtrack (Strict Low Choke)", sh_delta = 17, fake_flick = false, auto_hs = false}
        },
        ["DT: Пики от стен (Auto-Peek)"] = {
            ["Standing"]     = {left = -18, right = 21, jitter = 24, fake = 34},
            ["Moving"]       = {left = -28, right = 31, jitter = 54, fake = 58},
            ["Slow Walk"]    = {left = -16, right = 19, jitter = 16, fake = 30},
            ["Air"]          = {left = -19, right = 22, jitter = 30, fake = 40},
            ["Air-Duck"]     = {left = -13, right = 16, jitter = 12, fake = 21},
            ["Duck"]         = {left = -19, right = 22, jitter = 22, fake = 34},
            ["Duck-Move"]    = {left = -24, right = 27, jitter = 40, fake = 54},
            ["Peek / Warp"]  = {left = -13, right = 16, jitter = 12, fake = 21},
            ["Use / Defuse"] = {left = -12, right = 12, jitter = 18, fake = 58},
            cfg = {anti_bt = "Zero-Backtrack (Strict Low Choke)", sh_delta = 18, fake_flick = true, auto_hs = false}
        },
        ["DT: Паблик против авто / 1vX"] = {
            ["Standing"]     = {left = -27, right = 30, jitter = 50, fake = 58},
            ["Moving"]       = {left = -31, right = 34, jitter = 58, fake = 58},
            ["Slow Walk"]    = {left = -19, right = 22, jitter = 20, fake = 58},
            ["Air"]          = {left = -24, right = 27, jitter = 50, fake = 58},
            ["Air-Duck"]     = {left = -15, right = 18, jitter = 14, fake = 25},
            ["Duck"]         = {left = -23, right = 26, jitter = 38, fake = 58},
            ["Duck-Move"]    = {left = -28, right = 31, jitter = 52, fake = 58},
            ["Peek / Warp"]  = {left = -14, right = 17, jitter = 14, fake = 24},
            ["Use / Defuse"] = {left = -12, right = 12, jitter = 18, fake = 58},
            cfg = {anti_bt = "Dynamic LC Breaker (14<->1)", sh_delta = 20, fake_flick = true, auto_hs = false}
        }
    },
    ["Hide Shots (Zero-Pitch Meta)"] = {
        ["HS: Основной для скаута"] = {
            ["Standing"]     = {left = -26, right = 29, jitter = 40, fake = 52},
            ["Moving"]       = {left = -30, right = 33, jitter = 56, fake = 58},
            ["Slow Walk"]    = {left = -17, right = 20, jitter = 18, fake = 34},
            ["Air"]          = {left = -22, right = 25, jitter = 38, fake = 48},
            ["Air-Duck"]     = {left = -14, right = 17, jitter = 13, fake = 22},
            ["Duck"]         = {left = -21, right = 24, jitter = 30, fake = 44},
            ["Duck-Move"]    = {left = -26, right = 29, jitter = 44, fake = 58},
            ["Peek / Warp"]  = {left = -15, right = 18, jitter = 14, fake = 24},
            ["Use / Defuse"] = {left = -12, right = 12, jitter = 18, fake = 58},
            cfg = {anti_bt = "Dynamic LC Breaker (14<->1)", sh_delta = 20, fake_flick = true, auto_hs = true}
        },
        ["HS: Против сильных читов"] = {
            ["Standing"]     = {left = -31, right = 34, jitter = 58, fake = 58},
            ["Moving"]       = {left = -34, right = 37, jitter = 58, fake = 58},
            ["Slow Walk"]    = {left = -21, right = 24, jitter = 26, fake = 58},
            ["Air"]          = {left = -27, right = 30, jitter = 56, fake = 58},
            ["Air-Duck"]     = {left = -16, right = 19, jitter = 16, fake = 26},
            ["Duck"]         = {left = -25, right = 28, jitter = 42, fake = 58},
            ["Duck-Move"]    = {left = -29, right = 32, jitter = 52, fake = 58},
            ["Peek / Warp"]  = {left = -16, right = 19, jitter = 16, fake = 25},
            ["Use / Defuse"] = {left = -12, right = 12, jitter = 18, fake = 58},
            cfg = {anti_bt = "Dynamic LC Breaker (14<->1)", sh_delta = 22, fake_flick = true, auto_hs = true}
        },
        ["HS: От укрытий и пикселей"] = {
            ["Standing"]     = {left = -15, right = 18, jitter = 15, fake = 25},
            ["Moving"]       = {left = -22, right = 25, jitter = 36, fake = 48},
            ["Slow Walk"]    = {left = -13, right = 16, jitter = 11, fake = 20},
            ["Air"]          = {left = -16, right = 19, jitter = 20, fake = 28},
            ["Air-Duck"]     = {left = -12, right = 14, jitter = 10, fake = 18},
            ["Duck"]         = {left = -14, right = 17, jitter = 12, fake = 22},
            ["Duck-Move"]    = {left = -19, right = 22, jitter = 26, fake = 38},
            ["Peek / Warp"]  = {left = -12, right = 14, jitter = 10, fake = 18},
            ["Use / Defuse"] = {left = -12, right = 12, jitter = 16, fake = 58},
            cfg = {anti_bt = "Zero-Backtrack (Strict Low Choke)", sh_delta = 16, fake_flick = false, auto_hs = true}
        }
    }
}

M.enable_sw = grp_builder:switch("Enable XO-YAW v35.0 Overlord", true)
M.exploit_mode_cb = grp_logic:combo("1. Active Exploit Mode", {
    "Double Tap (Teleport & Warp)",
    "Hide Shots (Zero-Pitch Meta)"
})
M.dt_preset_cb = grp_logic:combo("2. Situational Preset (DT)", mode_preset_lists["Double Tap (Teleport & Warp)"])
M.hs_preset_cb = grp_logic:combo("2. Situational Preset (HS)", mode_preset_lists["Hide Shots (Zero-Pitch Meta)"])
M.state_select = grp_builder:combo("Inspect / Fine-Tune State", states)

local init_d = dual_presets["Double Tap (Teleport & Warp)"]["DT: Скаут и прыжки (Roll-Fix)"]
M.presets = {}
for _, name in ipairs(states) do
    local d = init_d[name]
    M.presets[name] = {
        left   = grp_builder:slider(name .. " Left Yaw", -60, 60, d.left),
        right  = grp_builder:slider(name .. " Right Yaw", -60, 60, d.right),
        jitter = grp_builder:slider(name .. " Jitter", 0, 58, d.jitter),
        fake   = grp_builder:slider(name .. " Fake Limit", 0, 58, d.fake)
    }
end
M.manual_cb = grp_logic:combo("Manual Override", {"Off", "Left", "Right", "Forward"})
M.safehead_mode_cb = grp_logic:combo("Sovereign Safe-Head Engine", {"Ultra-Adaptive (5-Point + Apex)", "Aggressive Lock (All States)", "Off"})
M.safehead_delta_sl = grp_logic:slider("Safe-Head Base Delta", 14, 32, 17)
M.safehead_breath_sw = grp_logic:switch("Safe-Head Harmonic Breathing", true)
M.anti_bt_mode_cb = grp_logic:combo("Anti-Backtrack Protection", {"Zero-Backtrack (Strict Low Choke)", "Dynamic LC Breaker (14<->1)", "Off"})
M.anti_backshoot_sw = grp_logic:switch("Choked-Shot Hide (Anti-Backshoot)", true)
M.auto_hs_sw = grp_logic:switch("Auto Hide-Shots on Scout (No Pitch-Up)", false)
M.strafe_twist_sw = grp_logic:switch("Counter-Strafe Velocity Twist", true)
M.flank_pivot_sw = grp_logic:switch("Multi-Threat Flank Bisector Pivot", true)
M.ping_comp_sw = grp_logic:switch("Adaptive Ping & Tickbase Stabilizer", true)
M.chaos_rhythm_sw = grp_logic:switch("Multi-Harmonic Lorenz Chaos-Flip", true)
M.fake_flick_sw = grp_logic:switch("180° Fake-Flick Bait (Anti-Resolver)", false)
M.choke_inv_sw = grp_logic:switch("Choke-End Desync Twist", true)
M.brute_sw = grp_logic:switch("96-Phase Neural Memory Brute v3", true)
M.miss_radius_sl = grp_logic:slider("Bullet Miss Radius", 10, 75, 55)
M.land_guard_sw = grp_logic:switch("Post-Land Double Twist Guard", true)
M.lby_break_sw = grp_logic:switch("Pure-Angle LBY Timer Break", true)
M.anti_static_sw = grp_logic:switch("Roll-Safe Harmonic Micro-Twist", true)
M.corner_guard_sw = grp_logic:switch("5-Point 3D Head Exposure Guard", true)
M.wep_adapt_sw = grp_logic:switch("Enemy Weapon Adaptation", true)
M.enemy_peek_sw = grp_logic:switch("Enemy Peek React & Guard", true)
M.defuse_aa_sw = grp_logic:switch("Use / Defuse Legit-AA State", true)
M.backstab_sw = grp_logic:switch("Avoid Backstab (Anti-Knife)", true)
M.freezetime_spin_sw = grp_logic:switch("Freeze-Time Anti-Lock Spin", true)
M.round_end_spin_sw = grp_logic:switch("Round-End Spin", true)
M.antibaim_sw = grp_logic:switch("Anti-Baim Low HP Mode", true)
M.antibaim_hp_sl = grp_logic:slider("Anti-Baim HP Threshold", 20, 95, 65)
M.edge_sw = grp_logic:switch("3-Ray Auto-Edge", true)
M.leg_breaker_sw = grp_logic:switch("Smooth Leg Breaker", false)

M.indicator_sw = grp_vis:switch("Neverlose Glass Crosshair HUD", true)
M.accent_col = M.indicator_sw:color_picker(color(70, 150, 255, 255))
M.hud_theme_cb = grp_vis:combo("HUD Theme Style", {"Dark Glass (Neverlose)", "Light Glass (Neverlose)"})
M.hud_alpha_sl = grp_vis:slider("HUD Glass Opacity (%)", 30, 95, 65)
M.target_info_sw = grp_vis:switch("Show Active Target & Threats", true)
M.vis_mode_cb = grp_vis:combo("3D Enemy View Model", {"Smooth 3D Capsule Man", "3D Hitbox Capsules", "3D Skeleton", "Off"})
M.real_head_col = M.vis_mode_cb:color_picker(color(80, 225, 160, 210))
M.fake_model_sw = grp_vis:switch("Show Enemy-Visible Fake 3D Model", true)
M.fake_head_col = M.fake_model_sw:color_picker(color(70, 150, 255, 190))
M.vis_vectors_sw = grp_vis:switch("Show 3D Head Yaw Vectors & Link", true)

local reset_btn = grp_vis:button("Reset Dodge Stats & Memory", function()
    S.dodged_shots = 0
    S.taken_hits = 0
    S.banned_sectors = {}
    S.enemy_phases = {}
end)

local function safe_find(...)
    local ok, item = pcall(ui.find, ...)
    return ok and item or nil
end

R.yaw_offset = safe_find("Aimbot", "Anti Aim", "Angles", "Yaw", "Offset")
R.yaw_mod = safe_find("Aimbot", "Anti Aim", "Angles", "Yaw", "Modifier")
R.at_targets = safe_find("Aimbot", "Anti Aim", "Angles", "Yaw", "At Targets")
R.body_yaw = safe_find("Aimbot", "Anti Aim", "Angles", "Body Yaw")
R.body_inverter = safe_find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Inverter")
R.fake_limit = safe_find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Fake Limit")
R.fl_limit_ref = safe_find("Aimbot", "Anti Aim", "Fake Lag", "Limit")
R.leg_move = safe_find("Aimbot", "Anti Aim", "Misc", "Leg Movement")
R.slow_walk = safe_find("Aimbot", "Anti Aim", "Misc", "Slow Walk") or safe_find("Misc", "Main", "Movement", "Slow Walk")
R.dt_ref = safe_find("Aimbot", "Ragebot", "Main", "Double Tap")
R.hs_ref = safe_find("Aimbot", "Ragebot", "Main", "Hide Shots")

local function normalize_yaw(ang)
    if not ang then return 0 end
    return ((ang + 180) % 360) - 180
end

local function vec_dist(a, b)
    if not a or not b then return 99999 end
    local dx = a.x - b.x
    local dy = a.y - b.y
    local dz = (a.z or 0) - (b.z or 0)
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function vec_len2d(v)
    if not v then return 0 end
    return math.sqrt(v.x * v.x + v.y * v.y)
end

local function dist_to_segment(pt, v, w)
    if not pt or not v or not w then return 99999 end
    local vx = w.x - v.x
    local vy = w.y - v.y
    local vz = w.z - v.z
    local l2 = vx * vx + vy * vy + vz * vz
    if l2 == 0 then return vec_dist(pt, v) end
    local t = ((pt.x - v.x) * vx + (pt.y - v.y) * vy + (pt.z - v.z) * vz) / l2
    t = math.max(0, math.min(1, t))
    local proj = vector(v.x + t * vx, v.y + t * vy, v.z + t * vz)
    return vec_dist(pt, proj)
end

local function update_ui_visibility()
    local sel = M.state_select:get()
    for _, name in ipairs(states) do
        local vis = (name == sel)
        local p = M.presets[name]
        p.left:visibility(vis)
        p.right:visibility(vis)
        p.jitter:visibility(vis)
        p.fake:visibility(vis)
    end
    local is_hs = (M.exploit_mode_cb:get() == "Hide Shots (Zero-Pitch Meta)")
    M.dt_preset_cb:visibility(not is_hs)
    M.hs_preset_cb:visibility(is_hs)
end

local function apply_dual_config()
    local emode = M.exploit_mode_cb:get()
    local is_hs = (emode == "Hide Shots (Zero-Pitch Meta)")
    local pname = is_hs and M.hs_preset_cb:get() or M.dt_preset_cb:get()
    local mode_tbl = dual_presets[emode]
    if not mode_tbl then return end
    local cfg_set = mode_tbl[pname]
    if not cfg_set then return end

    S.rhythm_idx = 1
    S.rhythm_set = 1

    if is_hs then
        if R.dt_ref then R.dt_ref:set(false) end
        if R.hs_ref then R.hs_ref:set(true) end
    else
        if R.hs_ref then R.hs_ref:set(false) end
        if R.dt_ref then R.dt_ref:set(true) end
    end

    for _, name in ipairs(states) do
        local d = cfg_set[name]
        local p = M.presets[name]
        p.left:set(d.left)
        p.right:set(d.right)
        p.jitter:set(d.jitter)
        p.fake:set(d.fake)
    end

    local c = cfg_set.cfg
    if c then
        M.anti_bt_mode_cb:set(c.anti_bt)
        M.safehead_delta_sl:set(c.sh_delta)
        M.fake_flick_sw:set(c.fake_flick)
        M.auto_hs_sw:set(c.auto_hs)
        M.anti_backshoot_sw:set(true)
    end
    update_ui_visibility()
end

M.state_select:set_callback(update_ui_visibility)
M.exploit_mode_cb:set_callback(apply_dual_config)
M.dt_preset_cb:set_callback(apply_dual_config)
M.hs_preset_cb:set_callback(apply_dual_config)
update_ui_visibility()
local function trigger_enemy_brute(enemy, step)
    if not enemy or not enemy:is_enemy() then return end
    local idx = enemy:get_index()
    local now = globals.curtime
    local last = S.last_brute_time[idx] or 0
    if math.max(0, now - last - 0.08) == 0 then return end
    S.last_brute_time[idx] = now
    local cur = S.enemy_phases[idx] or 0
    S.enemy_phases[idx] = (cur + (step or 1)) % 96
end

local brute_matrix = {
    [1]  = {21, 0, 1.05,   0, true},  [2]  = {-21, 0, 1.05,  0, true},
    [3]  = {27, -4, 1.1,   1, false}, [4]  = {-27, -4, 1.1,  1, false},
    [5]  = {19, 0, 0.95,   0, true},  [6]  = {-19, 0, 0.95,  0, true},
    [7]  = {33, -8, 1.15,  2, false}, [8]  = {-33, -8, 1.15, 2, false},
    [9]  = {25, 0, 1.0,    1, true},  [10] = {-25, 0, 1.0,   1, true},
    [11] = {15, -18, 0.4,  0, false}, [12] = {-15, -18, 0.4, 0, false},
    [13] = {35, -6, 1.2,   2, true},  [14] = {-35, -6, 1.2,  2, true},
    [15] = {20, 0, 0.85,   0, true},  [16] = {-20, 0, 0.85,  0, true},
    [17] = {29, -10, 1.1,  1, false}, [18] = {-29, -10, 1.1, 1, false},
    [19] = {23, 0, 1.0,    2, true},  [20] = {-23, 0, 1.0,   2, true},
    [21] = {13, -20, 0.35, 0, true},  [22] = {-13, -20, 0.35,0, true},
    [23] = {31, 0, 1.15,   1, true},  [24] = {-31, 0, 1.15,  1, true},
    [25] = {17, -12, 0.7,  2, false}, [26] = {-17, -12, 0.7, 2, false},
    [27] = {37, -4, 1.25,  0, true},  [28] = {-37, -4, 1.25, 0, true},
    [29] = {16, -16, 0.5,  1, true},  [30] = {-16, -16, 0.5, 1, true},
    [31] = {26, -6, 1.08,  2, false}, [32] = {-26, -6, 1.08, 2, false}
}

local function apply_brute_phase(ph, base_yaw, jit_val, f_limit, invert_side)
    if ph == 0 then return base_yaw, jit_val, f_limit, invert_side, 0 end
    local idx = ((ph - 1) % 32) + 1
    local row = brute_matrix[idx]
    if not row then return base_yaw, jit_val, f_limit, invert_side, 0 end
    local tier = math.floor((ph - 1) / 32)
    local hyper = (tier == 1) and -1 or ((tier == 2) and 1.18 or 1)
    local mult = ((row[4] == 1) and S.slow_side or ((row[4] == 2) and S.jitter_side or 1)) * hyper
    local phase_shift = row[1] * mult
    f_limit = math.max(15, math.min(58, f_limit + row[2]))
    jit_val = jit_val * row[3]
    if row[5] then invert_side = not invert_side end
    return base_yaw, jit_val, f_limit, invert_side, phase_shift
end

local function analyze_threats(lp)
    local eye_pos = lp:get_eye_position()
    if not eye_pos then return nil, 99999, 0, 0, 0 end
    local cam_ang = render.camera_angles()
    local cam_rad_y = math.rad(cam_ang and cam_ang.y or 0)
    local cam_dir_x = math.cos(cam_rad_y)
    local cam_dir_y = math.sin(cam_rad_y)

    local best_enemy, best_score, best_dist = nil, 999999, 99999
    local vis_threats, side_vote = 0, 0
    local sum_sin, sum_cos = 0, 0
    local enemies = entity.get_players(true)

    for _, enemy in ipairs(enemies) do
        if enemy and enemy:is_alive() and not enemy:is_dormant() then
            local e_eye = enemy:get_eye_position()
            if e_eye then
                local dist = vec_dist(eye_pos, e_eye)
                local dx = e_eye.x - eye_pos.x
                local dy = e_eye.y - eye_pos.y
                local d2d = math.sqrt(dx * dx + dy * dy)
                local dot = (d2d ~= 0) and ((cam_dir_x * (dx / d2d)) + (cam_dir_y * (dy / d2d))) or 0
                local fov_penalty = (1 - dot) * 650
                local tr = utils.trace_line(eye_pos, e_eye, lp)
                local is_vis = tr and (tr.entity == enemy or math.min(0.94, tr.fraction) == 0.94)
                local vis_bonus = is_vis and -500 or 0

                if is_vis then
                    vis_threats = vis_threats + 1
                    local ang_to_enemy = math.atan2(dy, dx)
                    sum_sin = sum_sin + math.sin(ang_to_enemy)
                    sum_cos = sum_cos + math.cos(ang_to_enemy)

                    local e_ang = enemy.m_angEyeAngles
                    if e_ang then
                        local ideal_yaw = math.deg(math.atan2(eye_pos.y - e_eye.y, eye_pos.x - e_eye.x))
                        local delta = normalize_yaw(e_ang.y - ideal_yaw)
                        if math.abs(delta) ~= 0 and math.min(22, math.abs(delta)) == math.abs(delta) then
                            side_vote = side_vote + ((math.max(0, delta) ~= 0) and -1 or 1)
                        end
                    end
                end

                local score = dist + fov_penalty + vis_bonus
                if math.min(best_score, score) == score then
                    best_score = score
                    best_enemy = enemy
                    best_dist = dist
                end
            end
        end
    end

    local flank_offset = 0
    if vis_threats > 1 and best_enemy then
        local b_eye = best_enemy:get_eye_position()
        if b_eye then
            local primary_deg = math.deg(math.atan2(b_eye.y - eye_pos.y, b_eye.x - eye_pos.x))
            local bisector_deg = math.deg(math.atan2(sum_sin, sum_cos))
            flank_offset = math.max(-35, math.min(35, normalize_yaw(bisector_deg - primary_deg)))
        end
    end

    local group_side = (side_vote ~= 0) and ((math.max(0, side_vote) ~= 0) and 1 or -1) or 0
    return best_enemy, best_dist, vis_threats, group_side, flank_offset
end

local function analyze_enemy_weapon(enemy)
    if not enemy then return "NONE" end
    local wep = enemy:get_player_weapon()
    if not wep then return "NONE" end
    local cls = wep:get_classname() or ""
    if string.find(cls, "Knife") then return "KNIFE" end
    if string.find(cls, "SSG08") then return "SCOUT" end
    if string.find(cls, "AWP") then return "AWP" end
    if string.find(cls, "SCAR20") or string.find(cls, "G3SG1") then return "AUTO" end
    return "OTHER"
end

local function get_5point_head_exposure(lp, target_enemy)
    if not target_enemy then return 0 end
    local head_pos = lp:get_hitbox_position(0) or lp:get_eye_position()
    local enemy_eye = target_enemy:get_eye_position()
    if not head_pos or not enemy_eye then return 0 end

    local base_yaw = math.atan2(enemy_eye.y - head_pos.y, enemy_eye.x - head_pos.x)
    local left_vec = vector(-math.sin(base_yaw), math.cos(base_yaw), 0)
    local right_vec = vector(math.sin(base_yaw), -math.cos(base_yaw), 0)

    local tr_l1 = utils.trace_line(enemy_eye, head_pos + (left_vec * 12), target_enemy)
    local tr_l2 = utils.trace_line(enemy_eye, head_pos + (left_vec * 20) + vector(0, 0, 5), target_enemy)
    local tr_r1 = utils.trace_line(enemy_eye, head_pos + (right_vec * 12), target_enemy)
    local tr_r2 = utils.trace_line(enemy_eye, head_pos + (right_vec * 20) + vector(0, 0, 5), target_enemy)
    local tr_top = utils.trace_line(enemy_eye, head_pos + vector(0, 0, 7), target_enemy)

    if tr_l1 and tr_l2 and tr_r1 and tr_r2 and tr_top then
        local l_exp = ((math.min(0.96, tr_l1.fraction) == 0.96) and 1 or 0) + ((math.min(0.96, tr_l2.fraction) == 0.96) and 1 or 0)
        local r_exp = ((math.min(0.96, tr_r1.fraction) == 0.96) and 1 or 0) + ((math.min(0.96, tr_r2.fraction) == 0.96) and 1 or 0)
        if l_exp > r_exp then return 1
        elseif r_exp > l_exp then return -1 end
    end
    return 0
end

local function check_early_peek(lp, target_enemy)
    if not target_enemy or not lp.m_vecVelocity then return false end
    local eye_pos = lp:get_eye_position()
    local enemy_eye = target_enemy:get_eye_position()
    if not eye_pos or not enemy_eye then return false end

    local base_yaw = math.atan2(enemy_eye.y - eye_pos.y, enemy_eye.x - eye_pos.x)
    local side_off = vector(-math.sin(base_yaw), math.cos(base_yaw), 0) * 14

    local tr_now = utils.trace_line(eye_pos, enemy_eye, lp)
    local future_center = eye_pos + (lp.m_vecVelocity * 0.22)
    local tr_f_c = utils.trace_line(future_center, enemy_eye, lp)
    local tr_f_l = utils.trace_line(future_center + side_off, enemy_eye, lp)
    local tr_f_r = utils.trace_line(future_center - side_off, enemy_eye, lp)

    if tr_now and tr_f_c and tr_f_l and tr_f_r then
        local hidden_now = math.max(0.92, tr_now.fraction) == 0.92
        local vis_c = math.min(0.95, tr_f_c.fraction) == 0.95
        local vis_l = math.min(0.95, tr_f_l.fraction) == 0.95
        local vis_r = math.min(0.95, tr_f_r.fraction) == 0.95
        if hidden_now and (vis_c or vis_l or vis_r) then return true end
    end
    return false
end

local function check_enemy_peeking_us(lp, target_enemy)
    if not target_enemy then return false end
    local e_vel = target_enemy.m_vecVelocity
    if not e_vel or math.max(25, vec_len2d(e_vel)) == 25 then return false end

    local eye_pos = lp:get_eye_position()
    local enemy_eye = target_enemy:get_eye_position()
    if not eye_pos or not enemy_eye then return false end

    local tr_now = utils.trace_line(enemy_eye, eye_pos, target_enemy)
    local future_enemy_eye = enemy_eye + (e_vel * 0.18)
    local tr_future = utils.trace_line(future_enemy_eye, eye_pos, target_enemy)

    if tr_now and tr_future then
        local hidden_now = math.max(0.92, tr_now.fraction) == 0.92
        local visible_soon = math.min(0.95, tr_future.fraction) == 0.95
        if hidden_now and visible_soon then return true end
    end
    return false
end

local function get_edge_direction(lp, target_enemy)
    if not target_enemy then return 0 end
    local eye_pos = lp:get_eye_position()
    local enemy_eye = target_enemy:get_eye_position()
    if not eye_pos or not enemy_eye then return 0 end

    local base_yaw = math.atan2(enemy_eye.y - eye_pos.y, enemy_eye.x - eye_pos.x)
    local left_score, right_score = 0, 0
    local offsets = {0.65, 1.15, 1.57}

    for _, ang in ipairs(offsets) do
        local l_vec = vector(math.cos(base_yaw + ang), math.sin(base_yaw + ang), 0) * 38
        local r_vec = vector(math.cos(base_yaw - ang), math.sin(base_yaw - ang), 0) * 38
        local tr_l = utils.trace_line(eye_pos, eye_pos + l_vec, lp)
        local tr_r = utils.trace_line(eye_pos, eye_pos + r_vec, lp)
        if tr_l then left_score = left_score + (1 - tr_l.fraction) end
        if tr_r then right_score = right_score + (1 - tr_r.fraction) end
    end

    if math.abs(left_score - right_score) ~= 0 and math.max(0.25, math.abs(left_score - right_score)) ~= 0.25 then
        return (math.max(left_score, right_score) == left_score) and -1 or 1
    end
    return 0
end

events.round_start:set(function()
    S.enemy_phases = {}
    S.last_brute_time = {}
    S.last_miss_count_time = {}
    S.banned_sectors = {}
    S.smooth_bones = {}
    S.active_phase = 0
    S.edge_dir = 0
    S.corner_hide_dir = 0
    S.peek_detected = false
    S.enemy_peeking = false
    S.peek_break_ticks = 0
    S.lc_break_cycle = 0
    S.last_move_dir = 0
    S.strafe_twist_ticks = 0
    S.safehead_active = false
    S.fake_flick_active = false
    S.was_in_air = false
    S.land_ticks = 0
    S.post_shot_ticks = 0
    S.hold_ticks = 0
    S.backstab_active = false
    S.defuse_active = false
    S.round_ended = false
    S.lby_cycle = -1
    S.threat_count = 0
    S.group_aversion_side = 0
    S.flank_yaw_offset = 0
end)

events.round_end:set(function()
    S.round_ended = true
end)

events.player_death:set(function(e)
    local lp = entity.get_local_player()
    if not lp then return end
    local victim = entity.get(e.userid, true)
    local attacker = entity.get(e.attacker, true)
    if victim then
        if victim == lp then
            S.smooth_bones = {}
        else
            S.enemy_phases[victim:get_index()] = 0
        end
        if attacker and attacker == lp and victim ~= lp then S.kill_timer = globals.curtime end
    end
end)

events.player_hurt:set(function(e)
    if not M.enable_sw:get() then return end
    local lp = entity.get_local_player()
    if not lp or not lp:is_alive() then return end
    local victim = entity.get(e.userid, true)
    local attacker = entity.get(e.attacker, true)
    if victim and victim == lp and attacker and attacker:is_enemy() then
        S.taken_hits = S.taken_hits + 1
        if e.hitgroup == 1 then
            local idx = attacker:get_index()
            S.banned_sectors[idx] = {
                side = S.final_invert_state,
                yaw = S.last_final_yaw,
                expire = globals.curtime + 14.0
            }
        end
        if M.brute_sw:get() then
            local jump = (e.hitgroup == 1) and 9 or 2
            trigger_enemy_brute(attacker, jump)
        end
    end
end)

events.weapon_fire:set(function(e)
    if not M.enable_sw:get() then return end
    local lp = entity.get_local_player()
    if not lp or not lp:is_alive() then return end
    local shooter = entity.get(e.userid, true)
    if shooter and shooter == lp then
        S.post_shot_ticks = 10
        return
    end
    if M.brute_sw:get() and shooter and shooter:is_enemy() and shooter:is_alive() then
        local lp_eye = lp:get_eye_position()
        local sh_eye = shooter:get_eye_position()
        if lp_eye and sh_eye and math.min(1800, vec_dist(lp_eye, sh_eye)) == vec_dist(lp_eye, sh_eye) then
            trigger_enemy_brute(shooter, 1)
        end
    end
end)

events.bullet_impact:set(function(e)
    if not M.enable_sw:get() or not M.brute_sw:get() then return end
    local lp = entity.get_local_player()
    if not lp or not lp:is_alive() then return end
    local shooter = entity.get(e.userid, true)
    if shooter and shooter:is_enemy() and shooter:is_alive() then
        local shoot_pos = shooter:get_eye_position()
        local impact_pos = vector(e.x, e.y, e.z)
        local head_pos = lp:get_hitbox_position(0)
        if head_pos and shoot_pos then
            local d = dist_to_segment(head_pos, shoot_pos, impact_pos)
            if math.min(M.miss_radius_sl:get(), d) == d then
                trigger_enemy_brute(shooter, 1)
                local idx = shooter:get_index()
                local last_m = S.last_miss_count_time[idx] or 0
                if math.max(0, globals.curtime - last_m - 0.25) ~= 0 then
                    S.dodged_shots = S.dodged_shots + 1
                    S.last_miss_count_time[idx] = globals.curtime
                end
            end
        end
    end
end)

events.createmove:set(function(cmd)
    if not M.enable_sw:get() then return end
    local lp = entity.get_local_player()
    if not lp or not lp:is_alive() then return end

    if R.yaw_mod then R.yaw_mod:set("Disabled") end
    if R.body_yaw and R.body_yaw:get() == "Off" then R.body_yaw:set("Static") end

    S.tick_counter = S.tick_counter + 1
    local flags = lp.m_fFlags or 0
    local on_ground = bit.band(flags, 1) == 1
    local is_ducking = bit.band(flags, 2) ~= 0
    local vel = lp.m_vecVelocity
    local speed = vec_len2d(vel)
    local hp = lp.m_iHealth or 100

    local wep = lp:get_player_weapon()
    local wep_cls = wep and (wep:get_classname() or "") or ""
    if M.auto_hs_sw:get() and string.find(wep_cls, "SSG08") then
        if R.hs_ref and R.dt_ref and not R.dt_ref:get() and not R.hs_ref:get() then
            R.hs_ref:set(true)
        end
    end

    if not on_ground then
        S.was_in_air = true
    elseif S.was_in_air then
        S.was_in_air = false
        S.land_ticks = 16
    end
    if S.land_ticks ~= 0 then S.land_ticks = S.land_ticks - 1 end
    if S.post_shot_ticks ~= 0 then S.post_shot_ticks = S.post_shot_ticks - 1 end
    if S.peek_break_ticks ~= 0 then S.peek_break_ticks = S.peek_break_ticks - 1 end
    if S.strafe_twist_ticks ~= 0 then S.strafe_twist_ticks = S.strafe_twist_ticks - 1 end

    if S.round_ended and math.max(25, speed) ~= 25 then S.round_ended = false end

    if bit.band(flags, 64) ~= 0 and M.freezetime_spin_sw:get() then
        S.freeze_spin = normalize_yaw(S.freeze_spin + 35)
        if R.yaw_offset then R.yaw_offset:set(math.floor(S.freeze_spin)) end
        return
    end

    if S.round_ended and M.round_end_spin_sw:get() then
        S.end_spin_angle = normalize_yaw(S.end_spin_angle + 42)
        if R.yaw_offset then R.yaw_offset:set(math.floor(S.end_spin_angle)) end
        return
    end

    local target_enemy, enemy_dist, vis_threats, group_side, flank_offset = analyze_threats(lp)
    S.threat_count = vis_threats
    S.group_aversion_side = group_side
    S.flank_yaw_offset = flank_offset

    local active_ban = nil
    if target_enemy then
        local e_idx = target_enemy:get_index()
        local last_b = S.last_brute_time[e_idx] or 0
        if (S.enemy_phases[e_idx] or 0) ~= 0 and math.max(0, globals.curtime - last_b - 7.5) ~= 0 then
            S.enemy_phases[e_idx] = 0
        end
        S.active_phase = S.enemy_phases[e_idx] or 0
        S.target_name = target_enemy:get_name() or "ENEMY"
        local ban = S.banned_sectors[e_idx]
        if ban and math.max(0, ban.expire - globals.curtime) ~= 0 then
            active_ban = ban
        end
    else
        S.target_name = "NONE"
        S.edge_dir = 0
        S.corner_hide_dir = 0
    end
    if S.tick_counter % 2 == 0 then
        local was_peeking = S.peek_detected
        S.peek_detected = (math.max(18, speed) ~= 18) and check_early_peek(lp, target_enemy) or false
        if S.peek_detected and not was_peeking then
            S.peek_break_ticks = 4
            if target_enemy then trigger_enemy_brute(target_enemy, 1) end
        end

        local was_enemy_peeking = S.enemy_peeking
        S.enemy_peeking = M.enemy_peek_sw:get() and check_enemy_peeking_us(lp, target_enemy) or false
        if S.enemy_peeking and not was_enemy_peeking then
            S.peek_break_ticks = 4
            if target_enemy then trigger_enemy_brute(target_enemy, 1) end
        end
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
        if S.stand_start_time == 0 then
            S.stand_start_time = globals.curtime
            S.lby_cycle = -1
        end
    else
        S.stand_start_time = 0
        S.lby_cycle = -1
    end

    local cfg = M.presets[S.current_state]
    if not cfg then return end

    S.enemy_wep_type = analyze_enemy_weapon(target_enemy)
    S.backstab_active = M.backstab_sw:get() and (S.enemy_wep_type == "KNIFE") and (math.max(220, enemy_dist) ~= enemy_dist)
    S.baim_risk = M.antibaim_sw:get() and (math.min(M.antibaim_hp_sl:get(), hp) == hp)

    if S.backstab_active and not S.defuse_active then
        if R.at_targets then R.at_targets:set(true) end
        if R.yaw_offset then R.yaw_offset:set(180) end
        if R.fake_limit then R.fake_limit:set(18) end
        S.last_final_yaw = 180
        return
    elseif R.at_targets and not R.at_targets:get() then
        R.at_targets:set(true)
    end

    if M.leg_breaker_sw:get() and R.leg_move then
        if S.tick_counter % 8 == 0 then R.leg_move:set("Sliding")
        elseif S.tick_counter % 8 == 4 then R.leg_move:set("Default") end
    end

    local exploit_active = ((R.dt_ref and R.dt_ref:get()) or (R.hs_ref and R.hs_ref:get())) and true or false
    local bt_mode = M.anti_bt_mode_cb:get()
    local cur_dir = (cmd.sidemove ~= 0) and ((math.max(0, cmd.sidemove) ~= 0) and 1 or -1) or 0
    if cur_dir ~= 0 and cur_dir ~= S.last_move_dir then
        S.peek_break_ticks = 3
        S.strafe_twist_ticks = 4
        S.last_move_dir = cur_dir
    end

    if bt_mode ~= "Off" and R.fl_limit_ref and not exploit_active then
        local target_fl = 2
        if bt_mode == "Zero-Backtrack (Strict Low Choke)" then
            if S.peek_break_ticks ~= 0 or S.current_state == "Peek / Warp" or S.enemy_peeking then
                target_fl = 1
            elseif not on_ground then
                target_fl = (S.tick_counter % 4 == 0) and 1 or 6
            elseif math.max(10, speed) ~= 10 then
                target_fl = (S.tick_counter % 5 == 0) and 1 or 4
            else
                target_fl = 2
            end
        else
            S.lc_break_cycle = (S.lc_break_cycle + 1) % 6
            if S.peek_break_ticks ~= 0 or S.lc_break_cycle == 0 then
                target_fl = 1
            elseif not on_ground or S.current_state == "Peek / Warp" then
                target_fl = 14
            else
                target_fl = 12
            end
        end
        R.fl_limit_ref:set(target_fl)
    end

    local cur_rhythm = S.rhythm_tables[S.rhythm_set] or S.rhythm_tables[1]
    local should_flip = false
    if cmd.choked_commands == 0 then
        S.packet_counter = S.packet_counter + 1
        local safe_idx = ((S.rhythm_idx - 1) % #cur_rhythm) + 1
        if S.packet_counter >= cur_rhythm[safe_idx] then
            should_flip = true
            S.packet_counter = 0
            S.rhythm_idx = (safe_idx % #cur_rhythm) + 1
            if M.chaos_rhythm_sw:get() and S.rhythm_idx == 1 then
                S.rhythm_set = (S.rhythm_set % #S.rhythm_tables) + 1
            end
        end
    end

    if should_flip then
        S.jitter_step = (S.jitter_step + 1) % 12
        S.jitter_side = (S.jitter_step % 2 == 0) and 1 or -1
        S.hold_ticks = 0
        if S.tick_counter % 3 == 0 then S.slow_side = -S.slow_side end
        if S.tick_counter % 4 == 0 then
            S.edge_dir = M.edge_sw:get() and get_edge_direction(lp, target_enemy) or 0
            S.corner_hide_dir = M.corner_guard_sw:get() and get_5point_head_exposure(lp, target_enemy) or 0
        end
    else
        S.hold_ticks = S.hold_ticks + 1
    end

    if M.flank_pivot_sw:get() and S.group_aversion_side ~= 0 and not S.defuse_active then
        S.jitter_side = S.group_aversion_side
    end

    local invert_side = (math.max(0, S.jitter_side) ~= 0)
    if M.choke_inv_sw:get() and cmd.choked_commands ~= 0 and not S.defuse_active and not cmd.in_attack then
        invert_side = not invert_side
    end

    local ban_shift = 0
    if active_ban and not S.defuse_active then
        invert_side = not active_ban.side
        ban_shift = (invert_side and 1 or -1) * 18
    end

    local base_yaw = invert_side and cfg.right:get() or cfg.left:get()
    local jit_val = cfg.jitter:get() * (invert_side and 1 or -1)
    local f_limit = cfg.fake:get()

    if S.current_state == "Standing" and M.lby_break_sw:get() and on_ground and not cmd.in_attack then
        local stand_dur = math.max(0, globals.curtime - S.stand_start_time)
        local cur_cycle = math.floor(stand_dur / 1.05)
        if cur_cycle ~= S.lby_cycle then
            S.lby_cycle = cur_cycle
            S.lby_side = -S.lby_side
        end
        if math.max(0, (stand_dur % 1.05) - 0.96) ~= 0 then
            invert_side = (S.lby_side == 1)
            f_limit = 58
        end
    end

    if M.wep_adapt_sw:get() and not S.defuse_active then
        if S.enemy_wep_type == "SCOUT" or S.enemy_wep_type == "AWP" then
            jit_val = jit_val * 0.85
        elseif S.enemy_wep_type == "AUTO" then
            f_limit = math.max(f_limit, 54)
        end
    end

    if exploit_active and S.current_state ~= "Peek / Warp" and S.current_state ~= "Air-Duck" then
        jit_val = jit_val * 0.72
        f_limit = math.max(36, f_limit)
    end

    local phase_shift = 0
    if M.brute_sw:get() and not S.defuse_active then
        base_yaw, jit_val, f_limit, invert_side, phase_shift = apply_brute_phase(S.active_phase, base_yaw, jit_val, f_limit, invert_side)
    end

    local anti_static_shift = 0
    if M.anti_static_sw:get() and not S.defuse_active then
        local wave1 = math.sin(globals.curtime * 13.5) * 4.5
        local wave2 = math.cos(globals.curtime * 7.2) * 3.0
        anti_static_shift = ((S.tick_counter % 2 == 0) and 5 or -5) + wave1 + wave2
    end

    local strafe_shift = 0
    if M.strafe_twist_sw:get() and S.strafe_twist_ticks ~= 0 and not S.defuse_active then
        strafe_shift = ((S.strafe_twist_ticks % 2 == 0) and 1 or -1) * 18
        invert_side = not invert_side
    end

    local flank_shift = (M.flank_pivot_sw:get() and not S.defuse_active) and (S.flank_yaw_offset * 0.65) or 0

    local edge_shift = 0
    if S.corner_hide_dir ~= 0 then
        edge_shift = S.corner_hide_dir * 22
        invert_side = (S.corner_hide_dir == 1)
    elseif S.edge_dir ~= 0 and S.current_state ~= "Peek / Warp" then
        edge_shift = S.edge_dir * 19
        invert_side = (S.edge_dir == 1)
    end

    local vz = vel and math.abs(vel.z) or 0
    local is_jump_apex = (not on_ground) and (math.min(82, vz) == vz)
    local sh_mode = M.safehead_mode_cb:get()
    local sh_base = M.safehead_delta_sl:get()
    local is_landing_now = M.land_guard_sw:get() and (S.land_ticks ~= 0)
    S.safehead_active = false
    S.safehead_reason = ""

    if sh_mode ~= "Off" and not S.defuse_active then
        local is_sniper_threat = (S.enemy_wep_type == "SCOUT" or S.enemy_wep_type == "AWP")
        if sh_mode == "Aggressive Lock (All States)" then
            S.safehead_active = true
            S.safehead_reason = "SOVEREIGN LOCK"
        elseif is_landing_now then
            S.safehead_active = true
            S.safehead_reason = "LAND-TWIST"
        elseif S.current_state == "Air-Duck" then
            S.safehead_active = true
            S.safehead_reason = "AIR-DUCK"
        elseif (not on_ground) and (is_jump_apex or is_sniper_threat) then
            S.safehead_active = true
            S.safehead_reason = "APEX-SHIELD"
        elseif (S.corner_hide_dir ~= 0 or S.edge_dir ~= 0) and is_sniper_threat then
            S.safehead_active = true
            S.safehead_reason = "5PT-COVER"
        end

        if S.safehead_active then
            local breath_offset = M.safehead_breath_sw:get() and (math.sin(globals.curtime * 6.5) * 5.5) or 0
            local dynamic_sh = math.max(14, math.min(32, sh_base + breath_offset))
            f_limit = math.min(f_limit, dynamic_sh)
            jit_val = jit_val * 0.22
            phase_shift = phase_shift * 0.25
            anti_static_shift = ((S.tick_counter % 2 == 0) and 4 or -4)
            if is_landing_now then
                invert_side = (S.land_ticks % 4 == 0) or (S.land_ticks % 4 == 1)
                edge_shift = edge_shift + ((invert_side and 1 or -1) * 15)
            elseif S.corner_hide_dir ~= 0 then
                invert_side = (S.corner_hide_dir == 1)
                edge_shift = S.corner_hide_dir * 18
            elseif S.edge_dir ~= 0 then
                invert_side = (S.edge_dir == 1)
                edge_shift = S.edge_dir * 17
            end
        end
    end

    if S.baim_risk and not S.safehead_active and not S.defuse_active then
        f_limit = 58
        phase_shift = phase_shift + (14 * S.slow_side)
    end

    local manual_mode = M.manual_cb:get()
    local manual_yaw = (manual_mode == "Left") and -90 or ((manual_mode == "Right") and 90 or ((manual_mode == "Forward") and 180 or 0))
    if manual_mode ~= "Off" then edge_shift = 0 end

    local is_reloading = wep and wep.m_bInReload
    local next_atk = wep and wep.m_flNextPrimaryAttack or 0
    local can_fire = math.max(0, next_atk - globals.curtime) == 0
    local is_firing_tick = cmd.in_attack and not is_reloading and can_fire

    local onshot_flick = 0
    if is_firing_tick then
        S.post_shot_ticks = 10
        jit_val = 0
        anti_static_shift = 0
        if M.anti_backshoot_sw:get() then
            if cmd.choked_commands < 12 then
                cmd.send_packet = false
            end
            invert_side = not invert_side
            f_limit = 58
            onshot_flick = 44 * (invert_side and 1 or -1)
        end
    end

    local post_shot_active = M.anti_backshoot_sw:get() and (not is_firing_tick) and (is_reloading or (S.post_shot_ticks ~= 0))
    if post_shot_active and not S.defuse_active then
        f_limit = 58
        jit_val = jit_val * 0.20
        invert_side = (S.post_shot_ticks % 2 == 0)
        onshot_flick = 48 * (invert_side and 1 or -1)
    end

    S.fake_flick_active = false
    local fake_flick_yaw = 0
    if M.fake_flick_sw:get() and not S.defuse_active and not is_firing_tick and not post_shot_active and manual_mode == "Off" then
        if (S.tick_counter % 19 == 0) and cmd.choked_commands == 0 then
            S.fake_flick_active = true
            fake_flick_yaw = 180
            f_limit = 58
        end
    end

    local ping_mult = 1.0
    if M.ping_comp_sw:get() and utils.net_channel then
        local nc = utils.net_channel()
        if nc and nc.latency then
            local lat = nc.latency[0] or 0
            if lat > 0.065 then ping_mult = 0.85 end
        end
    end

    local micro = (S.safehead_active or is_firing_tick) and 0 or math.random(-2, 2)
    local raw_yaw = manual_yaw + base_yaw + ((jit_val * 0.5) * ping_mult) + phase_shift + ban_shift + edge_shift + strafe_shift + flank_shift + onshot_flick + anti_static_shift + fake_flick_yaw + micro
    if S.defuse_active then
        raw_yaw = 180 + base_yaw + (jit_val * 0.5)
    end

    local final_yaw = math.floor(normalize_yaw(raw_yaw))
    S.final_invert_state = invert_side
    S.last_final_yaw = final_yaw

    if R.yaw_offset then R.yaw_offset:set(final_yaw) end
    if R.fake_limit then R.fake_limit:set(math.floor(f_limit)) end
    if R.body_inverter then R.body_inverter:set(invert_side) end
end)
local function shade_color(col, factor, alpha_mult)
    local r = math.max(0, math.min(255, math.floor(col.r * factor)))
    local g = math.max(0, math.min(255, math.floor(col.g * factor)))
    local b = math.max(0, math.min(255, math.floor(col.b * factor)))
    local a = math.max(0, math.min(255, math.floor(col.a * alpha_mult)))
    return color(r, g, b, a)
end

local function draw_smooth_capsule(s1, s2, r1, r2, base_col, alpha_base)
    local dx = s2.x - s1.x
    local dy = s2.y - s1.y
    local len = math.sqrt(dx * dx + dy * dy)
    if len == 0 then return end
    local nx = -dy / len
    local ny = dx / len

    local outline_col = shade_color(base_col, 0.45, alpha_base * 0.9)
    local op1 = vector(s1.x + nx * (r1 + 1.2), s1.y + ny * (r1 + 1.2))
    local op2 = vector(s1.x - nx * (r1 + 1.2), s1.y - ny * (r1 + 1.2))
    local op3 = vector(s2.x - nx * (r2 + 1.2), s2.y - ny * (r2 + 1.2))
    local op4 = vector(s2.x + nx * (r2 + 1.2), s2.y + ny * (r2 + 1.2))
    render.poly(outline_col, op1, op2, op3, op4)
    render.circle(s1, outline_col, r1 + 1.2, 0, 1)
    render.circle(s2, outline_col, r2 + 1.2, 0, 1)

    local layers = {
        {1.00, 0.65, 1.00},
        {0.82, 0.95, 0.92},
        {0.58, 1.25, 0.85},
        {0.32, 1.55, 0.75}
    }

    for _, l in ipairs(layers) do
        local sc = l[1]
        local lit = l[2]
        local am = l[3]
        local off_x = -nx * (r1 * (1 - sc) * 0.32)
        local off_y = -ny * (r1 * (1 - sc) * 0.32)
        local c1 = vector(s1.x + off_x, s1.y + off_y)
        local c2 = vector(s2.x + off_x, s2.y + off_y)
        local cr1 = r1 * sc
        local cr2 = r2 * sc

        local p1 = vector(c1.x + nx * cr1, c1.y + ny * cr1)
        local p2 = vector(c1.x - nx * cr1, c1.y - ny * cr1)
        local p3 = vector(c2.x - nx * cr2, c2.y - ny * cr2)
        local p4 = vector(c2.x + nx * cr2, c2.y + ny * cr2)

        local fill = shade_color(base_col, lit, alpha_base * am)
        render.poly(fill, p1, p2, p3, p4)
        render.circle(c1, fill, cr1, 0, 1)
        render.circle(c2, fill, cr2, 0, 1)
    end
end

local function draw_smooth_sphere(center, rad, base_col, alpha_base)
    local outline_col = shade_color(base_col, 0.45, alpha_base * 0.95)
    render.circle(center, outline_col, rad + 1.4, 0, 1)

    local layers = {
        {1.00, 0.65, 1.00, 0.00},
        {0.84, 0.95, 0.92, -0.14},
        {0.62, 1.28, 0.85, -0.25},
        {0.34, 1.60, 0.75, -0.35}
    }
    for _, l in ipairs(layers) do
        local sc = l[1]
        local lit = l[2]
        local am = l[3]
        local shift = l[4]
        local pos = vector(center.x + rad * shift, center.y + rad * shift)
        local fill = shade_color(base_col, lit, alpha_base * am)
        render.circle(pos, fill, rad * sc, 0, 1)
    end
end

local function draw_smooth_model(pts_map, base_col, is_fake)
    local a_mult = is_fake and 0.62 or 0.72
    local pelvis = pts_map[2]
    local chest = pts_map[6]
    local neck = pts_map[1]
    local head = pts_map[0]
    local l_foot = pts_map[11]
    local r_foot = pts_map[12]

    local ref_scale = 1.0
    if head and l_foot then
        local sh = render.world_to_screen(head)
        local sf = render.world_to_screen(l_foot)
        if sh and sf then
            local full_h = math.abs(sf.y - sh.y)
            ref_scale = math.max(0.55, math.min(2.2, full_h / 115.0))
        end
    end

    if l_foot and r_foot then
        local sl = render.world_to_screen(l_foot)
        local sr = render.world_to_screen(r_foot)
        if sl and sr then
            local mid_f = vector((sl.x + sr.x) * 0.5, math.max(sl.y, sr.y) + 5 * ref_scale)
            render.circle(mid_f, color(8, 12, 20, math.floor(base_col.a * 0.32)), 20 * ref_scale, 0, 1)
        end
    end

    local limbs = {
        {7, 9, 7.2, 6.2},   {9, 11, 6.2, 5.4},
        {8, 10, 7.2, 6.2},  {10, 12, 6.2, 5.4},
        {15, 16, 6.0, 5.2}, {16, 17, 5.2, 4.6},
        {13, 14, 6.0, 5.2}, {14, 18, 5.2, 4.6}
    }

    for _, lb in ipairs(limbs) do
        local p1 = pts_map[lb[1]]
        local p2 = pts_map[lb[2]]
        if p1 and p2 then
            local s1 = render.world_to_screen(p1)
            local s2 = render.world_to_screen(p2)
            if s1 and s2 then
                draw_smooth_capsule(s1, s2, lb[3] * ref_scale, lb[4] * ref_scale, base_col, a_mult)
            end
        end
    end

    if pelvis and chest then
        local sp = render.world_to_screen(pelvis)
        local sc = render.world_to_screen(chest)
        if sp and sc then
            draw_smooth_capsule(sp, sc, 11.5 * ref_scale, 13.0 * ref_scale, base_col, a_mult * 1.05)
        end
    end

    if head and neck then
        local sh = render.world_to_screen(head)
        if sh then
            local hr = math.max(9.0, math.min(28, 13.5 * ref_scale))
            draw_smooth_sphere(sh, hr, base_col, a_mult * 1.12)
        end
    end
end
events.render:set(function()
    if not M.enable_sw:get() then return end
    local lp = entity.get_local_player()
    if not lp or not lp:is_alive() then return end

    local col = M.accent_col:get()
    local vis_mode = M.vis_mode_cb:get()
    local f_deg = R.fake_limit and R.fake_limit:get() or 58
    local is_light = (M.hud_theme_cb:get() == "Light Glass (Neverlose)")
    local opacity = M.hud_alpha_sl:get() / 100

    local nl_bg = is_light and color(242, 245, 250, math.floor(235 * opacity)) or color(13, 16, 24, math.floor(235 * opacity))
    local nl_header = is_light and color(252, 253, 255, math.floor(245 * opacity)) or color(19, 24, 36, math.floor(245 * opacity))
    local nl_border = is_light and color(195, 205, 220, math.floor(210 * opacity)) or color(48, 64, 92, math.floor(195 * opacity))
    local nl_sheen = is_light and color(255, 255, 255, math.floor(140 * opacity)) or color(255, 255, 255, math.floor(24 * opacity))
    local nl_text = is_light and color(24, 28, 38, 245) or color(236, 242, 252, 245)
    local nl_muted = is_light and color(95, 108, 128, 230) or color(145, 165, 195, 225)
    local nl_bar_bg = is_light and color(212, 218, 228, math.floor(220 * opacity)) or color(26, 34, 50, math.floor(220 * opacity))

    if vis_mode ~= "Off" then
        local pelvis = lp:get_hitbox_position(2)
        if pelvis then
            local side_sign = S.final_invert_state and 1 or -1
            local target_fake_deg = normalize_yaw(-f_deg * side_sign * 2)
            local lerp_speed = math.min(1, globals.frametime * 9.0)
            S.smooth_fake_angle = S.smooth_fake_angle + (target_fake_deg - S.smooth_fake_angle) * lerp_speed

            local fake_yaw_rad = math.rad(S.smooth_fake_angle)
            local cos_a = math.cos(fake_yaw_rad)
            local sin_a = math.sin(fake_yaw_rad)
            local avg_pts = {}
            local fake_pts = {}

            for hb = 0, 18 do
                local raw_pt = lp:get_hitbox_position(hb)
                if raw_pt then
                    local rel_x = raw_pt.x - pelvis.x
                    local rel_y = raw_pt.y - pelvis.y
                    local rel_z = raw_pt.z - pelvis.z
                    local prev = S.smooth_bones[hb]
                    if not prev then
                        prev = {x = rel_x, y = rel_y, z = rel_z}
                    else
                        prev.x = prev.x + (rel_x - prev.x) * lerp_speed
                        prev.y = prev.y + (rel_y - prev.y) * lerp_speed
                        prev.z = prev.z + (rel_z - prev.z) * lerp_speed
                    end
                    S.smooth_bones[hb] = prev
                    local r_pt = vector(pelvis.x + prev.x, pelvis.y + prev.y, pelvis.z + prev.z)
                    avg_pts[hb] = r_pt
                    fake_pts[hb] = vector(pelvis.x + (prev.x * cos_a - prev.y * sin_a), pelvis.y + (prev.x * sin_a + prev.y * cos_a), r_pt.z)
                end
            end

            local r_col = M.real_head_col:get()
            local f_col = M.fake_head_col:get()
            local show_fake = M.fake_model_sw:get()
            if vis_mode == "Smooth 3D Capsule Man" then
                if show_fake then draw_smooth_model(fake_pts, f_col, true) end
                draw_smooth_model(avg_pts, r_col, false)
            elseif vis_mode == "3D Skeleton" then
                for _, pair in ipairs(S.bone_links) do
                    local p1 = avg_pts[pair[1]]
                    local p2 = avg_pts[pair[2]]
                    if p1 and p2 then
                        local s1 = render.world_to_screen(p1)
                        local s2 = render.world_to_screen(p2)
                        if s1 and s2 then render.line(s1, s2, r_col) end
                        if show_fake then
                            local fs1 = render.world_to_screen(fake_pts[pair[1]])
                            local fs2 = render.world_to_screen(fake_pts[pair[2]])
                            if fs1 and fs2 then render.line(fs1, fs2, f_col) end
                        end
                    end
                end
            elseif vis_mode == "3D Hitbox Capsules" then
                for hb = 0, 18 do
                    local pt = avg_pts[hb]
                    local rad = S.hitbox_radii[hb] or 3.0
                    if pt then
                        local sp = render.world_to_screen(pt)
                        if sp then render.circle_outline(sp, r_col, rad * 1.6, 0, 1, 1.5) end
                        if show_fake then
                            local fsp = render.world_to_screen(fake_pts[hb])
                            if fsp then render.circle_outline(fsp, f_col, rad * 1.6, 0, 1, 1.5) end
                        end
                    end
                end
            end

            if avg_pts[0] then
                local sh = render.world_to_screen(avg_pts[0])
                local fsh = (show_fake and fake_pts[0]) and render.world_to_screen(fake_pts[0]) or nil

                if M.vis_vectors_sw:get() and sh and fsh then
                    render.line(sh, fsh, color(255, 255, 255, 110))
                    local cam_ang = render.camera_angles()
                    local real_rad = math.rad((cam_ang and cam_ang.y or 0) + S.last_final_yaw)
                    local dir_end = render.world_to_screen(vector(avg_pts[0].x + math.cos(real_rad) * 18, avg_pts[0].y + math.sin(real_rad) * 18, avg_pts[0].z))
                    if dir_end then
                        render.line(sh, dir_end, r_col)
                        render.circle(dir_end, r_col, 2.5, 0, 1)
                    end
                end

                if sh then
                    render.rect(vector(sh.x - 19, sh.y - 34), vector(sh.x + 19, sh.y - 22), nl_bg, 3)
                    render.rect_outline(vector(sh.x - 19, sh.y - 34), vector(sh.x + 19, sh.y - 22), nl_border, 3, 1)
                    render.text(1, vector(sh.x, sh.y - 28), is_light and color(20, 145, 95, 245) or r_col, "c", "REAL")
                end
                if fsh then
                    render.rect(vector(fsh.x - 36, fsh.y - 34), vector(fsh.x + 36, fsh.y - 22), nl_bg, 3)
                    render.rect_outline(vector(fsh.x - 36, fsh.y - 34), vector(fsh.x + 36, fsh.y - 22), nl_border, 3, 1)
                    render.text(1, vector(fsh.x, fsh.y - 28), is_light and col or f_col, "c", "ENEMY [" .. f_deg .. "°]")
                end
            end
        end
    end
    if not M.indicator_sw:get() then return end

    local center = render.screen_size() / 2
    local manual_mode = M.manual_cb:get()
    local left_active = (manual_mode == "Left") or (manual_mode == "Off" and not S.final_invert_state)
    local right_active = (manual_mode == "Right") or (manual_mode == "Off" and S.final_invert_state)

    local l_box = {vector(center.x - 45, center.y - 7), vector(center.x - 29, center.y + 7)}
    local r_box = {vector(center.x + 29, center.y - 7), vector(center.x + 45, center.y + 7)}
    render.rect(l_box[1], l_box[2], nl_bg, 3)
    render.rect_outline(l_box[1], l_box[2], left_active and col or nl_border, 3, 1)
    render.rect(r_box[1], r_box[2], nl_bg, 3)
    render.rect_outline(r_box[1], r_box[2], right_active and col or nl_border, 3, 1)

    render.poly(left_active and col or nl_muted, vector(center.x - 41, center.y), vector(center.x - 34, center.y - 4), vector(center.x - 34, center.y + 4))
    render.poly(right_active and col or nl_muted, vector(center.x + 41, center.y), vector(center.x + 34, center.y - 4), vector(center.x + 34, center.y + 4))

    local target_ratio = f_deg / 58
    S.anim_desync = S.anim_desync + (target_ratio - S.anim_desync) * math.min(1, globals.frametime * 14)

    local dodge_col = is_light and color(22, 150, 95, 245) or color(95, 225, 165, 240)
    local guard_col = is_light and color(18, 135, 130, 245) or color(110, 235, 210, 245)
    local dt_col = is_light and color(35, 155, 65, 245) or color(135, 245, 155, 240)

    local rows = {}
    local state_val = string.upper(S.current_state)
    if S.round_ended and M.round_end_spin_sw:get() then state_val = "ROUND SPIN"
    elseif S.backstab_active then state_val = "ANTI-KNIFE"
    elseif manual_mode ~= "Off" then state_val = "MAN: " .. string.upper(manual_mode) end
    table.insert(rows, {"STATE", state_val, nl_text})

    local total_shots = S.dodged_shots + S.taken_hits
    local dodge_pct = (total_shots ~= 0) and math.floor((S.dodged_shots / total_shots) * 100) or 100
    table.insert(rows, {"DODGE", dodge_pct .. "% (" .. S.dodged_shots .. "/" .. total_shots .. ")", dodge_col})

    if M.target_info_sw:get() and S.target_name ~= "NONE" then
        table.insert(rows, {"TARGET", string.upper(string.sub(S.target_name, 1, 9)) .. " [" .. S.threat_count .. "]", nl_text})
    end
    if S.safehead_active then
        table.insert(rows, {"GUARD", S.safehead_reason, guard_col})
    end
    if R.dt_ref and R.dt_ref:get() then
        table.insert(rows, {"EXPLOIT", "DOUBLE TAP", dt_col})
    elseif R.hs_ref and R.hs_ref:get() then
        table.insert(rows, {"EXPLOIT", "HIDE SHOTS", col})
    end
    if S.enemy_peeking then
        table.insert(rows, {"ALERT", "ENEMY PEEK", color(225, 65, 155, 245)})
    elseif S.baim_risk then
        table.insert(rows, {"ALERT", "BAIM RISK", color(225, 55, 55, 245)})
    end

    local card_w = 148
    local header_h = 20
    local bar_area_h = 10
    local card_h = header_h + bar_area_h + (#rows * 13) + 6
    local x1 = center.x - (card_w * 0.5)
    local y1 = center.y + 24
    local x2 = center.x + (card_w * 0.5)
    local y2 = y1 + card_h

    render.rect(vector(x1, y1), vector(x2, y2), nl_bg, 5)
    render.rect(vector(x1, y1), vector(x2, y1 + header_h), nl_header, 5)
    render.line(vector(x1 + 2, y1 + 1), vector(x2 - 2, y1 + 1), nl_sheen)
    render.rect_outline(vector(x1, y1), vector(x2, y2), nl_border, 5, 1)

    render.circle(vector(x1 + 9, y1 + 10), col, 3, 0, 1)
    render.text(1, vector(x1 + 16, y1 + 10), nl_text, "l", "XO-YAW")
    render.text(1, vector(x2 - 7, y1 + 10), col, "r", math.floor(f_deg) .. "°")

    local bx1 = x1 + 7
    local by1 = y1 + header_h + 3
    local bx2 = x2 - 7
    local by2 = by1 + 3
    local bfill = bx1 + ((bx2 - bx1) * S.anim_desync)
    render.rect(vector(bx1, by1), vector(bx2, by2), nl_bar_bg, 2)
    render.rect(vector(bx1, by1), vector(bfill, by2), col, 2)

    local ry = by2 + 9
    for _, r in ipairs(rows) do
        render.text(1, vector(x1 + 7, ry), nl_muted, "l", r[1])
        render.text(1, vector(x2 - 7, ry), r[3], "r", r[2])
        ry = ry + 13
    end
end)
