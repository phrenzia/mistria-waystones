// Mistria Waystones - boot. Only declarations and registrations run here; the game is still loading.

#macro WAYSTONE_VERSION "0.1.0"
#macro WAYSTONE_NAME "waystone"

function waystone_register_callbacks() {
    var _rt = waystone_rt();
    if (_rt.registered) { return; }
    _rt.registered = true;
    mmapi_on("game.title_entered", waystone_on_title);
    mmapi_modsave_register(WAYSTONE_NAME, waystone_save_collect, waystone_save_apply);
    mmapi_register(waystone_tick);
}

mmapi_mod_declare(WAYSTONE_NAME, WAYSTONE_VERSION);
waystone_register_callbacks();
