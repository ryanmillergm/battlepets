function bp_pet_definition(_id, _name, _rarity, _health, _basic_name, _basic_damage, _super_name, _super_damage, _tags, _sprite, _unblockable, _super_stun, _super_per_target_pet, _owner_only, _incoming_damage_chance) {
    return {
        id: _id,
        name: _name,
        rarity: _rarity,
        max_health: _health,
        tags: _tags,
        sprite: _sprite,
        current_level: 1,
        max_level: _id == "lucky_jack" ? 5 : 1,
        level_sprites: _id == "lucky_jack" ? [LuckyJack, LuckyJackLevel2, LuckyJackLevel3, LuckyJackLevel4, -1] : [_sprite],
        basic: { name: _basic_name, damage: _basic_damage, unblockable: _unblockable, stun: 0, per_target_pet: false },
        super: {
            name: _super_name,
            damage: _super_damage,
            unblockable: false,
            stun: is_undefined(_super_stun) ? 0 : _super_stun,
            per_target_pet: is_undefined(_super_per_target_pet) ? false : _super_per_target_pet
        },
        ability: _id == "rocko" ? "Tail Spike activates a defense that deals 25 damage to any pet that attacks Rocko" : (_id == "ghost_axle" ? "Ghostability activates phasing: 70% of hostile damage attempts pass through" : (_id == "luna" ? "Luna Tuna Breath stuns its target and grants an extra turn" : (_id == "bailly" ? "Pretty Princess puts its target out until revived; Bailly then rests for 3 rounds" : (!is_undefined(_incoming_damage_chance) && _incoming_damage_chance < 100 ? "Ghost: hostile damage has only a " + string(_incoming_damage_chance) + "% chance to connect" : (_unblockable ? "Quick: basic attacks cannot be blocked" : "None"))))),
        owner_only: is_undefined(_owner_only) ? false : _owner_only,
        fixed_legendary_chance: (_id == "axle" || _id == "porcha_mercadies") ? 1.5 : 0,
        legendary_pack_chance: _id == "luna" ? 5 : (_id == "bailly" ? 2 : ((_id == "axle" || _id == "porcha_mercadies") ? 1.5 : 0)),
        incoming_damage_chance: is_undefined(_incoming_damage_chance) ? 100 : clamp(_incoming_damage_chance, 0, 100)
    };
}

function bp_pack_definition(_id, _name, _price, _maximum_rarity, _weights, _color, _sprite) {
    return { id: _id, name: _name, price: _price, maximum_rarity: _maximum_rarity, weights: _weights, color: _color, sprite: _sprite };
}

function bp_pack_roll_rarity(_pack, _roll) {
    var _remaining = clamp(floor(_roll), 0, 99);
    for (var _rarity = 0; _rarity < array_length(_pack.weights); _rarity++) {
        if (_remaining < _pack.weights[_rarity]) return _rarity;
        _remaining -= _pack.weights[_rarity];
    }
    return _pack.maximum_rarity;
}

function bp_card_definition(_id, _name, _description, _effect, _amount) {
    return {
        id: _id,
        name: _name,
        description: _description,
        effect: _effect,
        amount: _amount,
        consumes_action: true,
        max_uses: 1
    };
}

function bp_catalog_create() {
    var _pets = [
        bp_pet_definition("bailly", "Bailly", 3, 90, "Begging", 45, "Pretty Princess", 0, ["dog", "fur"], Bailly, false),
        bp_pet_definition("porcha_mercadies", "Porcha & Mercadies", 3, 160, "Aggressive", 50, "Double Hair", 70, ["dog", "fur"], BPPorchaandMercadies_2, false, 1),
        bp_pet_definition("rocko", "Rocko", 0, 100, "Nibble", 20, "Tail Spike", 50, ["rat", "fur"], Rocko, false),
        bp_pet_definition("sid", "Sid", 0, 100, "Quick Bite", 20, "Sneaky Strike", 35, ["fur"], -1, false),
        bp_pet_definition("jack", "Jack", 2, 140, "Bump", 12, "Rockslide", 30, ["cat", "fur"], Sprite9, false),
        bp_pet_definition("axle", "Axle", 3, 130, "Tail Whip", 45, "Multistrike", 40, ["dog", "fur"], Axle, false, 0, true),
        bp_pet_definition("whisk", "Whisk (Placeholder)", 1, 78, "Swipe", 19, "Nine Lives", 35, ["cat", "fur"], -1, true),
        bp_pet_definition("goldy", "Goldy", 0, 100, "Golden Bark", 20, "Shining Pounce", 35, ["fur"], -1, false),
        bp_pet_definition("luna", "Luna", 3, 105, "Jump Kick", 25, "Luna Tuna Breath", 70, ["dog", "fur"], Luna, false, 1),
        bp_pet_definition("lucky_jack", "Lucky Jack", 2, 140, "Bump", 12, "Rockslide", 30, ["cat", "fur", "lucky"], LuckyJack, false),
        bp_pet_definition("ghost_axle", "Ghost Axle", 4, 150, "InvisiCrunch", 50, "Ghostability", 70, ["dog", "ghost", "fur"], GhostAxle, false, 0, false, true, 100)
    ];

    var _cards = [
        bp_card_definition("guard", "Guardian Shield", "Give one living pet a shield that blocks the next blockable attack.", "shield", 1),
        bp_card_definition("revive", "Second Chance", "Return one knocked-out pet at half health.", "revive", 50),
        bp_card_definition("sting", "Surprise Sting", "Deal 18 damage to an opposing pet.", "damage", 18),
        bp_card_definition("stun", "Time Out", "Make an opposing pet unavailable for its owner's next turn.", "stun", 1),
        bp_card_definition("boost", "Power Snack", "Add 8 damage to one pet's attacks for the rest of the match.", "boost", 8)
    ];

    var _packs = [
        bp_pack_definition("basic", "Basic Battlepet Pack", 30, 0, [100, 0, 0, 0], make_color_rgb(95, 170, 105), Battlepetpack),
        bp_pack_definition("uncommon", "Uncommon Battlepet Pack", 50, 1, [45, 55, 0, 0], make_color_rgb(70, 145, 220), uncommonbattlepetpack),
        bp_pack_definition("epic", "Epic Battlepet Pack", 75, 2, [30, 50, 20, 0], make_color_rgb(155, 85, 205), Epicbattlepetpack_runtime),
        bp_pack_definition("legendary", "Legendary Battlepet Pack", 100, 3, [23, 37, 30, 10], make_color_rgb(220, 155, 35), Legendarybattlepetpack)
    ];

    return { pets: _pets, cards: _cards, packs: _packs, version: 3 };
}
