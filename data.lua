local styles                          = data.raw["gui-style"].default

styles["cpln_content_frame"]          = {
    type = "frame_style",
    parent = "inside_shallow_frame_with_padding",
    vertically_stretchable = "on"
}

styles["cpln_vertical_content_frame"] = {
    type = "frame_style",
    parent = "inside_shallow_frame_with_padding",
    vertically_stretchable = "on",
    direction = "vertical"
}

styles["cpln_body"]                   = {
    type = "frame_style",

}

styles["cpln_line"]                   = {
    type = "line_style",
    parent = "inside_shallow_frame_with_padding_line",
}

styles["cpln_rule_button"]            = {
    type = "button_style",
}

data:extend({
    {
        type = "shortcut",
        name = "cpln_toggle_gui",
        action = "lua",
        icon = "__base__/graphics/icons/shortcut-toolbar/mip/new-blueprint-book-x56.png",
        small_icon = "__base__/graphics/icons/shortcut-toolbar/mip/new-blueprint-book-x24.png",
        icon_size = 56,
        small_icon_size = 24,
    }
})
