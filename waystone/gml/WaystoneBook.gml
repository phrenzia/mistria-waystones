// The list of waystones, in the game's own book.

function waystone_page(_note) constructor {
    self.journal = undefined;                                        // filled in by the game's own spawn function
    self.left = undefined;
    self.right = undefined;
    self.note = _note;

    static close = function() { waystone_rt().book = undefined; };

    static setup = function() {
        self.left_pilot = self.journal.new_pilot().allow_vertical_wrapping();
        self.right_pilot = self.journal.new_pilot();
        self.journal.left_page.set_sprite(spr_ui_journal_book_page_layout_quests_left);
        self.journal.right_page.set_sprite(spr_ui_journal_book_page_layout_quests_right);
        title_for_journal(ANCHOR.wrap_for_local("Waystones"), self.journal.left_header, spr_ui_hud_map_icon);
        title_for_journal(ANCHOR.wrap_for_local("Travel"), self.journal.right_header, spr_ui_journal_quests_details_icon);
        self.left = create_scroller(self.journal.left_body).subscribe_to_pilot(self.left_pilot);
        var _l = waystone_places(), _found = 0, _here = waystone_here();
        for (var _pass = 0; _pass < 2; _pass++) {                    // open places first
            for (var _i = 0; _i < array_length(_l); _i++) {
                var _k = _l[_i].key, _open = waystone_open(_k);
                if (_open != (_pass == 0)) { continue; }
                _found += _open;
                self.row(_k, _open, _k == _here);
            }
        }
        self.found = _found;
        self.talk();
        ANCHOR.set_active_pilot(self.left_pilot);
    };
    static talk = function() {
        if (self.right != undefined) { self.right.free(); }
        self.right_pilot.reset();
        self.right = create_scroller(self.journal.right_body).subscribe_to_pilot(self.right_pilot);
        if (self.note != "") { self.block(self.note, CommonLutIndex.Red); }
        self.block("Pick a place on the left to go there.", CommonLutIndex.Standard);
        self.block(string(int64(self.found)) + " of " + string(int64(array_length(waystone_places()))) + " waystones found", CommonLutIndex.Green);
        self.block("Walk into a new area once and its waystone is added.", CommonLutIndex.Gray);
        self.block(waystone_cfg().home_key + " takes you straight home.", CommonLutIndex.Gray);
    };
    static pick = function(_key) {
        self.note = waystone_travel(_key);
        if (self.note == "") { self.journal.close(); } else { self.talk(); }
    };

    static row = function(_key, _open, _here) {
        var _w = self.left.canvas.get_width() - 34, _t = _open ? waystone_name(_key) : "???";
        var _small = !_open ? "Not visited yet" : (_here ? "You're in this area" : "Go there");
        var _h = ANCHOR.text_height(_t, _w, undefined, undefined, true);
        var _el = self.left.new_element(max(26, _h + ANCHOR.text_height(_small, _w, undefined, undefined, true) + 9)).add_to_pilot(self.left_pilot, true);
        var _spr = _open && _key != "mines_entry" ? try_string_to_asset("spr_ui_map_tab_icon_" + _key) : try_string_to_asset("spr_waystone_icon");
        if (_spr != undefined) { ANCHOR.sprite(_el).set_align(Align.LeftIn, Align.Middle).set_x(5).set_sprite(_spr).set_alpha(_open ? 1 : 0.4); }
        self.put(_el, _t, 28, 4, _w, _open ? CommonLutIndex.Standard : CommonLutIndex.Gray);
        self.put(_el, _small, 28, 4 + _h, _w, _open && !_here ? CommonLutIndex.Green : CommonLutIndex.Gray);
        _el.set_tap_callback(function(_me, _k) { _me.pick(_k); }, [self, _key]);
    };
    static put = function(_parent, _t, _x, _y, _w, _lut) {
        ANCHOR.text(_parent).set_align(Align.LeftIn, Align.TopIn).set_xy(_x, _y).set_text(ANCHOR.reflow(_t, _w, ANCHOR.get_text_font(), true)).set_lut(COMMON_LUT, _lut);
    };
    static block = function(_t, _lut) {
        var _w = self.right.canvas.get_width() - 10;
        var _el = self.right.new_element(ANCHOR.text_height(_t, _w, undefined, undefined, true) + 9).add_to_pilot(self.right_pilot, true);
        self.put(_el, _t, 5, 4, _w, _lut);
    };
}
