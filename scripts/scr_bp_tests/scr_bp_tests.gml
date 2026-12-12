function bp_test_check(_condition, _message) {
    if (_condition) return true;
    show_debug_message("BATTLEPETS TEST FAILED: " + _message);
    return false;
}

function bp_run_self_tests(_catalog) {
    var _passed = true;

    _passed = bp_test_check(array_length(_catalog.packs) == 4, "four pack tiers") && _passed;
    for (var _pack_test = 0; _pack_test < array_length(_catalog.packs); _pack_test++) {
        var _weight_total = 0;
        for (var _weight_test = 0; _weight_test < array_length(_catalog.packs[_pack_test].weights); _weight_test++) {
            _weight_total += _catalog.packs[_pack_test].weights[_weight_test];
            if (_weight_test > _catalog.packs[_pack_test].maximum_rarity) {
                _passed = bp_test_check(_catalog.packs[_pack_test].weights[_weight_test] == 0, "pack excludes rarities above its tier") && _passed;
            }
        }
        _passed = bp_test_check(_weight_total == 100, "pack rarity odds total 100") && _passed;
        _passed = bp_test_check(bp_pack_roll_rarity(_catalog.packs[_pack_test], 0) <= _catalog.packs[_pack_test].maximum_rarity, "pack minimum roll respects tier") && _passed;
        _passed = bp_test_check(bp_pack_roll_rarity(_catalog.packs[_pack_test], 99) <= _catalog.packs[_pack_test].maximum_rarity, "pack maximum roll respects tier") && _passed;
    }
    _passed = bp_test_check(_catalog.packs[3].weights[3] == 10, "Legendary pack has 10 percent total legendary chance") && _passed;
    _passed = bp_test_check(_catalog.pets[1].fixed_legendary_chance == 1.5 && _catalog.pets[5].fixed_legendary_chance == 1.5, "Axle and Porcha & Mercadies stay fixed at 1.5 percent") && _passed;
    _passed = bp_test_check(_catalog.pets[0].rarity == 3 && _catalog.pets[0].legendary_pack_chance == 2, "Bailly is Legendary with a 2 percent pack chance") && _passed;
    _passed = bp_test_check(_catalog.pets[8].legendary_pack_chance == 5, "Luna has a 5 percent Legendary pack chance") && _passed;
    _passed = bp_test_check(_catalog.packs[2].weights[2] == 20, "Epic pack keeps a 20 percent epic chance") && _passed;

    for (var _players = 2; _players <= 8; _players++) {
        for (var _team_size = 2; _team_size <= 4; _team_size++) {
            var _names = [];
            var _bots = [];
            repeat (_players) {
                array_push(_names, "Test " + string(array_length(_names) + 1));
                array_push(_bots, false);
            }
            var _size_match = bp_match_create(_catalog, _names, _bots, _team_size, 0);
            _passed = bp_test_check(array_length(_size_match.players) == _players, "player count") && _passed;
            _passed = bp_test_check(array_length(_size_match.players[0].pets) == _team_size, "team size") && _passed;
            _passed = bp_test_check(array_length(_size_match.order) == _players, "turn order size") && _passed;
        }
    }

    var _shield_pet = bp_pet_state_create(_catalog.pets[0]);
    _shield_pet.shield = 1;
    var _blocked = bp_damage_pet(_shield_pet, 20, false);
    _passed = bp_test_check(_blocked == 0 && _shield_pet.health == _shield_pet.definition.max_health && _shield_pet.shield == 0, "shield blocks one attack") && _passed;
    var _unblocked = bp_damage_pet(_shield_pet, 20, true);
    _passed = bp_test_check(_unblocked == 20 && _shield_pet.health == _shield_pet.definition.max_health - 20, "unblockable bypasses shield") && _passed;

    var _rocko_match = bp_match_create(_catalog, ["Rocko Test", "Opponent"], [false, false], 1, 0);
    _rocko_match.order = [0, 1];
    _rocko_match.order_index = 0;
    _rocko_match.players[0].pets[0] = bp_pet_state_create(_catalog.pets[2]);
    _rocko_match.players[1].pets[0].health = 100;
    var _rocko_super = bp_apply_action(_rocko_match, 0, 0, "super", 1, 0);
    _passed = bp_test_check(_rocko_super && _rocko_match.players[1].pets[0].health == 50, "Tail Spike deals 50 damage") && _passed;
    _passed = bp_test_check(_rocko_match.players[0].pets[0].tail_spike_active, "Tail Spike activates Rocko's retaliation") && _passed;
    var _rocko_attacker_health = _rocko_match.players[1].pets[0].health;
    var _rocko_retaliation = bp_apply_action(_rocko_match, 1, 0, "basic", 0, 0);
    _passed = bp_test_check(_rocko_retaliation && _rocko_match.players[1].pets[0].health == _rocko_attacker_health - 25, "active Tail Spike deals 25 damage to Rocko's attacker") && _passed;
    _passed = bp_test_check(string_pos("damage back", _rocko_match.last_message) > 0, "Tail Spike retaliation is announced") && _passed;

    var _match = bp_match_create(_catalog, ["Alpha", "Beta"], [false, false], 2, 0);
    var _current = bp_current_player_index(_match);
    var _actor = bp_first_legal_actor(_match, _current);
    var _target_flat = bp_find_legal_target(_match, _current, _actor, "basic", -1, 1);
    var _target_player = _target_flat div 2;
    var _target_slot = _target_flat mod 2;
    var _before = _match.players[_target_player].pets[_target_slot].health;
    var _acted = bp_apply_action(_match, _current, _actor, "basic", _target_player, _target_slot);
    _passed = bp_test_check(_acted && _match.action_number == 1, "legal basic attack") && _passed;
    _passed = bp_test_check(_match.players[_target_player].pets[_target_slot].health < _before, "basic attack damage") && _passed;
    _passed = bp_test_check(_match.players[_target_player].has_been_attacked, "hostile action marks target player attacked") && _passed;

    var _multi_match = bp_match_create(_catalog, ["Axle Test", "Target Team"], [false, false], 4, 0);
    _multi_match.order = [0, 1];
    _multi_match.order_index = 0;
    _multi_match.players[0].pets[0] = bp_pet_state_create(_catalog.pets[5]);
    _multi_match.players[1].pets[0].health = 500;
    _multi_match.players[1].pets[3].health = 0;
    var _multi_acted = bp_apply_action(_multi_match, 0, 0, "super", 1, 0);
    _passed = bp_test_check(_multi_acted && _multi_match.players[1].pets[0].health == 380, "Axle Multistrike deals 40 per living opposing pet") && _passed;

    var _double_hair_match = bp_match_create(_catalog, ["Porcha Test", "Opponent"], [false, false], 1, 0);
    _double_hair_match.order = [0, 1];
    _double_hair_match.order_index = 0;
    _double_hair_match.players[0].pets[0] = bp_pet_state_create(_catalog.pets[1]);
    _double_hair_match.players[1].pets[0].health = 160;
    var _double_hair_acted = bp_apply_action(_double_hair_match, 0, 0, "super", 1, 0);
    _passed = bp_test_check(_double_hair_acted && bp_current_player_index(_double_hair_match) == 0, "Porcha & Mercadies Double Hair grants another turn") && _passed;
    _passed = bp_test_check(string_pos("another turn", _double_hair_match.last_message) > 0, "Double Hair extra turn is announced") && _passed;

    var _luna_match = bp_match_create(_catalog, ["Luna Test", "Opponent"], [false, false], 1, 0);
    _luna_match.order = [0, 1];
    _luna_match.order_index = 0;
    _luna_match.players[0].pets[0] = bp_pet_state_create(_catalog.pets[8]);
    _luna_match.players[1].pets[0].health = 105;
    var _luna_acted = bp_apply_action(_luna_match, 0, 0, "super", 1, 0);
    _passed = bp_test_check(_luna_acted && _luna_match.players[1].pets[0].health == 35, "Luna Tuna Breath deals 70 damage") && _passed;
    _passed = bp_test_check(_luna_match.players[1].pets[0].stun_turns == 1, "Luna Tuna Breath stuns its target for one turn") && _passed;
    _passed = bp_test_check(bp_current_player_index(_luna_match) == 0, "Luna Tuna Breath grants another turn") && _passed;
    _passed = bp_test_check(string_pos("another turn", _luna_match.last_message) > 0, "Luna extra turn is announced") && _passed;

    var _bailly_match = bp_match_create(_catalog, ["Bailly Test", "Opponent"], [false, false], 1, 0);
    _bailly_match.order = [0, 1];
    _bailly_match.order_index = 0;
    _bailly_match.players[0].pets[0] = bp_pet_state_create(_catalog.pets[0]);
    _bailly_match.players[1].card = _catalog.cards[1];
    var _bailly_acted = bp_apply_action(_bailly_match, 0, 0, "super", 1, 0);
    _passed = bp_test_check(_bailly_acted && _bailly_match.players[1].pets[0].health == 0, "Pretty Princess puts its target to sleep") && _passed;
    _passed = bp_test_check(string_pos("until revived", _bailly_match.last_message) > 0, "Pretty Princess explains the target can be revived") && _passed;
    _passed = bp_test_check(_bailly_match.players[0].pets[0].stun_turns == 3, "Pretty Princess makes Bailly rest for the next three rounds") && _passed;
    var _bailly_revived = bp_apply_action(_bailly_match, 1, 0, "card", 1, 0);
    _passed = bp_test_check(_bailly_revived && _bailly_match.players[1].pets[0].health > 0, "Pretty Princess target can be revived") && _passed;
    var _bailly_cannot_act = !bp_apply_action(_bailly_match, 0, 0, "basic", 1, 0);
    _passed = bp_test_check(_bailly_cannot_act, "Bailly cannot attack while resting") && _passed;
    _bailly_match.order_index = 1;
    var _bailly_health_before_targeted = _bailly_match.players[0].pets[0].health;
    var _resting_bailly_targeted = bp_apply_action(_bailly_match, 1, 0, "basic", 0, 0);
    _passed = bp_test_check(_resting_bailly_targeted && _bailly_match.players[0].pets[0].health < _bailly_health_before_targeted, "Resting Bailly can still be targeted and damaged") && _passed;

    var _ghost_match = bp_match_create(_catalog, ["Ghost Owner", "Opponent"], [false, false], 2, 0);
    _ghost_match.order = [0, 1];
    _ghost_match.order_index = 0;
    _ghost_match.players[0].pets[0] = bp_pet_state_create(_catalog.pets[array_length(_catalog.pets) - 1]);
    var _ghost_target_health = _ghost_match.players[1].pets[0].health;
    var _ghost_acted = bp_apply_action(_ghost_match, 0, 0, "super", 1, 0);
    _passed = bp_test_check(_ghost_acted && _ghost_match.players[0].pets[0].ghostability_active, "Ghostability activates phasing") && _passed;
    _passed = bp_test_check(_ghost_target_health - _ghost_match.players[1].pets[0].health == 70, "Ghostability deals 70 damage") && _passed;
    var _ghost_avoids = 0;
    random_set_seed(5030934);
    for (var _ghost_roll = 0; _ghost_roll < 100; _ghost_roll++) {
        var _ghost_state = _ghost_match.players[0].pets[0];
        _ghost_state.health = _ghost_state.definition.max_health;
        if (bp_damage_pet(_ghost_state, 10, false) == 0 && _ghost_state.damage_avoided) _ghost_avoids += 1;
    }
    _passed = bp_test_check(_ghost_avoids >= 55 && _ghost_avoids <= 85, "Ghostability avoids approximately 70 percent of hostile damage") && _passed;

    var _ai_match = bp_match_create(_catalog, ["Bot", "Low", "High", "Already"], [true, false, false, false], 2, 0);
    var _ai_player = bp_current_player_index(_ai_match);
    _ai_match.players[_ai_player].is_bot = true;
    for (var _ap = 0; _ap < array_length(_ai_match.players); _ap++) {
        if (_ap == _ai_player) continue;
        _ai_match.players[_ap].has_been_attacked = true;
    }
    var _low_player = (_ai_player + 1) mod 4;
    var _high_player = (_ai_player + 2) mod 4;
    _ai_match.players[_low_player].has_been_attacked = false;
    _ai_match.players[_high_player].has_been_attacked = false;
    for (var _ls = 0; _ls < 2; _ls++) _ai_match.players[_low_player].pets[_ls].health = 10;
    for (var _hs = 0; _hs < 2; _hs++) _ai_match.players[_high_player].pets[_hs].health = 70;
    var _ai_choice = bp_ai_choose_action(_ai_match, _ai_player);
    _passed = bp_test_check(_ai_choice.target_player == _high_player, "bot prioritizes highest-health untouched player") && _passed;

    var _lucky_definition = _catalog.pets[9];
    var _lucky_state = bp_pet_state_create(_lucky_definition);
    var _lucky_sprites = [LuckyJack, LuckyJackLevel2, LuckyJackLevel3, LuckyJackLevel4, LuckyJackLevel5];
    var _lucky_boosts = [5, 10, 25, 50, 50];
    var _lucky_waits = [60, 120, 180, 240];
    _passed = bp_test_check(_lucky_state.lucky_level == 1 && _lucky_state.luck_boost == 5 && bp_pet_state_sprite(_lucky_state) == LuckyJack, "Lucky Jack enters battle at Level 1") && _passed;
    for (var _step = 0; _step < array_length(_lucky_waits); _step++) {
        var _start_round = _step + 1;
        var _label = "Lucky Jack Level " + string(_step + 2);
        _passed = bp_test_check(bp_lucky_required_seconds(_lucky_state) == _lucky_waits[_step], _label + " wait time") && _passed;
        _lucky_state.lucky_level_seconds = _lucky_waits[_step] - 1;
        _passed = bp_test_check(!bp_lucky_level_up(_lucky_state, _start_round + 1), _label + " cannot unlock early") && _passed;
        _lucky_state.lucky_level_seconds = _lucky_waits[_step];
        _passed = bp_test_check(!bp_lucky_level_up(_lucky_state, _start_round), _label + " requires a new round") && _passed;
        _passed = bp_test_check(bp_lucky_level_up(_lucky_state, _start_round + 1) && _lucky_state.lucky_level == _step + 2, _label + " unlocks on time") && _passed;
        _passed = bp_test_check(_lucky_state.lucky_level_seconds == 0 && _lucky_state.lucky_level_start_round == _start_round + 1, _label + " resets both gates") && _passed;
        _passed = bp_test_check(_lucky_state.luck_boost == _lucky_boosts[_step + 1] && bp_pet_state_sprite(_lucky_state) == _lucky_sprites[_step + 1], _label + " boost and sprite") && _passed;
    }
    _lucky_state.lucky_level_seconds = 999;
    _passed = bp_test_check(!bp_lucky_level_up(_lucky_state, 6) && bp_lucky_required_seconds(_lucky_state) == 0 && _lucky_state.lucky_level == 5, "Lucky Jack cannot Luck Up beyond Level 5") && _passed;
    var _fresh_lucky = bp_pet_state_create(_lucky_definition);
    _passed = bp_test_check(_lucky_definition.sprite == LuckyJack && _fresh_lucky.lucky_level == 1 && _fresh_lucky.lucky_level_seconds == 0 && bp_pet_state_sprite(_fresh_lucky) == LuckyJack, "Luck Up leaves Inventory and new battles at Level 1") && _passed;

    show_debug_message(_passed ? "BATTLEPETS SELF-TESTS PASSED" : "BATTLEPETS SELF-TESTS FAILED");
    return _passed;
}
