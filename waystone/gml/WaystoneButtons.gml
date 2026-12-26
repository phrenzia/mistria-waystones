// Two buttons on the right of the hotbar: home and the list. They're part of the hotbar, so they come and
// go with it.

// Where the two go, measured from the hotbar's left edge. Beside it when there's room before the game's own
// buttons in the corner; otherwise on top of its right end, but never under the achievement guide's panel.
function waystone_button_spots() {
    var _w = ANCHOR.screen_canvas_size.x, _bar = floor((_w - 218) / 2);
    if (_w >= 570) { return [{ x: 218 + 12, y: 1 }, { x: 218 + 12 + 32, y: 1 }]; }
    var _edge = min(_bar + 218 + 8, global[$ "__mag"] != undefined ? _w - 149 : _w);
    var _chest = global[$ "__itemchest"];                           // the Item Chest mod adds one more to the right
    if (_chest != undefined && _chest[$ "cfg"] != undefined && _chest.cfg.show_button) { _edge -= 32; }
    return [{ x: _edge - 60 - _bar, y: -31 }, { x: _edge - 28 - _bar, y: -31 }];
}
function waystone_buttons_step() {
    var _rt = waystone_rt(), _bar = ANCHOR.get_menu(Menu.Toolbar), _b = _rt.buttons;
    if (_b != undefined && (_bar == undefined || _b.bar != _bar || _b.home.freed || _b.home.marked_for_death)) { _b = undefined; _rt.buttons = undefined; }
    if (_bar == undefined || !waystone_cfg().show_buttons) { return; }
    if (_b == undefined) {
        var _spr = try_string_to_asset("spr_waystone_button");
        if (_spr == undefined) { return; }
        _b = {
            bar: _bar,
            home: waystone_button(_bar, _spr, "spr_ui_map_tab_icon_farm", "home"),
            list: waystone_button(_bar, _spr, "spr_waystone_icon", "list"),
        };
        _rt.buttons = _b;
    }
    var _s = waystone_button_spots();
    _b.home.set_xy(_s[0].x, _s[0].y);
    _b.list.set_xy(_s[1].x, _s[1].y);
}
function waystone_button(_bar, _frame, _icon, _what) {
    var _n = ANCHOR.sprite(_bar.backplate)
        .set_align(Align.LeftIn, Align.Middle)
        .set_sprite(_frame)
        .set_speed(0)
        .set_tap_sound(undefined)
        .set_label("waystone_button_" + _what)
        .listen_for_hovers()
        .set_think_callback(waystone_button_think, [_what]);
    ANCHOR.sprite(_n).set_align(Align.Center, Align.Middle).set_sprite(string_to_asset(_icon));
    return _n;
}
// Mouse only, like the hotbar slots: the talk key must keep working while the pointer happens to rest here.
function waystone_button_think(_what) {
    var _rt = waystone_rt(), _b = _rt.buttons;
    if (_b == undefined) { return; }
    var _n = _what == "home" ? _b.home : _b.list, _over = _n.is_hovered();
    _n.set_index(_over ? 1 : 0);
    if (!_over) { if (_rt.pressed == _what) { _rt.pressed = ""; } return; }
    if (INPUT.take_press(InputId.LeftMouse)) { _rt.pressed = _what; }
    if (_rt.pressed == _what && mouse_check_button_released(mb_left)) {
        _rt.pressed = "";
        TANGO.play("SoundEffects/UI/UIClick");
        if (_what == "home") { waystone_key_home(); } else { waystone_open_list(); }
    }
}
