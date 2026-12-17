class Interpreter
  def shop_obj_combat
    # Avant d'ouvrir le shop, le joueur choisi la boutique à laquelle il souhaite accéder
    # Son choix est stocké dans la variable 26
    case $game_variables[26]
    when 1
    # Puissance générale
    open_shop(
      [:choice_band, :choice_scarf, :choice_specs, :muscle_band, :wise_glasses, :expert_belt],
      {
        choice_band: 7500, choice_scarf: 7500, choice_specs: 7500, muscle_band: 4000, wise_glasses: 4000, expert_belt: 5000,
      },
      show_background: true)

    when 2
    # Orbes
    open_shop([:life_orb, :toxic_orb, :flame_orb],{life_orb: 6000, flame_orb: 5000, toxic_orb: 5000}, show_background: true)

    when 3
    # Boost d'un type
    open_shop(
      [:black_glasses, :soft_sand, :hard_stone, :miracle_seed, :black_belt, :magnet, :mystic_water, :sharp_beak,
      :poison_barb, :never_melt_ice, :spell_tag, :twisted_spoon, :charcoal, :dragon_fang, :silk_scarf, :silver_powder, :fairy_feather],
      {
        black_glasses: 3000, soft_sand: 3000, hard_stone: 3000, miracle_seed: 3000, black_belt: 3000, magnet: 3000, mystic_water: 3000,
        sharp_beak: 3000, poison_barb: 3000, never_melt_ice: 3000, spell_tag: 3000, twisted_spoon: 3000, charcoal: 3000, dragon_fang: 3000,
        silk_scarf: 3000, silver_powder: 3000, fairy_feather: 3000
      },
      show_background: true)

    when 4
    # Divers
    open_shop(
      [:light_clay, :scope_lens, :wide_lens, :leftovers, :rocky_helmet, :assault_vest, :eviolite, :room_service, :throat_spray, :weakness_policy],
      {light_clay: 3000, scope_lens: 3000, wide_lens: 3000, leftovers: 9000, rocky_helmet: 15000, assault_vest: 12000, eviolite: 15000, room_service: 4000, throat_spray: 4000, weakness_policy: 4000}, show_background: true)
    else
      log_error("Choix impossible détecté")
    end
  end

  # La boutique des objets comme les Pokéball ou le soin.
  # Varie suivant le nombre de badges pour donner plus de choix.
  def shop_basic_items
    if $game_switches[Yuki::Sw::INFINITE_MODE]
      open_shop([:poke_ball, :great_ball, :ultra_ball, :sell_ball, :vente_ball_v2, :potion, :super_potion, :hyper_potion, :revive, :antidote, :paralyze_heal, :awakening,
      :burn_heal, :ice_heal, :repel, :super_repel, :max_repel, :ability_capsule, :ability_patch, :max_potion, :full_restore], show_background: true)
      return
    end

    case $game_variables[988] # Nombre de badges
      # Je divise la boutique par "trois" niveaux : Pokéball - Superball - Hyperball.
      # La plupart des objets ont 3 niveaux de puissance.
    when 0
      open_shop([:poke_ball, :sell_ball, :potion, :antidote, :paralyze_heal, :awakening,
        :burn_heal, :ice_heal, :repel], show_background: true)
    when 1
      open_shop([:poke_ball, :great_ball, :sell_ball, :potion, :super_potion, :revive, :antidote, :paralyze_heal, :awakening,
        :burn_heal, :ice_heal, :repel], show_background: true)
    when 2..3
      open_shop([:poke_ball, :great_ball, :sell_ball, :potion, :super_potion, :hyper_potion, :revive, :antidote, :paralyze_heal, :awakening,
        :burn_heal, :ice_heal, :repel, :super_repel, :ability_capsule], show_background: true)
    when 4..5
      open_shop([:poke_ball, :great_ball, :ultra_ball, :sell_ball, :potion, :super_potion, :hyper_potion, :revive, :antidote, :paralyze_heal, :awakening,
        :burn_heal, :ice_heal, :repel, :super_repel, :max_repel, :ability_capsule, :ability_patch, :max_potion, :full_restore], show_background: true)
    else
      log_error("Nombre de badge anormal")
    end
  end

  def add_shop_candy_old_save
    if PFM.game_state.shop.shop_list[:shop_candy] == nil
      add_limited_shop(:shop_candy, [:exp_candy_xs, :exp_candy_s, :bonbon_exp_m, :exp_candy_l, :exp_candy_xl], [15, 15, 10, 5, 3], shop_rewrite: true)
    end
  end

  def vendeur_bonbon
    open_shop(:shop_candy)
  end

  def infinite_vendeur_bonbon
    open_shop([:exp_candy_xs, :exp_candy_s, :bonbon_exp_m, :exp_candy_l, :exp_candy_xl], show_background: true)
  end

  def add_rom_shop
    add_limited_shop(:shop_rom, [:fighting_memory, :flying_memory, :poison_memory, :ground_memory, :rock_memory,
                                  :bug_memory, :ghost_memory, :steel_memory, :fire_memory, :water_memory, :grass_memory,
                                  :electric_memory, :psychic_memory, :ice_memory, :dragon_memory, :dark_memory, :fairy_memory],
                                  [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], shop_rewrite: true)
  end
end


