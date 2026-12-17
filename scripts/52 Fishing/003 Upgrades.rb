module Fishing
  # Améliorations de canne, sauvegardées dans $user_data[:fishing_upgrades]
  # ({ owned: { slot => niveau acheté }, equipped: { slot => niveau équipé } })
  module Upgrades
    module_function

    # @return [Hash]
    def data
      return $user_data[:fishing_upgrades] ||= { owned: {}, equipped: {} }
    end

    # @param slot [Symbol]
    # @return [Hash] entrée de Fishing::UPGRADES
    def config(slot)
      return UPGRADES[slot]
    end

    # @param slot [Symbol]
    # @return [Array<Hash>]
    def levels(slot)
      return UPGRADES[slot][:levels]
    end

    # @param slot [Symbol]
    # @param level [Integer] 1-indexé
    # @return [Hash, nil]
    def level_data(slot, level)
      return nil if level <= 0

      return levels(slot)[level - 1]
    end

    # @param slot [Symbol]
    # @return [Integer]
    def owned_level(slot)
      return data[:owned].fetch(slot, 0)
    end

    # @param slot [Symbol]
    # @return [Integer]
    def equipped_level(slot)
      return data[:equipped].fetch(slot, 0)
    end

    # @param slot [Symbol]
    # @param level [Integer]
    # @return [Symbol] :equipped, :owned, :buyable ou :locked
    def status(slot, level)
      return :equipped if equipped_level(slot) == level
      return :owned if level <= owned_level(slot)
      return :buyable if level == owned_level(slot) + 1

      return :locked
    end

    # Achète le niveau suivant et l'équipe
    # @param slot [Symbol]
    # @param level [Integer]
    # @return [Boolean] si l'achat a eu lieu
    def buy(slot, level)
      return false unless status(slot, level) == :buyable

      price = level_data(slot, level)[:price]
      return false if PFM.game_state.money < price

      PFM.game_state.lose_money(price)
      data[:owned][slot] = level
      equip(slot, level)
      return true
    end

    # @param slot [Symbol]
    # @param level [Integer]
    def equip(slot, level)
      data[:equipped][slot] = level if level <= owned_level(slot)
    end

    # Valeur d'un effet du niveau équipé
    # @param slot [Symbol]
    # @param key [Symbol]
    # @param default [Numeric] valeur sans amélioration
    # @return [Numeric]
    def equipped_effect(slot, key, default)
      return level_data(slot, equipped_level(slot))&.fetch(key, default) || default
    end

    # @return [Integer] hauteur ajoutée à la zone (moulinet)
    def bar_bonus
      return equipped_effect(:reel, :bar_bonus, 0)
    end

    # @return [Float] bonus de rareté (appât)
    def rare_bonus
      return equipped_effect(:bait, :rare_bonus, 0)
    end

    # @return [Float] multiplicateur de la baisse de la jauge (fil)
    def loss_multiplier
      return equipped_effect(:line, :loss_multiplier, 1)
    end

    # @return [Integer] pas retirés au coût d'une pêche (poignée)
    def step_reduction
      return equipped_effect(:grip, :step_reduction, 0)
    end

    # Poids des paliers avec l'appât : le plus rare ×(1 + rare_bonus), le plus commun inchangé
    # @param tiers [Array<Hash>] du plus commun au plus rare
    # @return [Array<Float>]
    def tier_weights(tiers)
      bonus = rare_bonus
      last = [tiers.size - 1, 1].max
      return tiers.each_with_index.map { |tier, index| tier[:weight] * (1 + bonus * index.fdiv(last)) }
    end
  end
end
