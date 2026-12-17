module DungeonSpawns
  # Tirage de l'espèce d'un spawn (entrées au format de la pêche, sans dépendance au moteur)
  module Pools
    module_function

    # Tiers qui proposent au moins une espèce à ce nombre de badges et à ce moment de la journée, plus les tiers
    # vides (species: []) : tirés, ils ne font rien apparaître sur la case, ce qui rend la zone plus rare
    # @param zone [Hash]
    # @param badges [Integer]
    # @param time [Symbol, nil] :day, :night, ou nil (heure inconnue : le time: des tiers est ignoré)
    # @return [Array<Array(Hash, Array<Hash>)>] [tier, entrées résolues (vide pour un tier vide)]
    def tiers(zone, badges, time = nil)
      return zone[:tiers].filter_map do |tier|
        next if time && tier[:time] && tier[:time] != time
        next if tier[:weight].to_f <= 0

        species = Array(tier[:species])
        entries = species.filter_map { |entry| Fishing::Encounters.resolve(Array(entry), badges, nil) }
        next if entries.empty? && !species.empty?

        next [tier, entries]
      end
    end

    # @param zone [Hash]
    # @param badges [Integer]
    # @param time [Symbol, nil]
    # @return [Array(Hash, Hash), nil] [tier, { specie:, form:, rate: }] ; nil : rien (tier vide tiré, ou aucun tier)
    def pick(zone, badges, time = nil)
      tier, entries = weighted_sample(tiers(zone, badges, time)) { |(candidate, _)| candidate[:weight] }
      entry = entries && weighted_sample(entries) { |candidate| candidate[:rate] }
      return entry && [tier, entry]
    end

    # Chances de chaque espèce de la zone (le total est sous 100 % s'il y a des tiers vides : le reste est « rien »)
    # @param zone [Hash]
    # @param badges [Integer]
    # @param time [Symbol, nil]
    # @return [Hash{Array(Symbol, Object) => Float}] [espèce, forme] => %
    def odds(zone, badges, time = nil)
      tiers = tiers(zone, badges, time)
      total = tiers.sum { |(tier, _)| tier[:weight].to_f }
      return tiers.each_with_object(Hash.new(0.0)) do |(tier, entries), odds|
        rates = entries.sum { |entry| entry[:rate].to_f }
        entries.each do |entry|
          odds[[entry[:specie], entry[:form]]] += 100 * tier[:weight] / total * entry[:rate] / rates
        end
      end
    end

    # Niveaux d'un spawn : plage de levels du palier de badges (la dernière au-delà), décalée du level_bonus de
    # la zone et bornée de 1 à 100
    # @param levels [Array<Range>]
    # @param badges [Integer]
    # @param bonus [Integer] level_bonus de la zone (0 : Spiritomb)
    # @return [Range]
    def level_range(levels, badges, bonus = 0)
      range = levels[badges.clamp(0, levels.size - 1)]
      return (range.min + bonus).clamp(1, 100)..(range.max + bonus).clamp(1, 100)
    end

    # @param items [Array]
    # @yieldreturn [Numeric] poids de l'élément
    # @return [Object, nil]
    def weighted_sample(items)
      total = items.sum { |item| yield(item).to_f }
      return nil if total <= 0

      roll = rand * total
      return items.find { |item| (roll -= yield(item).to_f) < 0 } || items.last
    end
  end
end
