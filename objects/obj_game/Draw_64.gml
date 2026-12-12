var _gw = display_get_gui_width();
var _gh = display_get_gui_height();
draw_clear(make_color_rgb(13, 20, 38));
draw_set_font(-1);
draw_set_alpha(1);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

var fit_text_scale = function(_text, _available_width, _maximum_scale) {
    return min(_maximum_scale, _available_width / max(1, string_width(_text)));
};

var draw_exalted_text = function(_x, _y, _text) {
    draw_set_color(c_black);
    draw_text(_x - 2, _y, _text);
    draw_text(_x + 2, _y, _text);
    draw_text(_x, _y - 2, _text);
    draw_text(_x, _y + 2, _text);
    draw_text(_x - 2, _y - 2, _text);
    draw_text(_x + 2, _y - 2, _text);
    draw_text(_x - 2, _y + 2, _text);
    draw_text(_x + 2, _y + 2, _text);
    draw_set_color(rarity_colors[4]);
    draw_text(_x, _y, _text);
};

var draw_account_identity = function(_x, _y) {
    draw_set_halign(fa_left);
    draw_set_color(make_color_rgb(35, 48, 70));
    draw_text_transformed(_x, _y, account_username, 1.15, 1.15, 0);
    if (account_verified) {
        var _badge_x = _x + string_width(account_username) * 1.15 + 19;
        draw_set_color(make_color_rgb(45, 145, 245));
        draw_circle(_badge_x, _y, 13, false);
        draw_set_color(c_white);
        draw_line_width(_badge_x - 7, _y, _badge_x - 2, _y + 6, 3);
        draw_line_width(_badge_x - 2, _y + 6, _badge_x + 8, _y - 6, 3);
    }
    draw_set_halign(fa_center);
};

var draw_pet_sprite_fit = function(_sprite, _left, _top, _width, _height, _alpha) {
    if (_sprite == -1) return;
    var _bbox_left = sprite_get_bbox_left(_sprite);
    var _bbox_right = sprite_get_bbox_right(_sprite);
    var _bbox_top = sprite_get_bbox_top(_sprite);
    var _bbox_bottom = sprite_get_bbox_bottom(_sprite);
    var _visible_width = max(1, _bbox_right - _bbox_left + 1);
    var _visible_height = max(1, _bbox_bottom - _bbox_top + 1);
    var _sprite_scale = min(_width / _visible_width, _height / _visible_height);
    var _center_x = _left + _width * 0.5;
    var _center_y = _top + _height * 0.5;
    var _draw_x = _center_x - (_bbox_left + _bbox_right) * 0.5 * _sprite_scale;
    var _draw_y = _center_y - (_bbox_top + _bbox_bottom) * 0.5 * _sprite_scale;
    var _animation_ms = get_timer() div 1000;
    var _frame_count = sprite_get_number(_sprite);
    var _is_lucky_jack = _sprite == LuckyJack || _sprite == LuckyJackLevel2 || _sprite == LuckyJackLevel3 || _sprite == LuckyJackLevel4 || _sprite == LuckyJackLevel5;
    var _frame_duration = _is_lucky_jack ? 185 : 125;
    var _frame = (_frame_count > 1) ? ((_animation_ms div _frame_duration) mod _frame_count) : 0;
    if (_is_lucky_jack) _draw_y += sin(_animation_ms / 240) * max(1, _sprite_scale * 2.5);
    draw_sprite_ext(_sprite, _frame, _draw_x, _draw_y, _sprite_scale, _sprite_scale, 0, c_white, _alpha);
    if (_sprite == LuckyJackLevel2 || _sprite == LuckyJackLevel3) {
        var _clover_period = (_sprite == LuckyJackLevel3) ? 2000 : 5000;
        var _clover_cycle = (_animation_ms mod _clover_period) / _clover_period;
        var _clover_visible_part = 0.7;
        if (_clover_cycle < _clover_visible_part) {
            var _clover_progress = _clover_cycle / _clover_visible_part;
            var _clover_pass = _animation_ms div _clover_period;
            var _clover_seed = _clover_pass + (_sprite == LuckyJackLevel3 ? 17 : 3);
            var _clover_reverse = (_clover_pass mod 2) == 1;
            var _clover_start_x = _clover_reverse ? _left + _width * 1.12 : _left - _width * 0.12;
            var _clover_end_x = _clover_reverse ? _left - _width * 0.12 : _left + _width * 1.12;
            var _clover_base = 0.38 + frac(abs(sin(_clover_seed * 2.17))) * 0.3;
            var _clover_arc = 0.08 + frac(abs(sin(_clover_seed * 4.31))) * 0.16;
            var _clover_x = lerp(_clover_start_x, _clover_end_x, _clover_progress);
            var _clover_y = _top + _height * (_clover_base - sin(_clover_progress * pi) * _clover_arc);
            var _clover_size = 0.18 + frac(abs(sin(_clover_seed * 6.13))) * 0.09;
            var _clover_scale = min(_width, _height) * _clover_size / 128;
            var _clover_turns = 0.65 + frac(abs(sin(_clover_seed * 8.71))) * 1.35;
            var _clover_rotation = (_clover_reverse ? -1 : 1) * _clover_progress * 360 * _clover_turns;
            draw_sprite_ext(LuckyJackFlyingClover, 0, _clover_x, _clover_y, _clover_scale, _clover_scale, _clover_rotation, c_white, _alpha);
        }
    }
};

var draw_pet_sprite_fit_bounds = function(_sprite, _left, _top, _width, _height, _alpha, _bbox_left, _bbox_top, _bbox_right, _bbox_bottom) {
    if (_sprite == -1) return;
    var _visible_width = max(1, _bbox_right - _bbox_left + 1);
    var _visible_height = max(1, _bbox_bottom - _bbox_top + 1);
    var _sprite_scale = min(_width / _visible_width, _height / _visible_height);
    var _center_x = _left + _width * 0.5;
    var _center_y = _top + _height * 0.5;
    var _draw_x = _center_x - (_bbox_left + _bbox_right) * 0.5 * _sprite_scale;
    var _draw_y = _center_y - (_bbox_top + _bbox_bottom) * 0.5 * _sprite_scale;
    draw_sprite_ext(_sprite, 0, _draw_x, _draw_y, _sprite_scale, _sprite_scale, 0, c_white, _alpha);
};

if (string_pos("account_", screen) == 1) {
    draw_clear(c_white);
    draw_set_color(make_color_rgb(212, 160, 20));
    draw_text_transformed(_gw * 0.5, 105, "BATTLEPETS ONLINE", 2.35, 2.35, 0);
    draw_set_color(make_color_rgb(50, 62, 85));
    if (screen == "account_login") {
        draw_text_transformed(_gw * 0.5, 190, "LOG IN", 1.7, 1.7, 0);
        var _login_labels = ["EMAIL OR UNIQUE USERNAME", "PASSWORD"];
        var _login_values = [account_email, string_repeat("*", string_length(account_password))];
        for (var _login_draw = 0; _login_draw < 2; _login_draw++) {
            var _login_top = 285 + _login_draw * 85;
            draw_set_color(_login_draw == account_field ? make_color_rgb(220, 235, 255) : make_color_rgb(238, 242, 248)); draw_roundrect(450, _login_top, 1150, _login_top + 60, false);
            draw_set_halign(fa_left); draw_set_color(make_color_rgb(70, 85, 110)); draw_text(475, _login_top - 20, _login_labels[_login_draw]); draw_text(475, _login_top + 30, _login_values[_login_draw]); draw_set_halign(fa_center);
        }
        draw_set_color(make_color_rgb(70, 145, 220)); draw_roundrect(555, 485, 1045, 545, false); draw_set_color(c_white); draw_text(_gw * 0.5, 515, account_busy ? "CONNECTING..." : "LOG IN");
        draw_set_color(make_color_rgb(80, 175, 135)); draw_roundrect(555, 575, 790, 635, false); draw_set_color(c_white); draw_text(672, 605, "F2 - SIGN UP");
        draw_set_color(make_color_rgb(95, 108, 132)); draw_roundrect(810, 575, 1045, 635, false); draw_set_color(c_white); draw_text(927, 605, "F3 - OFFLINE");
        draw_set_color(make_color_rgb(75, 88, 112)); draw_roundrect(650, 660, 950, 715, false); draw_set_color(c_white); draw_text(_gw * 0.5, 687, "F5 - FORGOT PASSWORD");
        draw_set_color(make_color_rgb(70, 145, 220)); draw_roundrect(650, 735, 950, 790, false); draw_set_color(c_white); draw_text(_gw * 0.5, 762, "F6 - VERIFY EMAIL");
    } else if (screen == "account_signup") {
        draw_text_transformed(_gw * 0.5, 165, "CREATE TEST ACCOUNT", 1.5, 1.5, 0);
        var _signup_labels = ["INVITE CODE", "EMAIL", "PASSWORD (10+ CHARACTERS)", "UNIQUE USERNAME", "DISPLAY NAME"];
        var _signup_values = [account_invite, account_email, string_repeat("*", string_length(account_password)), account_new_username, account_display_name];
        for (var _signup_draw = 0; _signup_draw < 5; _signup_draw++) {
            var _signup_top = 230 + _signup_draw * 82;
            draw_set_color(_signup_draw == account_field ? make_color_rgb(220, 235, 255) : make_color_rgb(238, 242, 248)); draw_roundrect(410, _signup_top, 1190, _signup_top + 58, false);
            draw_set_halign(fa_left); draw_set_color(make_color_rgb(70, 85, 110)); draw_text(435, _signup_top - 18, _signup_labels[_signup_draw]); draw_text(435, _signup_top + 29, _signup_values[_signup_draw]); draw_set_halign(fa_center);
        }
        draw_set_color(make_color_rgb(80, 175, 135)); draw_roundrect(555, 665, 1045, 725, false); draw_set_color(c_white); draw_text(_gw * 0.5, 695, account_busy ? "CREATING..." : "CREATE ACCOUNT");
        draw_set_color(make_color_rgb(95, 108, 132)); draw_text(_gw * 0.5, 765, "TAB changes field    |    ESC returns to login");
    } else if (screen == "account_verify") {
        draw_text_transformed(_gw * 0.5, 225, "CHECK THE TEST EMAIL", 1.6, 1.6, 0);
        draw_set_color(make_color_rgb(75, 88, 112)); draw_text(_gw * 0.5, 285, "Enter the six-digit code sent for " + account_email);
        draw_set_color(make_color_rgb(220, 235, 255)); draw_roundrect(570, 355, 1030, 425, false); draw_set_color(make_color_rgb(38, 50, 72)); draw_text_transformed(_gw * 0.5, 390, account_code, 1.8, 1.8, 0);
        draw_set_color(make_color_rgb(70, 145, 220)); draw_roundrect(555, 470, 1045, 535, false); draw_set_color(c_white); draw_text(_gw * 0.5, 502, account_busy ? "VERIFYING..." : "VERIFY EMAIL");
        draw_set_color(make_color_rgb(95, 108, 132)); draw_text(_gw * 0.5, 600, "ENTER verifies    |    ESC returns to login");
    } else if (screen == "account_forgot") {
        draw_text_transformed(_gw * 0.5, 225, "RESET PASSWORD", 1.6, 1.6, 0);
        draw_set_color(make_color_rgb(75, 88, 112)); draw_text(_gw * 0.5, 285, "Enter your account email. The response is the same whether it exists or not.");
        draw_set_color(make_color_rgb(220, 235, 255)); draw_roundrect(450, 355, 1150, 425, false); draw_set_halign(fa_left); draw_set_color(make_color_rgb(38, 50, 72)); draw_text(475, 390, account_email); draw_set_halign(fa_center);
        draw_set_color(make_color_rgb(70, 145, 220)); draw_roundrect(555, 470, 1045, 535, false); draw_set_color(c_white); draw_text(_gw * 0.5, 502, account_busy ? "REQUESTING..." : "SEND RESET CODE");
        draw_set_color(make_color_rgb(95, 108, 132)); draw_text(_gw * 0.5, 600, "ENTER requests a code    |    ESC returns to login");
    } else {
        draw_text_transformed(_gw * 0.5, 205, "CHOOSE A NEW PASSWORD", 1.55, 1.55, 0);
        var _reset_labels = ["SIX-DIGIT CODE", "NEW PASSWORD (10+ CHARACTERS)"];
        var _reset_values = [account_code, string_repeat("*", string_length(account_new_password))];
        for (var _reset_draw = 0; _reset_draw < 2; _reset_draw++) {
            var _reset_top = 300 + _reset_draw * 100;
            draw_set_color(_reset_draw == account_field ? make_color_rgb(220, 235, 255) : make_color_rgb(238, 242, 248)); draw_roundrect(450, _reset_top, 1150, _reset_top + 65, false);
            draw_set_halign(fa_left); draw_set_color(make_color_rgb(70, 85, 110)); draw_text(475, _reset_top - 20, _reset_labels[_reset_draw]); draw_text(475, _reset_top + 32, _reset_values[_reset_draw]); draw_set_halign(fa_center);
        }
        draw_set_color(make_color_rgb(70, 145, 220)); draw_roundrect(555, 535, 1045, 600, false); draw_set_color(c_white); draw_text(_gw * 0.5, 567, account_busy ? "RESETTING..." : "RESET PASSWORD");
        draw_set_color(make_color_rgb(95, 108, 132)); draw_text(_gw * 0.5, 660, "TAB changes field    |    ESC returns to login");
    }
    if (account_message != "" && account_message != "Connecting...") { draw_set_color(make_color_rgb(195, 55, 55)); draw_text(_gw * 0.5, 835, account_message); }
    exit;
}

if (screen == "starter_pack") {
    draw_clear(c_white);
    draw_set_color(make_color_rgb(212, 160, 20));
    draw_text_transformed(_gw * 0.5, 120, "WELCOME TO BATTLEPETS!", 2.1, 2.1, 0);
    draw_set_color(make_color_rgb(38, 50, 72));
    draw_text_transformed(_gw * 0.5, 205, "YOUR FREE STARTER BATTLEPET PACK", 1.45, 1.45, 0);
    draw_set_color(make_color_rgb(242, 246, 252));
    draw_roundrect(535, 275, 1065, 650, false);
    draw_set_color(make_color_rgb(80, 175, 135));
    draw_roundrect(610, 320, 990, 570, false);
    draw_set_color(c_white);
    draw_circle(_gw * 0.5, 420, 70, false);
    draw_set_color(make_color_rgb(80, 175, 135));
    draw_circle(_gw * 0.5, 435, 32, false);
    draw_circle(_gw * 0.5 - 42, 385, 18, false);
    draw_circle(_gw * 0.5 - 14, 365, 18, false);
    draw_circle(_gw * 0.5 + 14, 365, 18, false);
    draw_circle(_gw * 0.5 + 42, 385, 18, false);
    draw_set_color(make_color_rgb(38, 50, 72));
    draw_text(_gw * 0.5, 615, "Contains one starter: Rocko, Sid, or Goldy");
    draw_set_color(make_color_rgb(70, 145, 220));
    draw_roundrect(555, 700, 1045, 770, false);
    draw_set_color(c_white);
    draw_text_transformed(_gw * 0.5, 735, "OPEN PACK", 1.35, 1.35, 0);
    exit;
}

if (screen == "starter_pet") {
    draw_clear(c_white);
    var _starter_pet = catalog_pet_by_id(starter_reward_id);
    draw_set_color(make_color_rgb(212, 160, 20));
    draw_text_transformed(_gw * 0.5, 130, "YOU GOT A STARTER BATTLEPET!", 2, 2, 0);
    draw_set_color(make_color_rgb(238, 242, 248));
    draw_roundrect(455, 235, 1145, 660, false);
    draw_set_color(make_color_rgb(80, 175, 135));
    draw_circle(_gw * 0.5, 415, 115, false);
    draw_set_color(c_white);
    draw_text_transformed(_gw * 0.5, 415, string_char_at(_starter_pet.name, 1), 5, 5, 0);
    draw_set_color(make_color_rgb(38, 50, 72));
    draw_text_transformed(_gw * 0.5, 570, _starter_pet.name, 2.2, 2.2, 0);
    draw_text(_gw * 0.5, 620, string(_starter_pet.max_health) + " HEALTH  |  " + _starter_pet.basic.name + " - " + string(_starter_pet.basic.damage) + " DAMAGE");
    draw_set_color(make_color_rgb(70, 145, 220));
    draw_roundrect(555, 710, 1045, 780, false);
    draw_set_color(c_white);
    draw_text_transformed(_gw * 0.5, 745, "CONTINUE", 1.35, 1.35, 0);
    exit;
}

if (screen == "starter_coins") {
    draw_clear(c_white);
    draw_set_color(make_color_rgb(212, 160, 20));
    draw_text_transformed(_gw * 0.5, 150, "ONE MORE WELCOME GIFT!", 2.1, 2.1, 0);
    draw_set_color(make_color_rgb(255, 232, 120));
    draw_circle(_gw * 0.5, 410, 135, false);
    draw_set_color(make_color_rgb(177, 122, 12));
    draw_circle(_gw * 0.5, 410, 112, true);
    draw_text_transformed(_gw * 0.5, 405, "20", 4.5, 4.5, 0);
    draw_set_color(make_color_rgb(38, 50, 72));
    draw_text_transformed(_gw * 0.5, 585, "BATTLE COINS", 1.8, 1.8, 0);
    draw_set_color(make_color_rgb(80, 175, 135));
    draw_roundrect(555, 700, 1045, 770, false);
    draw_set_color(c_white);
    draw_text_transformed(_gw * 0.5, 735, "COLLECT 20 COINS", 1.35, 1.35, 0);
    exit;
}

if (screen == "pause") {
    draw_set_color(make_color_rgb(255, 210, 70));
    draw_text_transformed(_gw * 0.5, 225, "LEAVE THIS MATCH?", 2.25, 2.25, 0);
    draw_set_color(make_color_rgb(165, 185, 220));
    draw_text(_gw * 0.5, 300, "Your current Bot or Local match will not be saved if you leave.");

    draw_set_color(make_color_rgb(38, 58, 91));
    draw_roundrect(_gw * 0.5 - 300, 365, _gw * 0.5 + 300, 565, false);
    draw_set_color(c_white);
    draw_text_transformed(_gw * 0.5, 410, "R  -  RESUME MATCH", 1.5, 1.5, 0);
    draw_text_transformed(_gw * 0.5, 475, "M  -  RETURN TO MAIN MENU", 1.5, 1.5, 0);
    draw_set_color(make_color_rgb(255, 125, 110));
    draw_text_transformed(_gw * 0.5, 540, "X  -  EXIT BATTLEPETS", 1.5, 1.5, 0);
    draw_set_color(make_color_rgb(150, 170, 205));
    draw_text(_gw * 0.5, 630, "ESC also resumes the match");
    exit;
}

if (screen == "main") {
    draw_clear(c_white);
    draw_account_identity(35, 40);
    if (account_refresh_token != "") {
        draw_set_color(make_color_rgb(75, 88, 112));
        draw_roundrect(1360, 75, 1580, 120, false);
        draw_set_color(c_white);
        draw_text(1470, 97, "F4 - LOG OUT");
    }
    if (title_font != -1) draw_set_font(title_font);
    var _main_logo_scale = title_font == -1 ? fit_text_scale("BATTLEPETS", _gw - 230, 14) : min(1, (_gw - 230) / max(1, string_width("BATTLEPETS")));
    draw_set_color(make_color_rgb(62, 45, 10));
    draw_text_transformed(_gw * 0.5 + 5, 215, "BATTLEPETS", _main_logo_scale, _main_logo_scale, 0);
    draw_set_color(make_color_rgb(212, 160, 20));
    draw_text_transformed(_gw * 0.5, 210, "BATTLEPETS", _main_logo_scale, _main_logo_scale, 0);
    draw_set_font(-1);
    draw_set_color(make_color_rgb(13, 20, 38));
    draw_text_transformed(_gw * 0.5, 390, "ENTER / SPACE  -  PLAY", 1.5, 1.5, 0);
    draw_text_transformed(_gw * 0.5, 460, "T  -  TUTORIAL", 1.5, 1.5, 0);
    draw_set_color(make_color_rgb(75, 88, 112));
    draw_text(_gw * 0.5, 600, "Turn-based free-for-all battles for 2-8 players");
    exit;
}

if (screen == "hub") {
    draw_clear(c_white);
    draw_account_identity(35, 40);
    draw_set_color(make_color_rgb(212, 160, 20));
    draw_text_transformed(_gw * 0.5, 130, "BATTLEPETS", 2.4, 2.4, 0);
    draw_set_halign(fa_right);
    draw_text_transformed(_gw - 35, 35, "BATTLE COINS: " + string(battle_coins), 1.25, 1.25, 0);
    draw_set_halign(fa_center);
    var _hub_names = ["INVENTORY", "PLAY", "SHOP"];
    var _hub_keys = ["I", "P", "S"];
    var _hub_descriptions = ["View pets, duplicates, and sell values.", "Bot and local Battlepet battles.", "Spend Battle Coins on pets and packs."];
    var _hub_colors = [make_color_rgb(80, 175, 135), make_color_rgb(75, 175, 255), make_color_rgb(155, 85, 205)];
    for (var _hub_index = 0; _hub_index < 3; _hub_index++) {
        var _hub_x = 238 + _hub_index * 375;
        draw_set_color(_hub_index == hub_cursor ? make_color_rgb(225, 235, 250) : make_color_rgb(238, 242, 248));
        draw_roundrect(_hub_x, 285, _hub_x + 340, 555, false);
        draw_set_color(_hub_colors[_hub_index]);
        draw_rectangle(_hub_x, 285, _hub_x + 340, 302, false);
        draw_text_transformed(_hub_x + 170, 350, _hub_keys[_hub_index] + " - " + _hub_names[_hub_index], 1.45, 1.45, 0);
        draw_set_color(make_color_rgb(38, 50, 72));
        draw_text_ext(_hub_x + 170, 430, _hub_descriptions[_hub_index], 20, 290);
    }
    draw_set_color(make_color_rgb(75, 88, 112));
    draw_text(_gw * 0.5, 720, "LEFT / RIGHT + ENTER, or left-click a card    |    ESC - Title");
    exit;
}

if (screen == "shop") {
    draw_clear(c_white);
    draw_set_halign(fa_right);
    draw_set_color(make_color_rgb(212, 160, 20));
    draw_text_transformed(_gw - 35, 35, "BATTLE COINS: " + string(battle_coins), 1.25, 1.25, 0);
    draw_set_halign(fa_center);
    draw_set_color(make_color_rgb(212, 160, 20));
    draw_text_transformed(_gw * 0.5, 135, "BATTLEPETS SHOP", 2.25, 2.25, 0);
    draw_set_color(make_color_rgb(75, 88, 112));
    draw_text(_gw * 0.5, 195, "Build your collection with Battle Coins");

    var _shop_width = 340;
    var _shop_gap = 35;
    var _shop_start = _gw * 0.5 - (_shop_width * 1.5 + _shop_gap);
    var _shop_names = ["BATTLEPETS", "PET PACKS", "BATTLE COINS"];
    var _shop_descriptions = ["Purchase a specific published pet.", "Open a pack containing exactly two pets.", "Parent-only purchases after release approval."];
    var _shop_colors = [make_color_rgb(75, 175, 255), make_color_rgb(150, 90, 190), make_color_rgb(212, 160, 20)];
    for (var _shop_index = 0; _shop_index < 3; _shop_index++) {
        var _shop_x = _shop_start + _shop_index * (_shop_width + _shop_gap);
        draw_set_color(make_color_rgb(238, 242, 248));
        draw_roundrect(_shop_x, 285, _shop_x + _shop_width, 555, false);
        draw_set_color(_shop_colors[_shop_index]);
        draw_rectangle(_shop_x, 285, _shop_x + _shop_width, 300, false);
        draw_text_transformed(_shop_x + _shop_width * 0.5, 355, _shop_names[_shop_index], 1.45, 1.45, 0);
        draw_set_color(make_color_rgb(38, 50, 72));
        draw_text_ext(_shop_x + _shop_width * 0.5, 430, _shop_descriptions[_shop_index], 20, _shop_width - 45);
        draw_set_color(_shop_index == 1 ? make_color_rgb(75, 45, 105) : make_color_rgb(95, 108, 132));
        draw_text(_shop_x + _shop_width * 0.5, 510, _shop_index == 1 ? "P - OPEN PACK SHOP" : "COMING IN M4");
    }

    draw_set_color(make_color_rgb(13, 20, 38));
    draw_text(_gw * 0.5, 675, "Exact rarity and pet odds will be shown before every pack purchase.");
    draw_set_color(make_color_rgb(75, 88, 112));
    draw_text(_gw * 0.5, 760, "P or left-click PET PACKS    |    ESC - Back");
    exit;
}

if (screen == "pack_shop") {
    draw_clear(c_white);
    draw_set_color(make_color_rgb(155, 85, 205));
    draw_text_transformed(_gw * 0.5, 95, "BATTLEPET PACKS", 2.2, 2.2, 0);
    draw_set_halign(fa_right);
    draw_set_color(make_color_rgb(212, 160, 20));
    draw_text_transformed(_gw - 35, 35, "BATTLE COINS: " + string(battle_coins), 1.25, 1.25, 0);
    draw_set_halign(fa_center);
    for (var _pack_index = 0; _pack_index < array_length(catalog.packs); _pack_index++) {
        var _pack = catalog.packs[_pack_index];
        var _pack_x = 85 + _pack_index * 380;
        draw_set_color(_pack_index == pack_cursor ? make_color_rgb(225, 232, 248) : make_color_rgb(240, 243, 248));
        draw_roundrect(_pack_x, 280, _pack_x + 330, 585, false);
        draw_set_color(_pack.color);
        draw_rectangle(_pack_x, 280, _pack_x + 330, 300, false);
        draw_text_transformed(_pack_x + 165, 335, rarity_names[_pack.maximum_rarity], 1.45, 1.45, 0);
        if (_pack.id == "legendary") {
            // Size from the rectangular pack body, not the decorative sparkles around it.
            draw_pet_sprite_fit_bounds(_pack.sprite, _pack_x + 105, 375, 120, 95, 1, 69, 91, 118, 152);
        } else {
            draw_pet_sprite_fit(_pack.sprite, _pack_x + 105, 375, 120, 95, 1);
        }
        draw_set_color(make_color_rgb(40, 52, 75));
        draw_text(_pack_x + 165, 500, "2 DIFFERENT PETS");
        draw_set_color(make_color_rgb(212, 160, 20));
        draw_text_transformed(_pack_x + 165, 545, string(_pack.price) + " COINS", 1.25, 1.25, 0);
    }
    draw_set_color(make_color_rgb(75, 88, 112));
    draw_text(_gw * 0.5, 665, "LEFT / RIGHT + ENTER, or left-click a pack");
    draw_text(_gw * 0.5, 735, "Each reward is a different Battlepet. Exact odds appear before purchase.");
    if (economy_message != "") { draw_set_color(make_color_rgb(195, 55, 55)); draw_text(_gw * 0.5, 795, economy_message); }
    draw_set_color(make_color_rgb(75, 88, 112));
    draw_text(_gw * 0.5, 850, "ESC - Shop");

    if (pack_confirm_open) {
        var _confirm_pack = catalog.packs[pack_cursor];
        draw_set_alpha(0.82); draw_set_color(make_color_rgb(10, 16, 30)); draw_rectangle(0, 0, _gw, _gh, false); draw_set_alpha(1);
        draw_set_color(c_white); draw_roundrect(355, 120, 1245, 775, false);
        draw_set_color(_confirm_pack.color);
        draw_text_transformed(_gw * 0.5, 175, "BUY " + string_upper(_confirm_pack.name) + "?", 1.65, 1.65, 0);
        draw_set_color(make_color_rgb(40, 52, 75));
        draw_text_transformed(_gw * 0.5, 230, "COST: " + string(_confirm_pack.price) + " BATTLE COINS", 1.25, 1.25, 0);
        draw_text(_gw * 0.5, 275, "Balance after purchase: " + string(battle_coins - _confirm_pack.price));
        draw_set_halign(fa_left);
        var _odds_y = 335;
        for (var _odds_rarity = 0; _odds_rarity < 4; _odds_rarity++) {
            if (_confirm_pack.weights[_odds_rarity] > 0) {
                draw_set_color(make_color_rgb(55, 68, 92));
                draw_text(455, _odds_y, rarity_names[_odds_rarity] + ": " + string(_confirm_pack.weights[_odds_rarity]) + "% per draw");
                var _pet_odds_text = "";
                var _odds_ordinary_count = 0;
                var _odds_fixed_total = 0;
                for (var _odds_count_pet = 0; _odds_count_pet < array_length(catalog.pets); _odds_count_pet++) {
                    var _odds_count_definition = catalog.pets[_odds_count_pet];
                    if (_odds_count_definition.rarity != _odds_rarity || _odds_count_definition.owner_only) continue;
                    var _odds_exact_chance = _odds_rarity == 3 ? _odds_count_definition.legendary_pack_chance : 0;
                    if (_odds_exact_chance > 0) _odds_fixed_total += _odds_exact_chance; else _odds_ordinary_count += 1;
                }
                for (var _odds_pet = 0; _odds_pet < array_length(catalog.pets); _odds_pet++) {
                    if (catalog.pets[_odds_pet].rarity == _odds_rarity && !catalog.pets[_odds_pet].owner_only) {
                        if (_pet_odds_text != "") _pet_odds_text += ", ";
                        var _display_exact_chance = _odds_rarity == 3 ? catalog.pets[_odds_pet].legendary_pack_chance : 0;
                        var _display_pet_chance = _display_exact_chance > 0 ? _display_exact_chance : max(0, _confirm_pack.weights[_odds_rarity] - _odds_fixed_total) / max(1, _odds_ordinary_count);
                        _pet_odds_text += string_replace(catalog.pets[_odds_pet].name, " (Placeholder)", "") + " " + string_format(_display_pet_chance, 0, 1) + "%";
                    }
                }
                draw_set_color(make_color_rgb(105, 115, 135));
                draw_text(735, _odds_y, _pet_odds_text);
                _odds_y += 50;
            }
        }
        draw_set_halign(fa_center);
        draw_set_color(make_color_rgb(205, 215, 230)); draw_roundrect(510, 660, 750, 725, false);
        draw_set_color(make_color_rgb(75, 88, 112)); draw_text(630, 693, "CANCEL (C)");
        draw_set_color(_confirm_pack.color); draw_roundrect(850, 660, 1090, 725, false);
        draw_set_color(c_white); draw_text(970, 693, "CONFIRM (ENTER)");
    }
    exit;
}

if (screen == "pack_result") {
    draw_clear(c_white);
    draw_set_color(make_color_rgb(212, 160, 20));
    draw_text_transformed(_gw * 0.5, 125, "PACK OPENED!", 2.25, 2.25, 0);
    for (var _reward_slot = 0; _reward_slot < array_length(pack_results); _reward_slot++) {
        var _reward_pet = catalog_pet_by_id(pack_results[_reward_slot]);
        var _reward_x = 380 + _reward_slot * 460;
        draw_set_color(make_color_rgb(238, 242, 248)); draw_roundrect(_reward_x, 245, _reward_x + 380, 620, false);
        draw_set_color(c_white); draw_roundrect(_reward_x + 75, 300, _reward_x + 305, 485, false);
        draw_pet_sprite_fit(_reward_pet.sprite, _reward_x + 85, 310, 210, 165, 1);
        draw_set_color(make_color_rgb(35, 48, 70)); draw_text_transformed(_reward_x + 190, 535, string_replace(_reward_pet.name, " (Placeholder)", ""), 1.35, 1.35, 0);
        draw_set_color(catalog.packs[_reward_pet.rarity].color); draw_text(_reward_x + 190, 580, rarity_names[_reward_pet.rarity] + "  |  OWNED: " + string(pet_quantities[catalog_pet_index_by_id(_reward_pet.id)]));
    }
    draw_set_color(make_color_rgb(75, 88, 112)); draw_text(_gw * 0.5, 760, "ENTER / SPACE or left-click to continue");
    exit;
}

if (screen == "inventory") {
    draw_clear(c_white);
    draw_set_color(make_color_rgb(80, 175, 135)); draw_text_transformed(_gw * 0.5, 90, "INVENTORY", 2.2, 2.2, 0);
    draw_set_halign(fa_right); draw_set_color(make_color_rgb(212, 160, 20)); draw_text_transformed(_gw - 35, 35, "BATTLE COINS: " + string(battle_coins), 1.25, 1.25, 0); draw_set_halign(fa_center);
    for (var _inventory_index = 0; _inventory_index < array_length(catalog.pets); _inventory_index++) {
        var _inventory_pet = catalog.pets[_inventory_index];
        var _inventory_x = 70 + (_inventory_index mod 4) * 380;
        var _inventory_y = 225 + ((_inventory_index div 4) - inventory_scroll_row) * 270;
        if (_inventory_y < 200 || _inventory_y > 500) continue;
        draw_set_color(_inventory_index == inventory_cursor ? make_color_rgb(220, 235, 230) : make_color_rgb(238, 242, 248));
        draw_roundrect(_inventory_x, _inventory_y, _inventory_x + 330, _inventory_y + 225, false);
        var _inventory_sprite = _inventory_pet.id == "lucky_jack" ? _inventory_pet.level_sprites[0] : _inventory_pet.sprite;
        draw_pet_sprite_fit(_inventory_sprite, _inventory_x + 15, _inventory_y + 35, 115, 120, pet_quantities[_inventory_index] > 0 ? 1 : 0.25);
        draw_set_halign(fa_left); draw_set_color(make_color_rgb(35, 48, 70));
        var _inventory_name = string_replace(_inventory_pet.name, " (Placeholder)", "");
        draw_text_transformed(_inventory_x + 145, _inventory_y + 40, _inventory_name, fit_text_scale(_inventory_name, 165, 1.05), fit_text_scale(_inventory_name, 165, 1.05), 0);
        if (_inventory_pet.rarity == 4) draw_exalted_text(_inventory_x + 145, _inventory_y + 85, rarity_names[_inventory_pet.rarity]); else { draw_set_color(rarity_colors[_inventory_pet.rarity]); draw_text(_inventory_x + 145, _inventory_y + 85, rarity_names[_inventory_pet.rarity]); }
        draw_set_color(make_color_rgb(65, 78, 100)); draw_text(_inventory_x + 145, _inventory_y + 125, "OWNED: " + string(pet_quantities[_inventory_index]));
        draw_text(_inventory_x + 145, _inventory_y + 165, (_inventory_pet.rarity == 4 ? "VALUE: " : "SELL: ") + string(pet_sale_value(_inventory_pet)) + " COINS");
        draw_set_halign(fa_center);
    }
    draw_set_color(make_color_rgb(75, 88, 112)); draw_text(_gw * 0.5, 745, "MOUSE WHEEL - SCROLL COLLECTION");
    draw_set_color(make_color_rgb(80, 175, 135)); draw_roundrect(1500, 250, 1575, 350, false); draw_roundrect(1500, 500, 1575, 600, false);
    draw_set_color(c_white); draw_text_transformed(1538, 300, "UP", 1.05, 1.05, 0); draw_text_transformed(1538, 550, "DOWN", 0.85, 0.85, 0);
    draw_set_color(can_sell_pet(inventory_cursor) ? make_color_rgb(80, 175, 135) : make_color_rgb(155, 165, 180)); draw_roundrect(620, 790, 980, 855, false);
    draw_set_color(c_white); draw_text(800, 823, can_sell_pet(inventory_cursor) ? "SELL SELECTED PET (S / ENTER)" : (catalog.pets[inventory_cursor].rarity == 4 && pet_quantities[inventory_cursor] > 0 ? "EXALTED - NOT SELLABLE" : (catalog.pets[inventory_cursor].owner_only && pet_quantities[inventory_cursor] == 1 ? "SPECIAL OWNER COPY" : "NO COPY TO SELL")));
    if (catalog.pets[inventory_cursor].id == "lucky_jack") {
        var _lucky_owned = pet_quantities[inventory_cursor] > 0;
        draw_set_color(_lucky_owned ? make_color_rgb(42, 145, 82) : make_color_rgb(155, 165, 180)); draw_roundrect(1030, 790, 1390, 855, false);
        draw_set_color(c_white);
        draw_text(1210, 823, _lucky_owned ? "LEVELS UP WHILE PLACED IN BATTLE" : "OWN LUCKY JACK TO USE IN BATTLE");
    }
    if (economy_message != "") { draw_set_color(make_color_rgb(55, 115, 80)); draw_text(_gw * 0.5, 755, economy_message); }
    draw_set_color(make_color_rgb(75, 88, 112)); draw_text(150, 835, "ESC - Back");
    if (sale_confirm_stage > 0) {
        var _sale_pet = catalog.pets[inventory_cursor];
        var _sale_value = pet_sale_value(_sale_pet);
        draw_set_alpha(0.82); draw_set_color(make_color_rgb(10, 16, 30)); draw_rectangle(0, 0, _gw, _gh, false); draw_set_alpha(1);
        draw_set_color(c_white); draw_roundrect(355, 180, 1245, 775, false);
        draw_set_color(make_color_rgb(40, 52, 75));
        draw_text_transformed(_gw * 0.5, 275, sale_confirm_stage == 1 ? "SELL THIS BATTLEPET?" : "ARE YOU ABSOLUTELY SURE?", 1.75, 1.75, 0);
        draw_text_transformed(_gw * 0.5, 355, string_replace(_sale_pet.name, " (Placeholder)", ""), 1.45, 1.45, 0);
        draw_set_color(make_color_rgb(212, 160, 20)); draw_text_transformed(_gw * 0.5, 425, "YOU WILL RECEIVE " + string(_sale_value) + " BATTLE COINS", 1.25, 1.25, 0);
        draw_set_color(make_color_rgb(175, 65, 65));
        draw_text(_gw * 0.5, 500, pet_quantities[inventory_cursor] == 1 ? "This is your last copy. The pet will leave your collection." : "Copies remaining after sale: " + string(pet_quantities[inventory_cursor] - 1));
        draw_set_color(make_color_rgb(205, 215, 230)); draw_roundrect(510, 665, 750, 730, false); draw_set_color(make_color_rgb(75, 88, 112)); draw_text(630, 698, "CANCEL (C)");
        draw_set_color(make_color_rgb(80, 175, 135)); draw_roundrect(850, 665, 1090, 730, false); draw_set_color(c_white); draw_text(970, 698, sale_confirm_stage == 1 ? "CONTINUE" : "CONFIRM SALE");
    }
    exit;
}

if (screen == "mode") {
    draw_clear(c_white);
    draw_set_halign(fa_right);
    draw_set_color(make_color_rgb(212, 160, 20));
    draw_text_transformed(_gw - 35, 35, "BATTLE COINS: " + string(battle_coins), 1.25, 1.25, 0);
    draw_set_halign(fa_center);
    var _settings_gear_x = _gw * 0.09;
    var _settings_gear_y = 170;
    var _settings_logo_scale = 1.65;
    draw_sprite_ext(
        bpsettinglg,
        0,
        _settings_gear_x - sprite_get_width(bpsettinglg) * _settings_logo_scale * 0.5,
        _settings_gear_y - sprite_get_height(bpsettinglg) * _settings_logo_scale * 0.5,
        _settings_logo_scale,
        _settings_logo_scale,
        0,
        c_white,
        1
    );

    draw_set_color(make_color_rgb(105, 135, 180));
    draw_text_transformed(_gw * 0.165, 170, "SETTINGS", 1.65, 1.65, 0);
    draw_set_color(make_color_rgb(95, 108, 132));
    draw_text_transformed(_gw * 0.15, 235, "COMING SOON", 1.15, 1.15, 0);
    draw_set_color(make_color_rgb(255, 210, 70));
    draw_text_transformed(_gw * 0.5, 170, "CHOOSE PLAY MODE", 2, 2, 0);
    var _mode_mouse_x = device_mouse_x_to_gui(0);
    var _mode_mouse_y = device_mouse_y_to_gui(0);
    var _bots_hovered = _mode_mouse_x >= 520 && _mode_mouse_x <= 1080 && _mode_mouse_y >= 270 && _mode_mouse_y <= 360;
    var _local_hovered = _mode_mouse_x >= 520 && _mode_mouse_x <= 1080 && _mode_mouse_y >= 380 && _mode_mouse_y <= 470;
    var _online_hovered = _mode_mouse_x >= 520 && _mode_mouse_x <= 1080 && _mode_mouse_y >= 490 && _mode_mouse_y <= 580;

    draw_set_color(make_color_rgb(32, 64, 112)); draw_roundrect(528, 278, 1088, 368, false);
    draw_set_color(_bots_hovered ? make_color_rgb(72, 150, 230) : make_color_rgb(50, 112, 190)); draw_roundrect(520, 270, 1080, 360, false);
    draw_set_color(make_color_rgb(105, 190, 255)); draw_rectangle(520, 270, 1080, 282, false);
    draw_set_color(c_white); draw_text_transformed(_gw * 0.5, 307, "BOTS", 1.65, 1.65, 0);
    draw_set_color(make_color_rgb(205, 232, 255)); draw_text_transformed(_gw * 0.5, 340, "Battle computer opponents", 0.9, 0.9, 0);

    draw_set_color(make_color_rgb(20, 70, 48)); draw_roundrect(528, 388, 1088, 478, false);
    draw_set_color(_local_hovered ? make_color_rgb(45, 145, 88) : make_color_rgb(30, 112, 68)); draw_roundrect(520, 380, 1080, 470, false);
    draw_set_color(make_color_rgb(70, 175, 105)); draw_rectangle(520, 380, 1080, 392, false);
    draw_set_color(c_white); draw_text_transformed(_gw * 0.5, 417, "LOCAL", 1.65, 1.65, 0);
    draw_set_color(make_color_rgb(195, 235, 208)); draw_text_transformed(_gw * 0.5, 450, "Take turns on one computer", 0.9, 0.9, 0);

    draw_set_color(make_color_rgb(120, 60, 20)); draw_roundrect(528, 498, 1088, 588, false);
    draw_set_color(_online_hovered ? make_color_rgb(235, 130, 45) : make_color_rgb(205, 96, 28)); draw_roundrect(520, 490, 1080, 580, false);
    draw_set_color(make_color_rgb(255, 170, 75)); draw_rectangle(520, 490, 1080, 502, false);
    draw_set_color(c_white); draw_text_transformed(_gw * 0.5, 527, "ONLINE", 1.65, 1.65, 0);
    draw_set_color(make_color_rgb(255, 225, 195)); draw_text_transformed(_gw * 0.5, 560, "Coming in M3", 0.9, 0.9, 0);
    var _trading_logo_x = _gw * 0.775;
    var _trading_logo_y = 170;
    var _trading_logo_scale = 2.1;
    draw_sprite_ext(
        bptradinglg,
        0,
        _trading_logo_x - sprite_get_width(bptradinglg) * _trading_logo_scale * 0.5,
        _trading_logo_y - sprite_get_height(bptradinglg) * _trading_logo_scale * 0.5,
        _trading_logo_scale,
        _trading_logo_scale,
        0,
        c_white,
        1
    );
    draw_set_color(make_color_rgb(25, 155, 85));
    draw_text_transformed(_gw * 0.85, 170, "TRADING", 1.65, 1.65, 0);
    draw_set_color(make_color_rgb(55, 125, 85));
    draw_text_ext_transformed(_gw * 0.85, 235, "Trade Battlepets with other players", 20, 360, 1.05, 1.05, 0);
    draw_set_color(make_color_rgb(13, 20, 38));
    draw_text(_gw * 0.5, 660, "B / L / O or left-click a mode    |    ESC - Back");
    if (economy_message != "") { draw_set_color(make_color_rgb(195, 55, 55)); draw_text(_gw * 0.5, 735, economy_message); }
    exit;
}

if (screen == "trading") {
    draw_clear(make_color_rgb(10, 54, 38));
    draw_set_halign(fa_center);
    draw_set_color(make_color_rgb(135, 235, 175));
    draw_text_transformed(_gw * 0.5, 130, "TRADING", 2.4, 2.4, 0);
    draw_set_color(make_color_rgb(195, 235, 210));
    draw_text(_gw * 0.5, 195, "Choose how you want to trade Battlepets");

    var _trading_names = ["TRADE UP", "PLAYER TRADING"];
    var _trading_descriptions = ["Exchange extra Battlepets toward a higher-tier pet.", "Trade Battlepets directly with another player."];
    for (var _trading_index = 0; _trading_index < 2; _trading_index++) {
        var _trading_x = 220 + _trading_index * 630;
        draw_set_color(_trading_index == trading_cursor ? make_color_rgb(72, 170, 112) : make_color_rgb(30, 105, 72));
        draw_roundrect(_trading_x, 285, _trading_x + 530, 585, false);
        draw_set_color(_trading_index == trading_cursor ? make_color_rgb(175, 255, 205) : make_color_rgb(105, 205, 145));
        draw_rectangle(_trading_x, 285, _trading_x + 530, 305, false);
        draw_set_color(c_white);
        draw_text_transformed(_trading_x + 265, 370, _trading_names[_trading_index], 1.65, 1.65, 0);
        draw_set_color(make_color_rgb(215, 240, 225));
        draw_text_ext(_trading_x + 265, 455, _trading_descriptions[_trading_index], 20, 440);
    }

    if (economy_message != "") {
        draw_set_color(make_color_rgb(175, 255, 205));
        draw_text_transformed(_gw * 0.5, 680, economy_message, 1.15, 1.15, 0);
    }
    draw_set_color(make_color_rgb(195, 235, 210));
    draw_text(_gw * 0.5, 790, "LEFT / RIGHT + ENTER, or left-click an option    |    ESC - Back to Play");
    exit;
}

if (screen == "player_trade") {
    draw_clear(make_color_rgb(7, 48, 32));
    draw_set_halign(fa_center);
    draw_set_color(make_color_rgb(140, 245, 180));
    draw_text_transformed(_gw * 0.5, 85, "PLAYER TRADING", 2.1, 2.1, 0);
    draw_set_color(make_color_rgb(205, 245, 220));

    if (player_trade_phase == "find") {
        draw_text_transformed(_gw * 0.5, 190, "Enter the player's unique username", 1.25, 1.25, 0);
        draw_set_color(make_color_rgb(28, 100, 68)); draw_roundrect(390, 285, 1210, 370, false);
        draw_set_color(c_white); draw_text_transformed(_gw * 0.5, 327, player_trade_username == "" ? "USERNAME" : player_trade_username, 1.3, 1.3, 0);
        draw_set_color(make_color_rgb(45, 155, 95)); draw_roundrect(560, 440, 1040, 505, false);
        draw_set_color(c_white); draw_text(_gw * 0.5, 472, account_busy ? "CHECKING..." : "SEND TRADE REQUEST");
    } else if (player_trade_phase == "waiting") {
        draw_text_transformed(_gw * 0.5, 270, "Waiting for " + player_trade_other_username + " to respond...", 1.35, 1.35, 0);
        draw_set_color(make_color_rgb(45, 155, 95)); draw_text_transformed(_gw * 0.5, 390, string(player_trade_seconds), 3.0, 3.0, 0);
        draw_set_color(make_color_rgb(190, 230, 205)); draw_text(_gw * 0.5, 470, "The request closes after 30 seconds.");
    } else if (player_trade_phase == "incoming") {
        draw_text_transformed(_gw * 0.5, 270, player_trade_other_username + " wants to trade with you", 1.4, 1.4, 0);
        draw_set_color(make_color_rgb(45, 155, 95)); draw_text_transformed(_gw * 0.5, 390, string(player_trade_seconds), 3.0, 3.0, 0);
        draw_set_color(make_color_rgb(50, 165, 100)); draw_roundrect(390, 520, 770, 590, false); draw_set_color(c_white); draw_text(580, 555, "ACCEPT");
        draw_set_color(make_color_rgb(180, 75, 75)); draw_roundrect(830, 520, 1210, 590, false); draw_set_color(c_white); draw_text(1020, 555, "DECLINE");
    } else if (player_trade_phase == "offer") {
        var _slide_y = player_trade_panel_offset;
        draw_set_color(make_color_rgb(14, 76, 50)); draw_roundrect(20, 125 + _slide_y, 1580, 875 + _slide_y, false);
        draw_set_color(make_color_rgb(205, 245, 220)); draw_text(_gw * 0.5, 155 + _slide_y, "Trading with " + player_trade_other_username + "    |    Scroll through your pets and click one to offer");

        var _trade_pet_list = [];
        for (var _trade_list_index = 0; _trade_list_index < array_length(catalog.pets); _trade_list_index++) {
            var _trade_list_pet = catalog.pets[_trade_list_index];
            if (pet_quantities[_trade_list_index] > 0 && !_trade_list_pet.owner_only && _trade_list_pet.rarity < 4) array_push(_trade_pet_list, _trade_list_index);
        }
        for (var _trade_card = 0; _trade_card < 4; _trade_card++) {
            var _trade_list_position = player_trade_scroll_row * 4 + _trade_card;
            if (_trade_list_position >= array_length(_trade_pet_list)) continue;
            var _trade_pet_index = _trade_pet_list[_trade_list_position];
            var _trade_pet = catalog.pets[_trade_pet_index];
            var _trade_card_x = 45 + _trade_card * 300;
            var _trade_selected = _trade_pet_index == player_trade_pet_cursor;
            var _trade_offered = _trade_pet.id == player_trade_own_offer;
            draw_set_color(_trade_offered ? make_color_rgb(65, 195, 115) : (_trade_selected ? make_color_rgb(45, 145, 90) : make_color_rgb(24, 98, 65)));
            draw_roundrect(_trade_card_x, 225 + _slide_y, _trade_card_x + 270, 595 + _slide_y, false);
            draw_set_color(make_color_rgb(235, 250, 240)); draw_roundrect(_trade_card_x + 30, 250 + _slide_y, _trade_card_x + 240, 445 + _slide_y, false);
            draw_pet_sprite_fit(_trade_pet.sprite, _trade_card_x + 42, 262 + _slide_y, 186, 170, 1);
            draw_set_color(c_white); draw_text_transformed(_trade_card_x + 135, 485 + _slide_y, string_replace(_trade_pet.name, " (Placeholder)", ""), 1.05, 1.05, 0);
            draw_set_color(make_color_rgb(190, 240, 205)); draw_text(_trade_card_x + 135, 530 + _slide_y, "OWNED: " + string(pet_quantities[_trade_pet_index]));
            if (_trade_offered) { draw_set_color(c_white); draw_text(_trade_card_x + 135, 570 + _slide_y, "YOUR OFFER"); }
        }
        draw_set_color(make_color_rgb(160, 225, 180)); draw_text(630, 630 + _slide_y, "Mouse wheel: scroll pets    |    Left / Right: choose    |    Enter: offer");

        draw_set_color(make_color_rgb(22, 92, 62)); draw_roundrect(1240, 225 + _slide_y, 1555, 595 + _slide_y, false);
        draw_set_color(make_color_rgb(175, 235, 195)); draw_text_transformed(1397, 260 + _slide_y, string_upper(player_trade_other_username) + "'S OFFER", 1.0, 1.0, 0);
        var _other_trade_index = catalog_pet_index_by_id(player_trade_other_offer);
        if (_other_trade_index >= 0) {
            var _other_trade_pet = catalog.pets[_other_trade_index];
            draw_set_color(make_color_rgb(235, 250, 240)); draw_roundrect(1285, 290 + _slide_y, 1510, 480 + _slide_y, false);
            draw_pet_sprite_fit(_other_trade_pet.sprite, 1300, 300 + _slide_y, 195, 165, 1);
            draw_set_color(c_white); draw_text_transformed(1397, 520 + _slide_y, string_replace(_other_trade_pet.name, " (Placeholder)", ""), 1.05, 1.05, 0);
        } else { draw_set_color(make_color_rgb(175, 215, 190)); draw_text(1397, 400 + _slide_y, "Waiting..."); }
        draw_set_color(player_trade_other_ready ? make_color_rgb(130, 255, 165) : make_color_rgb(160, 205, 175)); draw_text(1397, 565 + _slide_y, player_trade_other_ready ? "READY" : "NOT READY");

        draw_set_color((player_trade_own_offer == "" && player_trade_other_offer == "") ? make_color_rgb(75, 115, 92) : make_color_rgb(55, 190, 105)); draw_roundrect(580, 760 + _slide_y, 1020, 830 + _slide_y, false);
        draw_set_color(c_white); draw_text(_gw * 0.5, 795 + _slide_y, player_trade_own_ready ? "WAITING FOR OTHER PLAYER..." : "TRADE");
    } else {
        draw_set_color(player_trade_phase == "complete" ? make_color_rgb(35, 150, 90) : make_color_rgb(175, 75, 75));
        draw_text_transformed(_gw * 0.5, player_trade_phase == "complete" ? 130 : 340, player_trade_phase == "complete" ? "TRADE COMPLETE!" : "TRADE ENDED", 2.1, 2.1, 0);
        if (player_trade_phase == "complete") {
            draw_set_color(c_white); draw_roundrect(520, 200, 1080, 690, false);
            var _trade_result_index = catalog_pet_index_by_id(player_trade_other_offer);
            if (_trade_result_index >= 0) {
                var _trade_result_pet = catalog.pets[_trade_result_index];
                draw_pet_sprite_fit(_trade_result_pet.sprite, 650, 260, 300, 250, 1);
                draw_set_color(make_color_rgb(25, 115, 72)); draw_text_transformed(_gw * 0.5, 555, "YOU GOT", 1.2, 1.2, 0);
                draw_set_color(make_color_rgb(35, 55, 48)); draw_text_transformed(_gw * 0.5, 615, string_replace(_trade_result_pet.name, " (Placeholder)", ""), 1.65, 1.65, 0);
            } else {
                draw_set_color(make_color_rgb(90, 110, 100)); draw_text_transformed(_gw * 0.5, 420, "NO BATTLEPET RECEIVED", 1.45, 1.45, 0);
                draw_text(_gw * 0.5, 500, "You agreed to give your pet without receiving one.");
            }
            draw_set_color(make_color_rgb(205, 245, 220)); draw_text(_gw * 0.5, 735, "Click or press Enter to continue");
        } else {
            draw_set_color(make_color_rgb(205, 245, 220)); draw_text_transformed(_gw * 0.5, 440, player_trade_message, 1.25, 1.25, 0);
            draw_text(_gw * 0.5, 550, "Click or press Enter to return");
        }
    }
    if (player_trade_message != "" && player_trade_phase != "complete" && player_trade_phase != "ended") { draw_set_color(make_color_rgb(180, 70, 70)); draw_text(_gw * 0.5, 700, player_trade_message); }
    draw_set_color(make_color_rgb(175, 225, 195)); draw_text(_gw * 0.5, 865, "ESC - Cancel and return to Trading");
    exit;
}

if (screen == "trade_up") {
    draw_clear(make_color_rgb(10, 54, 38));
    draw_set_halign(fa_center);
    draw_set_color(make_color_rgb(135, 235, 175));
    draw_text_transformed(_gw * 0.5, 95, "TRADE UP", 2.4, 2.4, 0);
    draw_set_color(make_color_rgb(215, 240, 225));
    draw_text(_gw * 0.5, 155, "Trade 3 Battlepets of one rarity for 1 random Battlepet of the next rarity");

    for (var _trade_up_index = 0; _trade_up_index < 3; _trade_up_index++) {
        var _trade_up_x = 95 + _trade_up_index * 505;
        var _trade_up_owned = trade_up_owned_count(_trade_up_index);
        draw_set_color(_trade_up_index == trade_up_cursor ? make_color_rgb(72, 170, 112) : make_color_rgb(30, 105, 72));
        draw_roundrect(_trade_up_x, 285, _trade_up_x + 400, 585, false);
        draw_set_color(catalog.packs[_trade_up_index].color);
        draw_rectangle(_trade_up_x, 285, _trade_up_x + 400, 305, false);
        draw_set_color(c_white);
        draw_text_transformed(_trade_up_x + 200, 350, string_upper(rarity_names[_trade_up_index]), 1.45, 1.45, 0);
        draw_set_color(make_color_rgb(215, 240, 225));
        draw_text_transformed(_trade_up_x + 200, 415, "3  ->  1", 1.8, 1.8, 0);
        draw_set_color(catalog.packs[_trade_up_index + 1].color);
        draw_text_transformed(_trade_up_x + 200, 475, string_upper(rarity_names[_trade_up_index + 1]), 1.35, 1.35, 0);
        draw_set_color(_trade_up_owned >= 3 ? make_color_rgb(175, 255, 205) : make_color_rgb(245, 170, 145));
        draw_text(_trade_up_x + 200, 545, "OWNED: " + string(_trade_up_owned) + " / 3");
    }

    if (economy_message != "") {
        draw_set_color(make_color_rgb(175, 255, 205));
        draw_text_transformed(_gw * 0.5, 665, economy_message, 1.15, 1.15, 0);
    }
    draw_set_color(make_color_rgb(195, 235, 210));
    draw_text(_gw * 0.5, 790, "LEFT / RIGHT + ENTER, or left-click a rarity    |    ESC - Back to Trading");

    exit;
}

if (screen == "trade_up_select") {
    draw_clear(make_color_rgb(10, 54, 38));
    draw_set_halign(fa_center);
    draw_set_color(make_color_rgb(135, 235, 175));
    draw_text_transformed(_gw * 0.5, 75, "CHOOSE 3 " + string_upper(rarity_names[trade_up_cursor]) + " BATTLEPETS", 1.9, 1.9, 0);
    draw_set_color(make_color_rgb(215, 240, 225));
    draw_text(_gw * 0.5, 135, "Selected: " + string(trade_up_selected_total()) + " / 3");
    var _trade_draw_slot = 0;
    for (var _trade_draw_index = 0; _trade_draw_index < array_length(catalog.pets); _trade_draw_index++) {
        if (catalog.pets[_trade_draw_index].rarity == trade_up_cursor) {
            var _trade_draw_pet = catalog.pets[_trade_draw_index];
            var _trade_draw_x = 300 + _trade_draw_slot * 600;
            draw_set_color(_trade_draw_index == trade_up_pet_cursor ? make_color_rgb(72, 170, 112) : make_color_rgb(30, 105, 72));
            draw_roundrect(_trade_draw_x, 245, _trade_draw_x + 400, 610, false);
            draw_set_color(c_white);
            draw_roundrect(_trade_draw_x + 85, 285, _trade_draw_x + 315, 470, false);
            draw_pet_sprite_fit(_trade_draw_pet.sprite, _trade_draw_x + 95, 295, 210, 165, 1);
            draw_set_color(c_white);
            draw_text_transformed(_trade_draw_x + 200, 510, string_replace(_trade_draw_pet.name, " (Placeholder)", ""), 1.3, 1.3, 0);
            draw_set_color(make_color_rgb(175, 255, 205));
            draw_text(_trade_draw_x + 200, 555, "OWNED: " + string(pet_quantities[_trade_draw_index]) + "    SELECTED: " + string(trade_up_selected_counts[_trade_draw_index]));
            _trade_draw_slot += 1;
        }
    }
    if (economy_message != "") { draw_set_color(make_color_rgb(245, 170, 145)); draw_text(_gw * 0.5, 675, economy_message); }
    draw_set_color(make_color_rgb(195, 235, 210));
    draw_text(_gw * 0.5, 750, "LEFT CLICK / SPACE - ADD    RIGHT CLICK / R - REMOVE    ENTER - CONTINUE");
    draw_text(_gw * 0.5, 805, "LEFT / RIGHT - CHOOSE PET    |    ESC - Back");
    if (trade_up_confirm) {
        draw_set_alpha(0.88); draw_set_color(make_color_rgb(4, 25, 17)); draw_rectangle(0, 0, _gw, _gh, false); draw_set_alpha(1);
        draw_set_color(c_white); draw_roundrect(355, 220, 1245, 680, false);
        draw_set_color(make_color_rgb(25, 155, 85)); draw_text_transformed(_gw * 0.5, 300, "CONFIRM TRADE UP", 1.9, 1.9, 0);
        draw_set_color(make_color_rgb(40, 70, 55));
        draw_text_transformed(_gw * 0.5, 400, "Trade these 3 pets for 1 random " + rarity_names[trade_up_cursor + 1] + " Battlepet?", 1.2, 1.2, 0);
        draw_set_color(make_color_rgb(175, 65, 65)); draw_text(_gw * 0.5, 500, "Consumed last copies will be removed from saved lineups.");
        draw_set_color(make_color_rgb(25, 155, 85)); draw_text_transformed(_gw * 0.5, 600, "ENTER - CONFIRM    C - CANCEL", 1.25, 1.25, 0);
    }
    exit;
}

if (screen == "trade_up_reward") {
    draw_clear(c_white);
    draw_set_halign(fa_center);
    draw_set_color(make_color_rgb(212, 160, 20));
    draw_text_transformed(_gw * 0.5, 120, "TRADE UP COMPLETE!", 2.2, 2.2, 0);
    if (trade_up_reward_index >= 0) {
        var _trade_reward_pet = catalog.pets[trade_up_reward_index];
        draw_set_color(make_color_rgb(238, 242, 248)); draw_roundrect(510, 220, 1090, 680, false);
        draw_set_color(c_white); draw_roundrect(650, 275, 950, 520, false);
        draw_pet_sprite_fit(_trade_reward_pet.sprite, 665, 290, 270, 215, 1);
        draw_set_color(make_color_rgb(35, 48, 70)); draw_text_transformed(_gw * 0.5, 575, string_replace(_trade_reward_pet.name, " (Placeholder)", ""), 1.75, 1.75, 0);
        if (_trade_reward_pet.rarity == 4) draw_exalted_text(_gw * 0.5, 630, string_upper(rarity_names[_trade_reward_pet.rarity])); else { draw_set_color(rarity_colors[_trade_reward_pet.rarity]); draw_text_transformed(_gw * 0.5, 630, string_upper(rarity_names[_trade_reward_pet.rarity]), 1.2, 1.2, 0); }
    }
    draw_set_color(make_color_rgb(75, 88, 112)); draw_text(_gw * 0.5, 790, "ENTER / SPACE or left-click to continue");
    exit;
}

if (screen == "setup") {
    var _difficulty_names = ["Easy", "Normal", "Hard"];
    var _bot_speed_names = ["Relaxed", "Normal", "Quick"];
    draw_clear(c_white);
    draw_set_color(play_mode == "bot" ? make_color_rgb(45, 145, 225) : make_color_rgb(210, 160, 20));
    draw_text_transformed(_gw * 0.5, 78, string_upper(play_mode) + " BATTLE SETUP", 2, 2, 0);

    draw_set_color(make_color_rgb(75, 88, 112));
    draw_text(_gw * 0.5, 130, "CHOOSE NUMBER OF PLAYERS");
    draw_set_color(make_color_rgb(235, 240, 247));
    draw_roundrect(570, 145, 1030, 205, false);
    draw_set_color(make_color_rgb(35, 48, 70));
    draw_text_transformed(_gw * 0.5, 175, "-     " + string(setup_players) + " PLAYERS     +", 1.3, 1.3, 0);

    draw_set_color(make_color_rgb(75, 88, 112));
    draw_text_transformed(_gw * 0.5, 245, "HOW MANY PETS PER PLAYER?", 1.2, 1.2, 0);

    for (var _team_option = 1; _team_option <= 3; _team_option++) {
        var _team_card_x = 100 + (_team_option - 1) * 500;
        var _team_selected = setup_team_size == _team_option;
        draw_set_color(make_color_rgb(218, 225, 235));
        draw_roundrect(_team_card_x + 6, 293, _team_card_x + 406, 558, false);
        draw_set_color(_team_selected ? make_color_rgb(238, 252, 243) : c_white);
        draw_roundrect(_team_card_x, 285, _team_card_x + 400, 550, false);
        draw_set_color(_team_selected ? make_color_rgb(40, 175, 90) : make_color_rgb(195, 207, 223));
        draw_roundrect(_team_card_x, 285, _team_card_x + 400, 550, true);
        draw_set_color(_team_selected ? make_color_rgb(25, 145, 75) : make_color_rgb(45, 60, 82));
        draw_text_transformed(_team_card_x + 200, 320, string(_team_option) + (_team_option == 1 ? " PET" : " PETS"), 1.45, 1.45, 0);

        if (_team_option == 1) {
            draw_pet_sprite_fit(Bailly, _team_card_x + 125, 350, 150, 135, 1);
        } else if (_team_option == 2) {
            draw_pet_sprite_fit(Axle, _team_card_x + 45, 365, 140, 120, 1);
            draw_pet_sprite_fit(Sprite9, _team_card_x + 215, 365, 140, 120, 1);
        } else {
            draw_pet_sprite_fit(GhostAxle, _team_card_x + 25, 370, 105, 110, 1);
            draw_pet_sprite_fit(BPPorchaandMercadies_2, _team_card_x + 147, 370, 105, 110, 1);
            draw_pet_sprite_fit(Bailly, _team_card_x + 270, 370, 105, 110, 1);
        }
    }

    if (play_mode == "bot") {
        draw_set_color(make_color_rgb(235, 240, 247)); draw_roundrect(420, 580, 1180, 625, false);
        draw_set_color(make_color_rgb(45, 60, 82)); draw_text(_gw * 0.5, 602, "BOT LEVEL: " + string_upper(_difficulty_names[setup_difficulty]) + "   - CLICK TO CHANGE");
        draw_set_color(make_color_rgb(235, 240, 247)); draw_roundrect(420, 630, 1180, 675, false);
        draw_set_color(make_color_rgb(45, 60, 82)); draw_text(_gw * 0.5, 652, "BOT TURN SPEED: " + string_upper(_bot_speed_names[setup_bot_speed]) + "   - CLICK TO CHANGE");
        draw_set_color(make_color_rgb(225, 247, 235)); draw_roundrect(520, 680, 1080, 725, false);
        draw_set_color(make_color_rgb(25, 145, 75)); draw_text(_gw * 0.5, 702, "CHOOSE YOUR BATTLEPETS");
    }

    var _start_y = play_mode == "bot" ? 750 : 620;
    draw_set_color(make_color_rgb(35, 165, 85));
    draw_roundrect(560, _start_y, 1040, _start_y + 65, false);
    draw_set_color(c_white);
    draw_text_transformed(_gw * 0.5, _start_y + 32, "START BATTLE", 1.35, 1.35, 0);
    if (economy_message != "") { draw_set_color(make_color_rgb(210, 65, 60)); draw_text(_gw * 0.5, 850, economy_message); }
    exit;
}

if (screen == "collection") {
    draw_clear(c_white);
    draw_set_color(make_color_rgb(0, 145, 155));
    draw_text_transformed(_gw * 0.5, 55, "BATTLEPET COLLECTION", 2, 2, 0);
    draw_set_color(make_color_rgb(75, 88, 112));
    var _collection_owner = collection_context_seat >= 0 ? local_player_names[collection_context_seat] : "Player 1";
    draw_text(_gw * 0.5, 105, _collection_owner + " - Choose " + string(setup_team_size) + " pets for battle   (" + string(array_length(collection_selected_ids)) + "/" + string(setup_team_size) + " selected)");

    var _collection_card_width = 350;
    var _collection_card_height = 190;
    var _collection_gap_x = 25;
    var _collection_gap_y = 18;
    var _collection_start_x = (_gw - (4 * _collection_card_width + 3 * _collection_gap_x)) * 0.5;
    for (var _collection_slot = 0; _collection_slot < collection_slot_count; _collection_slot++) {
        var _collection_x = _collection_start_x + (_collection_slot mod 4) * (_collection_card_width + _collection_gap_x);
        var _collection_y = 145 + ((_collection_slot div 4) - collection_scroll_row) * (_collection_card_height + _collection_gap_y);
        if (_collection_y < 130 || _collection_y > 570) continue;
        var _collection_owned = _collection_slot < array_length(owned_pet_ids);
        var _collection_focused = _collection_slot == collection_cursor;
        var _collection_selected_number = 0;
        if (_collection_owned) {
            for (var _collection_pick = 0; _collection_pick < array_length(collection_selected_ids); _collection_pick++) {
                if (collection_selected_ids[_collection_pick] == owned_pet_ids[_collection_slot]) _collection_selected_number = _collection_pick + 1;
            }
        }

        draw_set_color(_collection_owned ? make_color_rgb(238, 242, 248) : make_color_rgb(225, 229, 235));
        draw_roundrect(_collection_x, _collection_y, _collection_x + _collection_card_width, _collection_y + _collection_card_height, false);
        var _focus_flash = 45 + floor(35 * (0.5 + 0.5 * sin(current_time * 0.012)));
        draw_set_color(_collection_focused ? make_color_rgb(255, _focus_flash, _focus_flash) : (_collection_selected_number > 0 ? make_color_rgb(25, 155, 85) : make_color_rgb(160, 170, 188)));
        draw_rectangle(_collection_x, _collection_y, _collection_x + _collection_card_width, _collection_y + _collection_card_height, true);
        if (_collection_focused) {
            draw_set_color(make_color_rgb(255, 35, 45));
            draw_rectangle(_collection_x + 3, _collection_y + 3, _collection_x + _collection_card_width - 3, _collection_y + _collection_card_height - 3, true);
        }

        if (_collection_owned) {
            var _collection_pet = catalog_pet_by_id(owned_pet_ids[_collection_slot]);
            var _collection_name = string_replace(_collection_pet.name, " (Placeholder)", "");
            var _art_left = _collection_x + 15;
            var _art_top = _collection_y + 35;
            var _art_width = 105;
            var _art_height = 115;
            draw_set_color(make_color_rgb(218, 226, 238));
            draw_roundrect(_art_left, _art_top, _art_left + _art_width, _art_top + _art_height, false);
            if (_collection_pet.sprite != -1) {
                draw_pet_sprite_fit(_collection_pet.sprite, _art_left + 5, _art_top + 5, _art_width - 10, _art_height - 10, 1);
            } else {
                draw_set_halign(fa_center);
                draw_set_color(make_color_rgb(125, 142, 170));
                draw_text_transformed(_art_left + _art_width * 0.5, _art_top + 44, "?", 2.2, 2.2, 0);
                draw_text_transformed(_art_left + _art_width * 0.5, _art_top + 88, "ART COMING SOON", 0.55, 0.55, 0);
            }
            draw_set_halign(fa_left);
            draw_set_color(make_color_rgb(13, 20, 38));
            var _collection_text_width = _collection_card_width - 145;
            var _collection_name_scale = fit_text_scale(_collection_name, _collection_text_width, 1.15);
            draw_text_transformed(_collection_x + 130, _collection_y + 22, _collection_name, _collection_name_scale, _collection_name_scale, 0);
            draw_set_halign(fa_right);
            var _collection_quantity_text = "x" + string(pet_quantities[catalog_pet_index_by_id(_collection_pet.id)]);
            if (_collection_pet.rarity == 4) draw_exalted_text(_collection_x + _collection_card_width - 12, _collection_y + 22, _collection_quantity_text); else { draw_set_color(rarity_colors[_collection_pet.rarity]); draw_text_transformed(_collection_x + _collection_card_width - 12, _collection_y + 22, _collection_quantity_text, 0.9, 0.9, 0); }
            draw_set_halign(fa_left);
            draw_set_color(make_color_rgb(75, 88, 112));
            var _collection_health_text = "HEALTH  " + string(_collection_pet.max_health);
            var _collection_basic_text = "BASIC   " + _collection_pet.basic.name + "  " + string(_collection_pet.basic.damage);
            var _collection_super_damage = _collection_pet.id == "bailly" ? "SLEEP; RESTS 3 ROUNDS" : (_collection_pet.super.per_target_pet ? string(_collection_pet.super.damage) + " x opposing pets" : string(_collection_pet.super.damage));
            var _collection_super_text = "SUPER   " + _collection_pet.super.name + "  " + _collection_super_damage + (_collection_pet.id == "rocko" ? " + ACTIVE 25 COUNTER" : "") + (_collection_pet.id == "ghost_axle" ? " + 70% PHASE" : "") + (_collection_pet.super.stun > 0 ? " + STUN" : "") + (_collection_pet.id == "luna" ? " + EXTRA TURN" : "");
            var _collection_tags_text = "TAGS    " + string(_collection_pet.tags);
            var _collection_health_scale = fit_text_scale(_collection_health_text, _collection_text_width, 1);
            var _collection_basic_scale = fit_text_scale(_collection_basic_text, _collection_text_width, 1);
            var _collection_super_scale = fit_text_scale(_collection_super_text, _collection_text_width, 1);
            var _collection_tags_scale = fit_text_scale(_collection_tags_text, _collection_text_width, 1);
            draw_text_transformed(_collection_x + 130, _collection_y + 60, _collection_health_text, _collection_health_scale, _collection_health_scale, 0);
            draw_text_transformed(_collection_x + 130, _collection_y + 88, _collection_basic_text, _collection_basic_scale, _collection_basic_scale, 0);
            draw_text_transformed(_collection_x + 130, _collection_y + 116, _collection_super_text, _collection_super_scale, _collection_super_scale, 0);
            draw_text_transformed(_collection_x + 130, _collection_y + 144, _collection_tags_text, _collection_tags_scale, _collection_tags_scale, 0);
            if (_collection_selected_number > 0) {
                draw_set_halign(fa_center);
                draw_set_color(make_color_rgb(25, 155, 85));
                draw_text_transformed(_collection_x + 45, _collection_y + 158, "TEAM " + string(_collection_selected_number), 0.9, 0.9, 0);
            }
        } else {
            draw_set_halign(fa_center);
            draw_set_color(make_color_rgb(145, 155, 172));
            draw_text_transformed(_collection_x + _collection_card_width * 0.5, _collection_y + 82, "EMPTY PET SLOT", 1.1, 1.1, 0);
            draw_text(_collection_x + _collection_card_width * 0.5, _collection_y + 125, "Find or purchase another Battlepet");
        }
    }

    draw_set_halign(fa_center);
    draw_set_color(make_color_rgb(25, 155, 85)); draw_roundrect(1500, 210, 1575, 310, false); draw_roundrect(1500, 470, 1575, 570, false);
    draw_set_color(c_white); draw_text_transformed(1538, 260, "UP", 1.05, 1.05, 0); draw_text_transformed(1538, 520, "DOWN", 0.85, 0.85, 0);
    draw_set_color(make_color_rgb(13, 20, 38));
    draw_text(_gw * 0.5, 790, "ARROWS / MOUSE WHEEL - MOVE    CLICK / SPACE - ADD OR REMOVE    ENTER - CONFIRM TEAM");
    draw_set_color(array_length(collection_selected_ids) == setup_team_size ? make_color_rgb(25, 155, 85) : make_color_rgb(190, 80, 65));
    draw_text(_gw * 0.5, 835, array_length(collection_selected_ids) == setup_team_size ? "TEAM READY" : "SELECT EXACTLY " + string(setup_team_size) + " PETS");
    draw_set_color(make_color_rgb(75, 88, 112));
    draw_text(_gw * 0.5, 870, "ESC - Cancel and return");
    exit;
}

if (screen == "local_roster") {
    draw_clear(c_white);
    draw_set_color(make_color_rgb(255, 210, 70));
    draw_text_transformed(_gw * 0.5, 105, "LOCAL PLAYER ROSTER", 2, 2, 0);
    draw_set_color(make_color_rgb(75, 88, 112));
    draw_text(_gw * 0.5, 155, "Name every participant and optionally turn any seat into a bot");

    var _roster_columns = setup_players > 4 ? 2 : 1;
    var _roster_rows = ceil(setup_players / _roster_columns);
    var _roster_width = 570;
    var _roster_start_x = _gw * 0.5 - ((_roster_columns * _roster_width + (_roster_columns - 1) * 30) * 0.5);
    for (var _roster_slot = 0; _roster_slot < setup_players; _roster_slot++) {
        var _roster_col = _roster_slot div _roster_rows;
        var _roster_row = _roster_slot mod _roster_rows;
        var _roster_x = _roster_start_x + _roster_col * (_roster_width + 30);
        var _roster_y = 205 + _roster_row * 92;
        var _roster_active = _roster_slot == roster_selected;
        draw_set_color(_roster_active ? make_color_rgb(105, 83, 24) : make_color_rgb(38, 58, 91));
        draw_roundrect(_roster_x, _roster_y, _roster_x + _roster_width, _roster_y + 72, false);
        draw_set_halign(fa_left);
        draw_set_color(c_white);
        draw_text(_roster_x + 18, _roster_y + 14, "SEAT " + string(_roster_slot + 1) + "   " + local_player_names[_roster_slot]);
        draw_set_color(local_player_bots[_roster_slot] ? make_color_rgb(255, 180, 90) : make_color_rgb(110, 235, 155));
        draw_text(_roster_x + 18, _roster_y + 42, local_player_bots[_roster_slot] ? "BOT PLAYER" : "HUMAN PLAYER");
        if (_roster_active) {
            draw_set_color(c_white);
            draw_text(_roster_x + _roster_width - 185, _roster_y + 42, roster_editing ? "TYPING NAME..." : "SELECTED");
        }
    }

    draw_set_halign(fa_center);
    draw_set_color(make_color_rgb(13, 20, 38));
    draw_text(_gw * 0.5, 690, roster_editing ? "TYPE A NAME    ENTER - SAVE    ESC - CANCEL EDIT" : "UP/DOWN - SELECT    ENTER - EDIT NAME    B - HUMAN/BOT");
    if (!roster_editing) {
        draw_set_color(make_color_rgb(25, 155, 85));
        draw_text_transformed(_gw * 0.5, 730, "C - CHOOSE PETS", 1.15, 1.15, 0);
    }
    draw_set_color(make_color_rgb(25, 155, 85));
    if (!roster_editing) draw_text_transformed(_gw * 0.5, 785, "S - START MATCH", 1.5, 1.5, 0);
    draw_set_color(make_color_rgb(75, 88, 112));
    draw_text(_gw * 0.5, 845, "ESC - Back to Main Menu");
    exit;
}

if (screen == "shuffle") {
    var _shuffle_revealed = shuffle_timer <= 90;
    var _candidate_name = match.players[shuffle_candidate].name;
    var _shuffle_pulse = 1 + 0.08 * sin(current_time * 0.025);

    draw_set_color(make_color_rgb(255, 210, 70));
    draw_text_transformed(_gw * 0.5, 125, "SHUFFLING TURN ORDER", 2, 2, 0);
    draw_set_color(make_color_rgb(150, 170, 205));
    draw_text(_gw * 0.5, 185, "Every participant has an equal chance to go first");

    draw_set_color(_shuffle_revealed ? make_color_rgb(105, 83, 24) : make_color_rgb(38, 58, 91));
    draw_roundrect(_gw * 0.5 - 300, 245, _gw * 0.5 + 300, 440, false);
    draw_set_color(_shuffle_revealed ? make_color_rgb(110, 235, 155) : c_white);
    draw_text_transformed(_gw * 0.5, 320, _candidate_name, 2.4 * _shuffle_pulse, 2.4 * _shuffle_pulse, 0);
    draw_set_color(make_color_rgb(190, 205, 230));
    draw_text(_gw * 0.5, 395, _shuffle_revealed ? "GOES FIRST!" : "Shuffling...");

    if (_shuffle_revealed) {
        var _order_line = "";
        for (var _shuffle_index = 0; _shuffle_index < array_length(match.order); _shuffle_index++) {
            if (_shuffle_index > 0) _order_line += "  >  ";
            _order_line += match.players[match.order[_shuffle_index]].name;
        }
        draw_set_color(make_color_rgb(255, 210, 70));
        draw_text(_gw * 0.5, 520, "FINAL TURN ORDER");
        draw_set_color(c_white);
        draw_text_ext(_gw * 0.5, 575, _order_line, 24, 1250);
        draw_set_color(make_color_rgb(150, 170, 205));
        draw_text(_gw * 0.5, 700, "Battle starting...");
    } else {
        draw_set_color(make_color_rgb(130, 145, 175));
        draw_text(_gw * 0.5, 700, "ENTER / SPACE - Skip animation");
    }
    exit;
}

if (screen == "handoff") {
    var _next = match.players[bp_current_player_index(match)].name;
    draw_set_color(make_color_rgb(255, 210, 70));
    draw_text_transformed(_gw * 0.5, 320, "PASS TO " + string_upper(_next), 2, 2, 0);
    draw_set_color(c_white);
    draw_text_transformed(_gw * 0.5, 470, "Press SPACE when ready", 1.5, 1.5, 0);
    exit;
}

if (screen == "result") {
    if (tutorial) {
        var _tutorial_won = match.winner == 0;
        draw_clear(c_white);
        draw_set_color(_tutorial_won ? make_color_rgb(35, 175, 85) : make_color_rgb(215, 65, 65));
        draw_text_transformed(_gw * 0.5, 330, _tutorial_won ? "YOU WON!" : "YOU LOST", 3, 3, 0);
        draw_set_color(make_color_rgb(45, 60, 82));
        draw_text_transformed(_gw * 0.5, 470, _tutorial_won ? "Great job finishing the tutorial!" : "Good try! You can play the tutorial again anytime.", 1.25, 1.25, 0);
        draw_set_color(make_color_rgb(35, 145, 225));
        draw_roundrect(_gw * 0.5 - 270, 565, _gw * 0.5 + 270, 640, false);
        draw_set_color(c_white);
        draw_text_transformed(_gw * 0.5, 602, "RETURN TO MAIN MENU", 1.35, 1.35, 0);
        exit;
    }
    draw_set_color(make_color_rgb(255, 210, 70));
    draw_text_transformed(_gw * 0.5, 300, match.last_message, 2, 2, 0);
    draw_set_color(c_white);
    draw_text_transformed(_gw * 0.5, 480, "ENTER - MAIN MENU", 1.5, 1.5, 0);
    draw_set_color(make_color_rgb(255, 210, 70));
    draw_text_transformed(_gw * 0.5, 570, "BATTLE COINS: " + string(battle_coins), 1.35, 1.35, 0);
    if (last_coin_reward > 0) {
        draw_set_color(make_color_rgb(110, 235, 155));
        draw_text_transformed(_gw * 0.5, 630, "REWARD EARNED: +" + string(last_coin_reward), 1.25, 1.25, 0);
    }
    exit;
}

if (screen == "battle") {
    var _turn_index = bp_current_player_index(match);
    var _current_index = battle_display_player;
    var _team_size = array_length(match.players[0].pets);
    var _showing_fx = combat_fx_timer > 0;
    draw_clear(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(make_color_rgb(255, 210, 70));
    draw_text_transformed(30, 18, "Round " + string(match.round) + "  |  " + match.players[_turn_index].name + "'s turn", 1.35, 1.35, 0);
    draw_set_color(make_color_rgb(45, 57, 78));
    draw_text(30, 54, match.last_message);

    if (battle_view_player == _current_index || battle_view_player < 0 || battle_view_player >= array_length(match.players) || match.players[battle_view_player].eliminated) {
        for (var _find_opponent = 0; _find_opponent < array_length(match.players); _find_opponent++) {
            if (_find_opponent != _current_index && !match.players[_find_opponent].eliminated) { battle_view_player = _find_opponent; break; }
        }
    }

    draw_set_halign(fa_center);
    draw_set_color(make_color_rgb(35, 48, 70));
    draw_text_transformed(365, 112, "YOUR PETS - " + match.players[_current_index].name, 1.35, 1.35, 0);

    if (array_length(match.players) > 2) {
        var _opponent_tab = 0;
        for (var _opponent_player = 0; _opponent_player < array_length(match.players); _opponent_player++) {
            if (_opponent_player == _current_index) continue;
            var _opponent_tab_x = 760 + (_opponent_tab mod 4) * 205;
            var _opponent_tab_y = 72 + (_opponent_tab div 4) * 55;
            draw_set_color(_opponent_player == battle_view_player ? make_color_rgb(45, 155, 90) : make_color_rgb(225, 232, 240));
            draw_roundrect(_opponent_tab_x, _opponent_tab_y, _opponent_tab_x + 190, _opponent_tab_y + 45, false);
            draw_set_color(_opponent_player == battle_view_player ? c_white : make_color_rgb(50, 66, 88));
            draw_text(_opponent_tab_x + 95, _opponent_tab_y + 22, match.players[_opponent_player].name + (match.players[_opponent_player].eliminated ? " - OUT" : ""));
            _opponent_tab += 1;
        }
    } else {
        draw_set_color(make_color_rgb(35, 48, 70));
        draw_text_transformed(1235, 112, "OPPONENT - " + match.players[battle_view_player].name, 1.35, 1.35, 0);
    }

    for (var _battle_side = 0; _battle_side < 2; _battle_side++) {
        var _display_player_index = _battle_side == 0 ? _current_index : battle_view_player;
        var _display_player = match.players[_display_player_index];
        var _side_start_x = _battle_side == 0 ? 80 : 945;

        for (var _side_pet_slot = 0; _side_pet_slot < _team_size; _side_pet_slot++) {
            var _side_pet = _display_player.pets[_side_pet_slot];
            var _side_pet_x = _side_start_x;
            var _side_pet_y = _team_size <= 1 ? 350 : 175 + _side_pet_slot * (405 / (_team_size - 1));
            var _side_pet_flat = _display_player_index * _team_size + _side_pet_slot;
            var _side_is_actor = _showing_fx ? (_display_player_index == combat_fx.actor_player && _side_pet_slot == combat_fx.actor_slot) : (_battle_side == 0 && _side_pet_slot == selected_actor);
            var _side_is_target = _showing_fx ? (_display_player_index == combat_fx.target_player && _side_pet_slot == combat_fx.target_slot) : (_battle_side == 1 && _side_pet_flat == selected_target);
            var _side_health_ratio = clamp(_side_pet.health / _side_pet.definition.max_health, 0, 1);
            var _vertical_health_left = _battle_side == 0 ? _side_pet_x + 18 : _side_pet_x + 533;
            var _vertical_health_right = _vertical_health_left + 24;
            var _vertical_health_number_x = _battle_side == 0 ? _side_pet_x + 61 : _side_pet_x + 505;

            draw_set_color(make_color_rgb(214, 220, 230));
            draw_set_alpha(0.7);
            draw_ellipse(_side_pet_x + 45, _side_pet_y + 96, _side_pet_x + 285, _side_pet_y + 124, false);
            draw_set_alpha(1);
            if (_side_is_actor || _side_is_target) {
                draw_set_color(_side_is_target ? make_color_rgb(230, 65, 65) : make_color_rgb(45, 190, 95));
                draw_ellipse(_side_pet_x + 38, _side_pet_y - 9, _side_pet_x + 292, _side_pet_y + 126, true);
            }

            // Vertical health meter sits behind the pet and fills upward.
            draw_set_color(make_color_rgb(218, 225, 235));
            draw_roundrect(_vertical_health_left, _side_pet_y + 8, _vertical_health_right, _side_pet_y + 115, false);
            draw_set_color(_side_health_ratio > 0.35 ? make_color_rgb(55, 195, 105) : make_color_rgb(230, 75, 70));
            draw_roundrect(_vertical_health_left, _side_pet_y + 115 - 107 * _side_health_ratio, _vertical_health_right, _side_pet_y + 115, false);
            draw_set_color(make_color_rgb(48, 62, 82));
            draw_text(_vertical_health_number_x, _side_pet_y + 61, string(_side_pet.health));

            var _side_pet_sprite = bp_pet_state_sprite(_side_pet);
            if (_side_pet_sprite != -1) {
                if (_side_is_actor && _battle_side == 0) {
                    draw_pet_sprite_fit(_side_pet_sprite, _side_pet_x + 56, _side_pet_y - 10, 230, 132, _side_pet.health > 0 ? 1 : 0.32);
                } else {
                    draw_pet_sprite_fit(_side_pet_sprite, _side_pet_x + 72, _side_pet_y, 200, 116, _side_pet.health > 0 ? 1 : 0.32);
                }
            }

            var _side_pet_name = string_replace(_side_pet.definition.name, " (Placeholder)", "");
            draw_set_color(_side_pet.health > 0 ? make_color_rgb(35, 48, 70) : make_color_rgb(145, 145, 155));
            var _side_name_scale = fit_text_scale(_side_pet_name, 285, 1.15);
            draw_text_transformed(_side_pet_x + 405, _side_pet_y + 27, _side_pet_name, _side_name_scale, _side_name_scale, 0);

        }
    }

    // Mouse-first action tray: choose an attack, then click an opposing pet.
    // A final knockout can leave selected_actor at -1 while its combat message is still visible.
    var _tray_pet_count = array_length(match.players[_current_index].pets);
    var _tray_pet_slot = clamp(selected_actor, 0, max(0, _tray_pet_count - 1));
    var _tray_pet = match.players[_current_index].pets[_tray_pet_slot];
    var _battle_button_names = [
        _tray_pet.definition.basic.name + "  -  " + string(_tray_pet.definition.basic.damage + _tray_pet.attack_bonus) + " DAMAGE",
        _tray_pet.definition.super.name + "  -  " + string(_tray_pet.definition.super.damage + _tray_pet.attack_bonus) + " DAMAGE" + (_tray_pet.super_used ? " (USED)" : ""),
        "SPECIALTY CARD: " + match.players[_current_index].card.name + (match.players[_current_index].card_used ? " (USED)" : "")
    ];
    var _battle_button_actions = ["basic", "super", "card"];
    for (var _battle_button_index = 0; _battle_button_index < 3; _battle_button_index++) {
        var _battle_button_x = 100 + _battle_button_index * 300;
        var _battle_button_selected = selected_action == _battle_button_actions[_battle_button_index];
        draw_set_color(_battle_button_selected && battle_action_armed ? make_color_rgb(35, 155, 85) : make_color_rgb(225, 232, 240));
        draw_roundrect(_battle_button_x, 735, _battle_button_x + 270, 805, false);
        draw_set_color(_battle_button_selected && battle_action_armed ? c_white : make_color_rgb(42, 58, 80));
        var _battle_button_scale = fit_text_scale(_battle_button_names[_battle_button_index], 245, 1);
        draw_text_transformed(_battle_button_x + 135, 770, _battle_button_names[_battle_button_index], _battle_button_scale, _battle_button_scale, 0);
    }

    // The selected pet's full health is always shown to the right of its attacks.
    var _tray_health_ratio = clamp(_tray_pet.health / _tray_pet.definition.max_health, 0, 1);
    draw_set_color(make_color_rgb(245, 247, 251));
    var _tray_is_lucky = _tray_pet.definition.id == "lucky_jack";
    var _tray_health_right = _tray_is_lucky ? 1230 : 1530;
    draw_roundrect(1015, 735, _tray_health_right, 805, false);
    draw_set_color(make_color_rgb(42, 58, 80));
    var _tray_health_center = (1015 + _tray_health_right) * 0.5;
    draw_text(_tray_health_center, 752, string_replace(_tray_pet.definition.name, " (Placeholder)", "") + " HEALTH");
    draw_set_color(make_color_rgb(218, 225, 235));
    var _tray_health_bar_left = 1035;
    var _tray_health_bar_right = _tray_is_lucky ? 1210 : 1495;
    draw_roundrect(_tray_health_bar_left, 770, _tray_health_bar_right, 794, false);
    draw_set_color(_tray_health_ratio > 0.35 ? make_color_rgb(55, 195, 105) : make_color_rgb(230, 75, 70));
    draw_roundrect(_tray_health_bar_left, 770, _tray_health_bar_left + (_tray_health_bar_right - _tray_health_bar_left) * _tray_health_ratio, 794, false);
    draw_set_color(make_color_rgb(30, 44, 62));
    draw_text(_tray_health_center, 782, string(_tray_pet.health) + " / " + string(_tray_pet.definition.max_health));
    if (_tray_is_lucky) {
        var _battle_lucky_ready = bp_lucky_can_level_up(_tray_pet, match.round);
        draw_set_color(_battle_lucky_ready ? make_color_rgb(35, 175, 80) : make_color_rgb(105, 125, 145));
        draw_roundrect(1245, 735, 1530, 805, false);
        draw_set_color(make_color_rgb(255, 205, 45));
        draw_roundrect(1245, 735, 1530, 805, true);
        draw_set_color(c_white);
        if (_tray_pet.lucky_level >= 5) {
            draw_text(1388, 770, "MAX LUCK - LEVEL 5");
        } else if (_battle_lucky_ready) {
            draw_text_transformed(1388, 770, "LUCK UP!  LEVEL " + string(_tray_pet.lucky_level + 1), 1.15, 1.15, 0);
        } else {
            var _battle_lucky_left = max(0, ceil(bp_lucky_required_seconds(_tray_pet) - _tray_pet.lucky_level_seconds));
            var _battle_lucky_seconds_text = _battle_lucky_left mod 60 < 10 ? "0" + string(_battle_lucky_left mod 60) : string(_battle_lucky_left mod 60);
            var _battle_lucky_status = _battle_lucky_left > 0 ? string(_battle_lucky_left div 60) + ":" + _battle_lucky_seconds_text : "WAIT FOR ROUND " + string(_tray_pet.lucky_level_start_round + 1);
            draw_text(1388, 758, "LEVEL " + string(_tray_pet.lucky_level) + " - " + string(_tray_pet.luck_boost) + "% LUCK");
            draw_text(1388, 786, _battle_lucky_status);
        }
    }
    draw_set_halign(fa_left);

    if (false) for (var _p = 0; _p < array_length(match.players); _p++) {
        var _col = _p mod 4;
        var _row = _p div 4;
        var _px = 25 + _col * 392;
        var _py = 100 + _row * 335;
        var _panel_edge = _p == _current_index && !_showing_fx ? make_color_rgb(220, 172, 38) : make_color_rgb(205, 215, 230);
        if (match.players[_p].eliminated) _panel_edge = make_color_rgb(205, 185, 190);
        draw_set_color(make_color_rgb(220, 226, 236));
        draw_roundrect(_px + 6, _py + 8, _px + 376, _py + 313, false);
        draw_set_color(c_white);
        draw_roundrect(_px, _py, _px + 370, _py + 305, false);
        draw_set_color(_panel_edge);
        draw_roundrect(_px, _py, _px + 370, _py + 305, true);
        draw_set_color(make_color_rgb(35, 48, 70));
        draw_text(_px + 12, _py + 10, match.players[_p].name + (match.players[_p].is_bot ? " [BOT]" : ""));
        draw_set_color(match.players[_p].card_used ? make_color_rgb(235, 232, 240) : make_color_rgb(238, 225, 250));
        draw_roundrect(_px + 9, _py + 34, _px + 361, _py + 88, false);
        draw_set_color(make_color_rgb(72, 45, 100));
        draw_text(_px + 17, _py + 38, "SPECIALTY: " + match.players[_p].card.name + (match.players[_p].card_used ? " (USED)" : ""));
        draw_set_color(make_color_rgb(92, 72, 112));
        draw_text_ext(_px + 17, _py + 56, match.players[_p].card.description, 12, 338);

        var _pet_columns = 2;
        var _pet_rows = ceil(_team_size / _pet_columns);
        var _card_width = (350 - 6) / _pet_columns;
        var _card_height = (199 - (_pet_rows - 1) * 6) / _pet_rows;
        var _compact_cards = _pet_rows > 1;
        for (var _s = 0; _s < _team_size; _s++) {
            var _pet = match.players[_p].pets[_s];
            var _pet_col = _s mod _pet_columns;
            var _pet_row = _s div _pet_columns;
            var _cx = _px + 10 + _pet_col * (_card_width + 6);
            var _cy = _py + 96 + _pet_row * (_card_height + 6);
            var _flat = _p * _team_size + _s;
            var _is_actor = _showing_fx ? (_p == combat_fx.actor_player && _s == combat_fx.actor_slot) : (_p == _current_index && _s == selected_actor);
            var _is_target = _showing_fx ? (_p == combat_fx.target_player && _s == combat_fx.target_slot) : (_flat == selected_target);
            var _pulse = 1 + 0.025 * sin(current_time * 0.018);
            var _grow = (_is_actor || _is_target) ? 5 * _pulse : 0;
            // Pets stand over a soft floor shadow instead of living inside rectangular cards.
            draw_set_color(_pet.health <= 0 ? make_color_rgb(225, 225, 230) : make_color_rgb(210, 218, 230));
            draw_set_alpha(0.72);
            draw_ellipse(_cx + 24, _cy + _card_height - 28, _cx + _card_width - 24, _cy + _card_height - 10, false);
            draw_set_alpha(1);
            if (_is_actor || _is_target) {
                draw_set_color(_is_target ? make_color_rgb(230, 65, 65) : make_color_rgb(45, 190, 95));
                draw_set_alpha(0.85);
                draw_ellipse(_cx + 3 - _grow, _cy + 2 - _grow, _cx + _card_width - 3 + _grow, _cy + _card_height - 5 + _grow, true);
                draw_set_alpha(1);
            }

            var _short_pet_name = string_replace(_pet.definition.name, " (Placeholder)", "");
            var _status = (_pet.shield > 0 ? "Shield " : "") + (_pet.stun_turns > 0 ? "Stunned " : "") + (_pet.tail_spike_active ? "Tail Spike" : "");
            if (_compact_cards) {
                if (_pet.definition.sprite != -1) draw_pet_sprite_fit(_pet.definition.sprite, _cx + 5, _cy + 5, 47, 54, _pet.health > 0 ? 1 : 0.35);
                draw_set_halign(fa_left);
                draw_set_color(make_color_rgb(35, 48, 70));
                var _compact_text_width = _card_width - 63;
                var _compact_name_scale = fit_text_scale(_short_pet_name, _compact_text_width, 0.76);
                draw_text_transformed(_cx + 57, _cy + 7, _short_pet_name, _compact_name_scale, _compact_name_scale, 0);
                draw_set_color(make_color_rgb(65, 82, 108));
                var _compact_basic_text = "1 " + _pet.definition.basic.name + "  " + string(_pet.definition.basic.damage + _pet.attack_bonus);
                var _compact_basic_scale = fit_text_scale(_compact_basic_text, _compact_text_width, 0.76);
                draw_text_transformed(_cx + 57, _cy + 27, _compact_basic_text, _compact_basic_scale, _compact_basic_scale, 0);
                draw_set_color(_pet.super_used ? make_color_rgb(125, 130, 145) : make_color_rgb(255, 220, 105));
                var _compact_super_damage = _pet.definition.id == "bailly" ? "SLEEP; REST 3" : (_pet.definition.super.per_target_pet ? string(_pet.definition.super.damage) + "x PETS" : string(_pet.definition.super.damage + _pet.attack_bonus));
                var _compact_super_text = "2 " + _pet.definition.super.name + "  " + _compact_super_damage + (_pet.definition.id == "rocko" ? " +25 COUNTER" : "") + (_pet.definition.super.stun > 0 ? " +STUN" : "") + (_pet.definition.id == "luna" ? " +TURN" : "");
                var _compact_super_scale = fit_text_scale(_compact_super_text, _compact_text_width, 0.76);
                draw_text_transformed(_cx + 57, _cy + 46, _compact_super_text, _compact_super_scale, _compact_super_scale, 0);
                if (_pet.ghostability_active) { draw_set_color(make_color_rgb(205, 240, 255)); draw_text_transformed(_cx + 57, _cy + 62, "PHASING ACTIVE", 0.62, 0.62, 0); }
                draw_set_color(make_color_rgb(35, 35, 45));
                draw_rectangle(_cx + 7, _cy + 68, _cx + _card_width - 7, _cy + 80, false);
                draw_set_color(_pet.health > _pet.definition.max_health * 0.35 ? make_color_rgb(80, 220, 120) : make_color_rgb(235, 80, 75));
                draw_rectangle(_cx + 7, _cy + 68, _cx + 7 + (_card_width - 14) * (_pet.health / _pet.definition.max_health), _cy + 80, false);
                draw_set_halign(fa_center);
                draw_set_color(make_color_rgb(35, 48, 70));
                var _compact_health_text = string(_pet.health) + "/" + string(_pet.definition.max_health) + (_status == "" ? "" : "  " + _status);
                var _compact_health_scale = fit_text_scale(_compact_health_text, _card_width - 14, 1);
                draw_text_transformed(_cx + _card_width * 0.5, _cy + 82, _compact_health_text, _compact_health_scale, _compact_health_scale, 0);
            } else {
                draw_set_halign(fa_center);
                draw_set_color(make_color_rgb(35, 48, 70));
                var _tall_name_scale = fit_text_scale(_short_pet_name, _card_width - 14, 1);
                draw_text_transformed(_cx + _card_width * 0.5, _cy + 10, _short_pet_name, _tall_name_scale, _tall_name_scale, 0);

                if (_pet.definition.sprite != -1) {
                    draw_pet_sprite_fit(_pet.definition.sprite, _cx + 12, _cy + 30, _card_width - 24, 68, _pet.health > 0 ? 1 : 0.35);
                } else {
                    draw_set_color(make_color_rgb(82, 99, 130));
                    draw_roundrect(_cx + _card_width * 0.5 - 38, _cy + 38, _cx + _card_width * 0.5 + 38, _cy + 88, false);
                    draw_set_color(make_color_rgb(170, 185, 215));
                    draw_text_transformed(_cx + _card_width * 0.5, _cy + 63, "ART COMING SOON", 0.62, 0.62, 0);
                }

                draw_set_color(make_color_rgb(65, 82, 108));
                var _tall_basic_text = "1 " + _pet.definition.basic.name + "  " + string(_pet.definition.basic.damage + _pet.attack_bonus);
                var _tall_basic_scale = fit_text_scale(_tall_basic_text, _card_width - 14, 1);
                draw_text_transformed(_cx + _card_width * 0.5, _cy + 105, _tall_basic_text, _tall_basic_scale, _tall_basic_scale, 0);
                draw_set_color(_pet.super_used ? make_color_rgb(125, 130, 145) : make_color_rgb(255, 220, 105));
                var _tall_super_damage = _pet.definition.id == "bailly" ? "SLEEP; RESTS 3 ROUNDS" : (_pet.definition.super.per_target_pet ? string(_pet.definition.super.damage) + " x PETS" : string(_pet.definition.super.damage + _pet.attack_bonus));
                var _tall_super_text = "2 " + _pet.definition.super.name + "  " + _tall_super_damage + (_pet.definition.id == "rocko" ? " + 25 DAMAGE COUNTER" : "") + (_pet.definition.super.stun > 0 ? " + STUN" : "") + (_pet.definition.id == "luna" ? " + EXTRA TURN" : "");
                var _tall_super_scale = fit_text_scale(_tall_super_text, _card_width - 14, 1);
                draw_text_transformed(_cx + _card_width * 0.5, _cy + 130, _tall_super_text, _tall_super_scale, _tall_super_scale, 0);
                if (_pet.ghostability_active) { draw_set_color(make_color_rgb(205, 240, 255)); draw_text_transformed(_cx + _card_width * 0.5, _cy + 146, "PHASING ACTIVE - 70% AVOID", 0.65, 0.65, 0); }
                draw_set_color(make_color_rgb(35, 35, 45));
                draw_rectangle(_cx + 7, _cy + 154, _cx + _card_width - 7, _cy + 168, false);
                draw_set_color(_pet.health > _pet.definition.max_health * 0.35 ? make_color_rgb(80, 220, 120) : make_color_rgb(235, 80, 75));
                draw_rectangle(_cx + 7, _cy + 154, _cx + 7 + (_card_width - 14) * (_pet.health / _pet.definition.max_health), _cy + 168, false);
                draw_set_color(make_color_rgb(35, 48, 70));
                draw_text(_cx + _card_width * 0.5, _cy + 174, string(_pet.health) + "/" + string(_pet.definition.max_health));
                draw_set_color(make_color_rgb(185, 205, 235));
                draw_text(_cx + _card_width * 0.5, _cy + 190, _status);
            }
            draw_set_halign(fa_left);
        }
    }

    draw_set_color(make_color_rgb(242, 245, 250));
    draw_rectangle(0, 820, _gw, _gh, false);
    draw_set_color(make_color_rgb(35, 48, 70));
    draw_text(25, 832, "CLICK YOUR PET  >  CLICK AN ATTACK  >  CLICK AN OPPONENT PET     |     ESC: Pause     H: All Controls");
    draw_set_color(make_color_rgb(255, 210, 70));
    if (!_showing_fx) {
        var _has_selected_pet = selected_actor >= 0 && selected_actor < array_length(match.players[_current_index].pets);
        var _selected_pet = _has_selected_pet ? match.players[_current_index].pets[selected_actor] : undefined;
        var _selected_target_pet = selected_target >= 0 ? match.players[selected_target div _team_size].pets[selected_target mod _team_size] : undefined;
        var _selection_text = match.players[_current_index].card.name + " - " + match.players[_current_index].card.description;
        if (selected_action != "card" && _has_selected_pet) {
            if (selected_action == "super") {
                var _selected_super_damage = _selected_pet.definition.super.damage;
                if (_selected_pet.definition.super.per_target_pet && selected_target >= 0) {
                    _selected_super_damage *= bp_player_living_pet_count(match.players[selected_target div _team_size]);
                }
                _selection_text = _selected_pet.definition.id == "bailly" ? "Pretty Princess - target sleeps until revived; Bailly rests 3 rounds but can be attacked" : (_selected_pet.definition.super.name + " - " + string(_selected_super_damage + _selected_pet.attack_bonus) + " damage" + (_selected_pet.definition.id == "rocko" ? " + activates 25 damage counterattack" : "") + (_selected_pet.definition.id == "ghost_axle" ? " + activates 70% hostile-damage phasing" : "") + (_selected_pet.definition.super.per_target_pet ? " (40 x living opposing pets)" : "") + (_selected_pet.definition.super.stun > 0 ? " + stun next turn" : "") + (_selected_pet.definition.id == "luna" ? " + extra turn" : ""));
            } else {
                _selection_text = _selected_pet.definition.basic.name + " - " + string(_selected_pet.definition.basic.damage + _selected_pet.attack_bonus) + " damage";
            }
        }
        draw_text(25, 870, "SELECTED: " + (_has_selected_pet ? _selected_pet.definition.name : "Specialty Card") + " | " + _selection_text + (_selected_target_pet == undefined ? "" : " | TARGET: " + _selected_target_pet.definition.name));
    }
    if (tutorial) {
        draw_set_halign(fa_right);
        draw_set_color(make_color_rgb(145, 220, 255));
        draw_text(_gw - 25, 870, "Tutorial: knock out every opposing pet to win.");
    }

    if (_showing_fx) {
        var _progress = 1 - combat_fx_timer / combat_fx.duration;
        draw_set_halign(fa_center);
        draw_set_color(make_color_rgb(10, 14, 27));
        draw_set_alpha(0.94);
        draw_roundrect(_gw * 0.5 - 310, 742, _gw * 0.5 + 310, 888, false);
        draw_set_alpha(1);
        draw_set_color(make_color_rgb(255, 210, 70));
        draw_text_transformed(_gw * 0.5, 775, combat_fx.title, 1.55, 1.55, 0);
        draw_set_color(combat_fx.damage > 0 ? make_color_rgb(255, 95, 85) : make_color_rgb(145, 220, 255));
        draw_text_transformed(_gw * 0.5, 825 - sin(_progress * pi) * 18, combat_fx.damage > 0 ? "-" + string(combat_fx.damage) + " DAMAGE" : "NO DAMAGE", 1.8, 1.8, 0);
        draw_set_color(c_white);
        draw_text_ext(_gw * 0.5, 866, combat_fx.message, 14, 580);
    } else if (controls_open) {
        draw_set_halign(fa_center);
        draw_set_color(make_color_rgb(13, 20, 38));
        draw_set_alpha(0.98);
        draw_roundrect(_gw * 0.5 - 460, 115, _gw * 0.5 + 460, 755, false);
        draw_set_alpha(1);
        draw_set_color(make_color_rgb(255, 210, 70));
        draw_text_transformed(_gw * 0.5, 160, "ALL BATTLE CONTROLS", 2, 2, 0);

        draw_set_halign(fa_left);
        draw_set_color(c_white);
        var _help_x = _gw * 0.5 - 380;
        draw_text(_help_x, 225, "Q / E");
        draw_text(_help_x + 180, 225, "Select which of your available pets will act.");
        draw_text(_help_x, 270, "LEFT / RIGHT");
        draw_text(_help_x + 180, 270, "Select a legal pet target. The target has a red outline.");
        draw_text(_help_x, 315, "1 - BASIC");
        draw_text(_help_x + 180, 315, "Select the acting pet's reusable basic attack.");
        draw_text(_help_x, 360, "2 - SUPER");
        draw_text(_help_x + 180, 360, "Select the acting pet's once-per-match super attack.");
        draw_text(_help_x, 405, "3 - SPECIALTY");
        draw_text(_help_x + 180, 405, "Select your public specialty card and a legal target.");
        draw_text(_help_x, 450, "ENTER");
        draw_text(_help_x + 180, 450, "Confirm and perform the currently selected action.");
        draw_text(_help_x, 495, "F - DETAILS");
        draw_text(_help_x + 180, 495, "Flip open the targeted pet's detailed card.");
        draw_text(_help_x, 540, "A / T");
        draw_text(_help_x + 180, 540, "Inside Details, switch between Acting pet and Target pet.");
        draw_text(_help_x, 585, "ESC");
        draw_text(_help_x + 180, 585, "Pause; then Resume, return to Main Menu, or Exit Battlepets.");
        draw_text(_help_x, 630, "H - HELP");
        draw_text(_help_x + 180, 630, "Open or close this complete controls panel.");

        draw_set_halign(fa_center);
        draw_set_color(make_color_rgb(150, 170, 205));
        draw_text(_gw * 0.5, 705, "Press H or ESC to return to the battle");
    } else if (details_open && detail_player >= 0 && detail_slot >= 0) {
        var _detail_owner = match.players[detail_player];
        var _detail_pet = _detail_owner.pets[detail_slot];
        var _details_are_actor = detail_player == _current_index && detail_slot == selected_actor;
        draw_set_halign(fa_center);
        draw_set_color(make_color_rgb(17, 25, 47));
        draw_set_alpha(0.98);
        draw_roundrect(_gw * 0.5 - 350, 215, _gw * 0.5 + 350, 690, false);
        draw_set_alpha(1);
        draw_set_color(make_color_rgb(255, 210, 70));
        draw_text_transformed(_gw * 0.5, 260, _detail_pet.definition.name, 2, 2, 0);
        draw_set_color(c_white);
        draw_text(_gw * 0.5, 305, (_details_are_actor ? "YOUR ACTING PET" : "TARGET PET") + " - " + _detail_owner.name);
        draw_text(_gw * 0.5, 335, "Health: " + string(_detail_pet.health) + "/" + string(_detail_pet.definition.max_health) + "    Tags: " + string(_detail_pet.definition.tags));
        draw_text_transformed(_gw * 0.5, 395, "BASIC - " + _detail_pet.definition.basic.name + " - " + string(_detail_pet.definition.basic.damage + _detail_pet.attack_bonus) + " damage", 1.35, 1.35, 0);
        var _detail_super_damage = _detail_pet.definition.id == "bailly" ? "SLEEP; BAILLY RESTS 3 ROUNDS (TARGETABLE)" : (_detail_pet.definition.super.per_target_pet ? string(_detail_pet.definition.super.damage) + " x TARGET'S LIVING PETS" : string(_detail_pet.definition.super.damage + _detail_pet.attack_bonus) + " damage");
        var _detail_super_effect = _detail_pet.definition.id == "rocko" ? " + ACTIVATES 25 DAMAGE COUNTER" : (_detail_pet.definition.id == "ghost_axle" ? " + ACTIVATES 70% PHASING" : "");
        var _detail_super_text = "SUPER - " + _detail_pet.definition.super.name + " - " + _detail_super_damage + _detail_super_effect + (_detail_pet.definition.super.stun > 0 ? " + STUN NEXT TURN" : "") + (_detail_pet.definition.id == "luna" ? " + EXTRA TURN" : "") + (_detail_pet.super_used ? " (USED)" : " (ONCE PER MATCH)");
        var _detail_super_scale = fit_text_scale(_detail_super_text, 650, 1.35);
        draw_text_transformed(_gw * 0.5, 450, _detail_super_text, _detail_super_scale, _detail_super_scale, 0);
        if (_detail_pet.ghostability_active) { draw_set_color(make_color_rgb(205, 240, 255)); draw_text(_gw * 0.5, 485, "PHASING ACTIVE: 70% chance hostile damage does nothing"); }
        if (_detail_pet.tail_spike_active) { draw_set_color(make_color_rgb(235, 150, 175)); draw_text(_gw * 0.5, 485, "TAIL SPIKE ACTIVE: attackers take 25 damage"); }
        draw_set_color(make_color_rgb(180, 235, 205));
        draw_text_ext(_gw * 0.5, 515, "ABILITY: " + _detail_pet.definition.ability, 18, 620);
        draw_set_color(make_color_rgb(225, 205, 240));
        draw_text_ext(_gw * 0.5, 575, "SPECIALTY: " + _detail_owner.card.name + " - " + _detail_owner.card.description + (_detail_owner.card_used ? " (USED)" : ""), 18, 620);
        draw_set_color(make_color_rgb(150, 170, 205));
        draw_text(_gw * 0.5, 650, "A - ACTING PET    T - TARGET PET    F - FLIP BACK");
    }
}
