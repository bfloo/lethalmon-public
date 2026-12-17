module Fishing
  # Shiny du minijeu et bonus de prise parfaite, appliqués au Pokémon du combat de pêche
  module Rewards
    # Accesseurs des IV
    IV_ACCESSORS = %i[iv_hp iv_atk iv_dfe iv_spd iv_ats iv_dfs]
    # IV maximale
    MAX_IV = 31

    module_function

    # Probabilité shiny du jeu (shiny_rate tenté shiny_attempts fois, surcharges comprises)
    # @param rate [Numeric, nil] seuil sur 0x10000 (défaut : shiny_rate)
    # @return [Float]
    def shiny_chance(rate = nil)
      probe = PFM::Pokemon.allocate
      rate = (rate || probe.shiny_rate).clamp(0, 0x10000) / 65_536.0
      attempts = probe.shiny_attempts.clamp(1, Float::INFINITY)
      return 1 - (1 - rate)**attempts
    end

    # @param pool [Hash]
    # @return [Boolean]
    def roll_shiny(pool)
      return pool.fetch(:shiny, true) && rand < shiny_chance
    end

    # Prépare les modificateurs du prochain combat
    # @param shiny [Boolean]
    # @param perfect [Boolean]
    def prepare_battle(shiny:, perfect:)
      @pending = { shiny: shiny, perfect: perfect }
    end

    # @return [Boolean] le prochain combat est un combat de pêche
    def pending?
      return !@pending.nil?
    end

    def clear
      @pending = nil
    end

    # Applique les modificateurs en attente
    # @param creatures [Array<PFM::Pokemon>]
    def apply(creatures)
      return unless (mods = @pending)

      creatures.each do |creature|
        creature.shiny = mods[:shiny] || (mods[:perfect] && rand < shiny_chance * PERFECT_SHINY_MULTIPLIER)
        give_perfect_ivs(creature) if mods[:perfect]
      end
    end

    # Garantit PERFECT_IVS IV à 31 (celles déjà à 31 comptent)
    # @param creature [PFM::Pokemon]
    def give_perfect_ivs(creature)
      imperfect = IV_ACCESSORS.reject { |accessor| creature.send(accessor) >= MAX_IV }
      missing = PERFECT_IVS - (IV_ACCESSORS.size - imperfect.size)
      imperfect.sample(missing.clamp(0, imperfect.size)).each { |accessor| creature.send(:"#{accessor}=", MAX_IV) }
      creature.hp = creature.max_hp
    end
  end
end

# Branche Fishing::Rewards sur la génération du combat sauvage
module WildBattleFishingRewards
  # Un combat de pêche ignore (sans le consommer) le délai posé quand le joueur refuse de relancer
  # un Repousse : PSDK annulerait sinon la prise en silence
  def setup(battle_id = 1)
    return super unless Fishing::Rewards.pending?

    game_state = PFM.game_state
    cooldown = game_state.repel_step_cooldown
    game_state.repel_step_cooldown = false
    begin
      return super
    ensure
      game_state.repel_step_cooldown = cooldown
      Fishing::Rewards.clear
    end
  end

  private

  # Applique shiny et IV avant que PSDK n'utilise la créature (historique, chaîne de pêche)
  def select_creature(group, creature_to_select)
    creatures = super
    Fishing::Rewards.apply(creatures) if creatures.is_a?(Array)
    return creatures
  end

  # Un Pokémon ferré ne s'enfuit pas à cause d'Intimidation & co.
  def weak_creature_intimidation_check?(selected_creature)
    return false if Fishing::Rewards.pending?

    return super
  end
end

PFM::Wild_Battle.prepend(WildBattleFishingRewards)
