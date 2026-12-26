// A network of flat stones, one in each main area. The travelling itself is the game's own teleport, the one
// the chalice at the mines uses; this mod adds the stones, the list and the rules.

function waystone_rt() {
    if (global[$ "__waystone"] == undefined) {
        global.__waystone = {
            registered: false,
            hotkeys: false,
            cfg: undefined,
            tick: 0,
            seen: {},              // areas you've walked into yourself
            seeded: false,         // whether places from before this mod have been looked up
            stone: undefined,      // the stone in this room
            stone_at: undefined,
            pending: undefined,    // where to go once the window has closed
            busy: 0,               // counts down after a trip starts
            book: undefined,
            buttons: undefined,
            pressed: "",
        };
    }
    return global.__waystone;
}
// Every spot is open ground in the game's maps, in all seasons and festivals: clear of doorways, of anything that's
// built or upgraded there, and of things that grow back every day.
function waystone_places() {
    static _l = [
        { key: "farm", x: 852, y: 346 },                  // beside your front door, where furniture can't go
        { key: "town", x: 1096, y: 1084 },
        { key: "eastern_road", x: 800, y: 1472 },
        { key: "narrows", x: 1352, y: 880 },
        { key: "haydens_farm", x: 1184, y: 680 },
        { key: "beach", x: 1720, y: 279 },
        { key: "mines_entry", x: 216, y: 208 },
        { key: "western_ruins", x: 1640, y: 1004 },
        { key: "summit", x: 1016, y: 742 },
        { key: "deep_woods", x: 1416, y: 1368 },
    ];
    return _l;
}
function waystone_place(_key) {
    var _l = waystone_places();
    for (var _i = 0; _i < array_length(_l); _i++) { if (_l[_i].key == _key) { return _l[_i]; } }
    return undefined;
}
function waystone_name(_key) {
    if (_key == "farm") { return "Home"; }
    var _n = LOCATIONS[string_to_location_id(_key)].name;
    return _n == undefined ? _key : local_get(_n);
}
function waystone_here() { return CURRENT_LOCATION_ID == undefined ? "" : location_id_to_string(CURRENT_LOCATION_ID); }

// Settings live in mod_data/waystone/waystone.json
function waystone_cfg() {
    var _rt = waystone_rt();
    if (_rt.cfg != undefined) { return _rt.cfg; }
    var _src = mmapi_config_read_valid(WAYSTONE_NAME, 1);
    _rt.cfg = {
        list_key: waystone_cfg_key(_src, "list_key", "L"),
        home_key: waystone_cfg_key(_src, "home_key", "SHIFT+L"),
        show_buttons: mmapi_config_bool(_src, "show_buttons", true),
    };
    mmapi_config_write(WAYSTONE_NAME, 1, _rt.cfg);
    return _rt.cfg;
}
function waystone_cfg_key(_src, _name, _def) {
    var _v = _src[$ _name];
    return is_string(_v) && mmapi_hotkey_binding_from_name(_v) != undefined ? _v : _def;
}

// ---- which places are open ----
// The game counts visits, but story scenes add to that count too. So this mod notes for itself when you're
// somewhere and in control. The game's count is only a second check, for when an older save is loaded.
function waystone_visits(_key) { return GAME_STATS.location_visits[$ _key] ?? 0; }
function waystone_road_open(_key) {
    if (_key == "summit") { return world_mod_enabled(WorldMod.NarrowsStairs); }
    if (_key == "deep_woods") { return world_mod_enabled(WorldMod.ThornyStairs); }
    return true;
}
function waystone_open(_key) {
    if (_key == "farm") { return true; }
    return waystone_rt().seen[$ _key] == true && waystone_visits(_key) > 0 && waystone_road_open(_key);
}
function waystone_note_place() {
    var _rt = waystone_rt();
    if (!_rt.seeded) {
        // places visited before the mod was added; the mines only count once you've been down there
        _rt.seeded = true;
        var _l = waystone_places();
        for (var _i = 0; _i < array_length(_l); _i++) {
            var _k = _l[_i].key;
            if (waystone_visits(_k == "mines_entry" ? "dungeon" : _k) > 0 && waystone_road_open(_k)) { _rt.seen[$ _k] = true; }
        }
    }
    var _h = waystone_here();
    if (waystone_place(_h) != undefined) { _rt.seen[$ _h] = true; }
}
function waystone_save_collect() { return { version: 1, seen: waystone_rt().seen }; }
function waystone_save_apply(_data) {
    var _rt = waystone_rt();
    waystone_on_title(undefined);
    if (is_struct(_data) && _data[$ "version"] == 1 && is_struct(_data[$ "seen"])) { _rt.seen = _data.seen; _rt.seeded = true; }
}
function waystone_on_title(_ctx) {
    var _rt = waystone_rt();
    _rt.seen = {}; _rt.seeded = false;
    _rt.pending = undefined; _rt.busy = 0;
    _rt.book = undefined; _rt.pressed = "";
}

// ---- travelling ----
// Why you can't go there right now, or "" when you can.
function waystone_blocked(_key) {
    if (!waystone_open(_key)) { return "You haven't been there yet. Walk there once to add it."; }
    if (is_special_dungeon_room(room())) { return "You can't travel from here."; }
    if (obj_ari.is_mounted()) { return "Get off your mount first."; }
    if (obj_ari.is_swimming()) { return "Get out of the water first."; }
    if (CLOCK.time >= hours(25) + minutes(45)) { return "It's too late to travel."; }
    if (_key == "summit" && FESTIVALS[FestivalId.ShootingStar].is_today()) { return "Walk up for the festival today."; }
    return "";
}
// The stone itself, or right next to it when something lies or grows on it.
function waystone_landing(_key) {
    var _p = waystone_place(_key), _grid = GRIDS[string_to_location_id(_key)];
    static _try = [[0, 2], [0, 20], [-24, 2], [24, 2], [0, -16], [-24, 20], [24, 20]];
    if (_grid == undefined) { return { x: _p.x, y: _p.y + 2 }; }
    for (var _i = 0; _i < array_length(_try); _i++) {
        var _x = _p.x + _try[_i][0], _y = _p.y + _try[_i][1], _free = true;
        for (var _dx = -8; _dx <= 8 && _free; _dx += 8) {
            for (var _dy = -8; _dy <= 8 && _free; _dy += 8) {
                var _ni = _grid.try_node_index_for_cell((_x + _dx) div 8, (_y + _dy) div 8);
                if (_ni == undefined || _grid.node_object_id[_ni] != undefined) { _free = false; }
            }
        }
        if (_free) { return { x: _x, y: _y }; }
    }
    return { x: _p.x, y: _p.y + 2 };
}
function waystone_go(_key) {
    var _rt = waystone_rt(), _to = waystone_landing(_key), _loc = string_to_location_id(_key);
    _rt.busy = 60 * 8;
    if (_loc != CURRENT_LOCATION_ID) { ari_teleport_to_room(_loc, _to.x, _to.y); return; }
    // already in this area: no need to load it again, just fade across
    obj_ari.fsm.change_state(PlayerState.Dummy);
    TANGO.play("SoundEffects/Entrances/Teleport", obj_ari.x, obj_ari.y);
    SCREEN_FADER.fade_out(FADE_SPEED_TRANSITION, function(_x, _y) {
        if (instance_exists(obj_ari)) {
            obj_ari.x = _x;
            obj_ari.y = _y;
            obj_ari.set_cardinal(Cardinal.South);
            CAMERA.follow_instance_instant(obj_ari);
            obj_ari.fsm.change_state(PlayerState.Default);
            TANGO.play("SoundEffects/Entrances/TeleportEnd", _x, _y);
        }
        waystone_rt().busy = 0;
        SCREEN_FADER.fade_in(FADE_SPEED_TRANSITION);
    }, [_to.x, _to.y]);
}
// From the list, a key or a button. Returns the reason when it doesn't work.
function waystone_travel(_key) {
    var _why = waystone_blocked(_key);
    if (_why == "") { waystone_rt().pending = _key; }
    return _why;
}

// ---- the stone in the room ----
// It borrows a small, simple object of the game (an invisible doorway used in one single room), which
// already knows how to be looked at and used. Its own action is swapped for this mod's list.
function waystone_stone_step() {
    var _rt = waystone_rt(), _p = waystone_place(waystone_here());
    if (_rt.stone != undefined && (!instance_exists(_rt.stone) || _rt.stone_at != room())) { _rt.stone = undefined; }
    if (_p == undefined || _rt.stone != undefined || TAXI.is_traveling()) { return; }
    var _spr = try_string_to_asset("spr_waystone");
    if (_spr == undefined) { return; }
    var _s = instance_create_depth(_p.x, _p.y, get_floor_depth(), obj_void_teleport);
    _s.interactions.clear();
    _s.register_interaction(InputId.Interact, "misc_local/teleport", waystone_open_list, waystone_can_use);
    _s.sprite_index = _spr;
    _s.depth = get_floor_depth();
    _s.visible = true;
    _rt.stone = _s;
    _rt.stone_at = room();
}

// ---- every frame ----
function waystone_in_world() { return instance_exists(Game) && instance_exists(obj_ari) && is_world_room(room()) && ARI != undefined && GAME_STATS != undefined; }
function waystone_tick() {
    var _rt = waystone_rt();
    _rt.tick++;
    if (!_rt.hotkeys) {
        _rt.hotkeys = true;
        waystone_bind(waystone_cfg().list_key, waystone_key_list);
        waystone_bind(waystone_cfg().home_key, waystone_key_home);
    }
    if (!waystone_in_world()) { return; }
    waystone_stone_step();
    waystone_buttons_step();
    if (game_paused()) { return; }
    if (_rt.busy > 0) { _rt.busy--; if (!TAXI.is_traveling() && obj_ari.fsm.current_state_id() == PlayerState.Default && _rt.busy < 60 * 7) { _rt.busy = 0; } }
    if (MIST.is_running() || TAXI.is_traveling()) { return; }
    if (_rt.tick % 20 == 0 && ARI.end_of_day_status == undefined) { waystone_note_place(); }
    if (_rt.pending != undefined) {
        var _key = _rt.pending;
        _rt.pending = undefined;
        if (waystone_free() && waystone_blocked(_key) == "") { waystone_go(_key); }
    }
}
function waystone_bind(_name, _fn) {
    var _b = mmapi_hotkey_binding_from_name(_name);
    if (_b != undefined) { mmapi_hotkey_register_binding(_b, _fn); }
}
// Nothing else is going on: no window, scene, trip, bedtime or tool swing.
function waystone_free() {
    var _st = obj_ari.fsm.current_state_id();
    return waystone_rt().busy == 0 && !game_paused() && !MIST.is_running() && !TAXI.is_traveling() && ANCHOR.text_input_node == undefined
        && ARI.end_of_day_status == undefined && _st != PlayerState.Dummy && (obj_ari.is_in_normal_state() || obj_ari.is_mounted());
}
// The stone only answers when you stand on it and there's nobody and nothing else to use close by. Talking to
// someone, picking something up or climbing down the mines always comes first.
function waystone_can_use() {
    var _s = waystone_rt().stone;
    if (_s == undefined || !waystone_free()) { return false; }
    var _dx = (obj_ari.x - _s.x) / 22, _dy = (obj_ari.y - _s.y) / 15;
    if (_dx * _dx + _dy * _dy > 1) { return false; }
    for (var _i = 0, _n = INTERACTABLES.count(); _i < _n; _i++) {
        var _o = INTERACTABLES.get(_i);
        if (_o == undefined || _o == _s || !instance_exists(_o) || point_distance(obj_ari.x, obj_ari.y, _o.x, _o.y) > 36) { continue; }
        if (_o.has_potential_interactions()) { return false; }
    }
    return true;
}
function waystone_key_list() {
    if (!waystone_in_world()) { return; }
    var _b = waystone_rt().book;
    if (_b != undefined && !_b.close_requested && ANCHOR.open_menus.contains(_b)) { _b.close(); return; }
    waystone_open_list();
}
function waystone_open_list() { waystone_show(""); }
function waystone_show(_note) {
    if (!waystone_in_world() || !waystone_free()) { return; }
    obj_ari.set_idle_simple();
    waystone_note_place();
    var _page = new waystone_page(_note);
    waystone_rt().book = spawn_baby_journal(_page);
    _page.setup();
}
// Straight home. When that's not possible, the list opens and says why.
function waystone_key_home() {
    if (!waystone_in_world() || !waystone_free()) { return; }
    var _why = waystone_travel("farm");
    if (_why != "") { waystone_show(_why); }
}
