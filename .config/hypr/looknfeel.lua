hl.config({
    general = {
        gaps_in = 3,
        gaps_out = 5,
        border_size = 0,
        col = {
            active_border = "rgb(141414)",
            inactive_border = "rgb(141414)",
        },
        resize_on_border = true,
        allow_tearing = false,
        layout = "dwindle",
    },
    decoration = {
        rounding = 18,
        rounding_power = 3,
        active_opacity = 0.9,
        inactive_opacity = 0.9,
        shadow = {
            enabled = false,
            range = 10,
            render_power = 3,
            color = "rgba(1F1D19ee)",
        },
        blur = {
            enabled = true,
            size = 5,
            passes = 3,
            new_optimizations = true,
            contrast = 0.8,
            brightness = 1.0,
            noise = 0.015,
            vibrancy = 0.2,
            popups = true,
        },
    },
})
