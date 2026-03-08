return {
    window = {
        width = 900,
        height = 650,
    },

    layout = {
        hud_height = 40,
        club_height = 220,
    },

    colors = {
        background    = {0.067, 0.067, 0.094},
        hud_bg        = {0.102, 0.102, 0.180},
        club_bg       = {0.086, 0.129, 0.243},
        terminal_bg   = {0.039, 0.039, 0.071},

        text          = {0.753, 0.753, 0.753},
        text_bright   = {1, 1, 1},
        text_system   = {0, 1, 0.533},
        text_alert    = {1, 0.267, 0.267},
        text_warning  = {1, 0.667, 0},
        text_info     = {0.267, 0.667, 1},

        pc_ok         = {0, 0.8, 0.4},
        pc_busy       = {1, 0.667, 0},
        pc_error      = {1, 0.267, 0.267},
        pc_offline    = {0.333, 0.333, 0.333},

        button        = {0.165, 0.165, 0.290},
        button_hover  = {0.227, 0.227, 0.416},
        accent        = {0, 0.8, 1},
        panel_border  = {0.2, 0.2, 0.35},
    },

    day = {
        duration   = 240,
        start_hour = 9,
        end_hour   = 21,
    },

    economy = {
        starting_money      = 500,
        starting_reputation = 50,
        max_reputation      = 100,
        base_pc_income      = 10,
        daily_expenses_base = 50,
        daily_expenses_per_pc = 10,
    },

    difficulty = {
        base_task_interval    = 15,
        interval_multiplier   = 0.85,
        min_task_interval     = 4,
        base_task_timer       = 60,
        timer_multiplier      = 0.9,
        min_task_timer        = 15,
    },

    club = {
        pc_count = 8,
        rows     = 2,
        cols     = 4,
    },
}
