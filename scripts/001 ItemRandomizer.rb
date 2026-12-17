module ItemRandomizer
  # Définition des probabilités de quantité pour chaque item
  # Format : { nombre_item => probabilité_en_pourcent }
  DEFAULT_QUANTITY_PROBS = {
    1 => 50,
    2 => 35,
    3 => 10,
    4 => 3,
    5 => 2
  }

  # Catégories par badge ou type
  # Chaque clé correspond à un badge (0..5) ou un type spécifique
  CATEGORIES = {
    0 => [:pokeball_1, :healing_1, :status_1, :classic_berries_1, :money_1],
    1 => [:pokeball_2, :healing_2, :status_1, :classic_berries_1, :med_1, :misc_1, :money_2, :rare_misc_1],
    2 => [:pokeball_3, :healing_3, :status_2, :rare_med_1, :med_1, :misc_2, :money_3, :classic_berries_2, :anti_dmg_berries, :rare_misc_1],
    3 => [:pokeball_4, :healing_3, :status_2, :rare_med_1, :med_2, :misc_3, :stones, :money_4, :classic_berries_2, :anti_dmg_berries, :rare_misc_2],
    4 => [:pokeball_4, :healing_4, :rare_med_2, :med_2, :stones, :money_5, :anti_dmg_berries, :rare_misc_3],
    5 => [:pokeball_5, :healing_5, :rare_med_2, :money_6, :anti_dmg_berries, :rare_misc_3]
  }

  # Définition des objets par type
  ITEMS_BY_TYPE = {
    pokeball_1: [:premier_ball, :poke_ball, :heal_ball],
    pokeball_2: [:premier_ball, :poke_ball, :heal_ball, :great_ball],
    pokeball_3: [:ultra_ball, :heal_ball, :great_ball, :net_ball, :nest_ball, :repeat_ball],
    pokeball_4: [:ultra_ball, :great_ball, :net_ball, :timer_ball, :repeat_ball],
    pokeball_5: [:ultra_ball, :quick_ball, :timer_ball],
    healing_1: [:potion, :berry_juice],
    healing_2: [:super_potion, :energy_powder, :fresh_water, :moomoo_milk, :soda_pop, :lemonade],
    healing_3: [:hyper_potion, :energy_root, :revive],
    healing_4: [:hyper_potion, :energy_root, :revive, :max_potion],
    healing_5: [:hyper_potion, :energy_root, :revive, :max_potion, :full_restore],
    status_1: [:antidote, :burn_heal, :ice_heal, :awakening, :paralyze_heal],
    status_2: [:full_heal, :heal_powder, :lava_cookie, :old_gateau],
    med_1: [:hp_up, :protein, :iron, :carbos, :calcium, :zinc],
    med_2: [:hp_up, :protein, :iron, :carbos, :calcium, :zinc, :pp_up, :pp_max],
    rare_med_1: [:ether, :elixir, :rare_candy],
    rare_med_2: [:ether, :elixir, :rare_candy, :max_ether, :max_elixir],
    misc_1: [:fluffy_tail, :poke_doll, :repel],
    misc_2: [:fluffy_tail, :poke_doll, :super_repel],
    misc_3: [:fluffy_tail, :poke_doll, :max_repel],
    stones: [:sun_stone, :moon_stone, :fire_stone, :thunder_stone, :water_stone, :leaf_stone, :shiny_stone, :dusk_stone, :dawn_stone, :oval_stone, :ice_stone],
    money_1: [:tiny_mushroom, :honey, :jolie_pierre, :herbe_fraiche, :bouquet_dalgues],
    money_2: [:tiny_mushroom, :little_gold_coin, :jolie_pierre_verte, :jolie_pierre_bleue, :pearl],
    money_3: [:jolie_pierre_bleue, :little_gold_coin, :jolie_pierre_violette, :corail_rose, :pearl, :sea_shell],
    money_4: [:jolie_pierre_violette, :triple_petit_champi, :sea_shell],
    money_5: [:jolie_pierre_doree, :triple_petit_champi, :big_mushroom, :nugget, :stardust],
    money_6: [:big_mushroom, :nugget, :stardust, :big_pearl, :balm_mushroom, :gold_gem],
    classic_berries_1: [:oran_berry, :cheri_berry, :pecha_berry],
    classic_berries_2: [:cheri_berry, :pecha_berry, :chesto_berry, :rawst_berry, :aspear_berry, :lum_berry, :sitrus_berry],
    anti_dmg_berries: [:occa_berry, :passho_berry, :wacan_berry, :rindo_berry, :yache_berry, :chople_berry, :kebia_berry, :shuca_berry, :coba_berry, :payapa_berry, :tanga_berry, :charti_berry, :kasib_berry, :haban_berry, :colbur_berry, :babiri_berry, :roseli_berry],
    rare_misc_1: [:fire_gem, :water_gem, :electric_gem, :grass_gem, :ice_gem, :fighting_gem, :poison_gem, :ground_gem, :flying_gem, :psychic_gem, :bug_gem, :rock_gem, :ghost_gem, :dragon_gem, :dark_gem, :steel_gem, :fairy_gem, :normal_gem],
    rare_misc_2: [:fire_gem, :water_gem, :electric_gem, :grass_gem, :ice_gem, :fighting_gem, :poison_gem, :ground_gem, :flying_gem, :psychic_gem, :bug_gem, :rock_gem, :ghost_gem, :dragon_gem, :dark_gem, :steel_gem, :fairy_gem, :normal_gem, :quick_claw, :lucky_egg, :grip_claw],
    rare_misc_3: [:fire_gem, :water_gem, :electric_gem, :grass_gem, :ice_gem, :fighting_gem, :poison_gem, :ground_gem, :flying_gem, :psychic_gem, :bug_gem, :rock_gem, :ghost_gem, :dragon_gem, :dark_gem, :steel_gem, :fairy_gem, :normal_gem, :quick_claw, :lucky_egg, :grip_claw, :ability_capsule, :ability_patch],
  }

  # Méthode pour choisir aléatoirement la quantité selon les probabilités
  def self.pick_quantity(quantity_probs = DEFAULT_QUANTITY_PROBS)
    total = quantity_probs.values.sum
    rand_val = rand(total) + 1
    quantity_probs.each do |qty, prob|
      return qty if rand_val <= prob
      rand_val -= prob
    end
  end

  # Méthode principale pour obtenir un objet randomisé
  # badge_count : nombre de badges du joueur
  # type_override : optionnel, force un type particulier
  # quantity_probs : optionnel, personnalisation des probabilités de quantité
  def self.pick_item_random(badge_count, type_override = nil, quantity_probs = DEFAULT_QUANTITY_PROBS)
    # Sélection de la catégorie selon badge
    types = type_override ? [type_override] : CATEGORIES[[badge_count, 5].min]
    # Choix d'un type aléatoire
    chosen_type = types.sample
    # Choix d'un objet dans ce type
    item = ITEMS_BY_TYPE[chosen_type].sample
    # Déterminer la quantité
    quantity = pick_quantity(quantity_probs)
    return item, quantity
  end
end

class Interpreter
  def pick_item_randomized(badge_count, type_override = nil, quantity_probs = nil, no_delete = false)
    quantity_probs ||= ItemRandomizer::DEFAULT_QUANTITY_PROBS
    item, quantity = ItemRandomizer.pick_item_random(badge_count, type_override, quantity_probs)
    $game_variables[Yuki::Var::Picked_Item] += 1
    add_item(item, no_delete, text_id: 4, count: quantity)
  end
end
