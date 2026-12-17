# =============================================================================
# 001 MapEffects.rb
# Framework d'effets visuels overworld (Scene_Map), indépendant de la météo PSDK.
#
# - Registre des effets : MapEffects.register(:symbole, Classe)
# - État persistant : stocké dans $game_screen.map_effects (donc sauvegardé).
#   Un effet est lié à la map où il a été lancé et disparaît au changement de map.
#   Uniquement des Hash/Float/Symbol pour que les sauvegardes restent lisibles
#   même si un effet disparaît du code.
# - Fondus de puissance gérés côté logique (Game_Screen#update, cf. 010)
# - Rendu fait par Spriteset_Map (cf. 020), commandes d'event en 030.
#
# Voir README.md dans ce dossier pour créer un nouvel effet.
# =============================================================================
module MapEffects
  # z de base des effets dans le viewport de la map
  # (météo PSDK = 1000, fog RMXP = 3000)
  Z = 1500
  # Dossier des graphismes, relatif à graphics/animations/
  GRAPHICS_ROOT = 'map_effects'
  # Puissance maximale d'un effet
  MAX_POWER = 10.0
  # Durée de fondu par défaut (en frames)
  DEFAULT_DURATION = 40

  @registry = {}

  class << self
    # Enregistre un nouvel effet
    # @param symbol [Symbol] nom utilisé dans les commandes d'event
    # @param klass [Class<MapEffects::Base>]
    def register(symbol, klass)
      @registry[symbol] = klass
    end

    # Classe d'un effet enregistré
    # @param symbol [Symbol]
    # @return [Class<MapEffects::Base>, nil]
    def effect_class(symbol)
      @registry[symbol]
    end

    # États des effets en cours
    # @return [Hash{Symbol => Hash}]
    def states
      $game_screen.map_effects
    end

    # Indique si un effet est lancé (et pas en train de s'arrêter)
    # @param symbol [Symbol]
    # @return [Boolean]
    def active?(symbol)
      state = states[symbol]
      !state.nil? && state[:target] > 0
    end

    # Lance un effet, ou modifie sa puissance / ses paramètres s'il tourne déjà
    # (les paramètres non précisés gardent leur valeur actuelle)
    # @param symbol [Symbol]
    # @param power [Numeric] puissance cible (0 à 10)
    # @param duration [Integer] durée du fondu en frames
    # @param params [Hash] paramètres propres à l'effet
    def start(symbol, power: 5, duration: DEFAULT_DURATION, **params)
      klass = effect_class(symbol)
      return log_error("MapEffects : effet inconnu #{symbol.inspect}") unless klass

      # Si l'effet tourne déjà, seuls les paramètres précisés changent
      previous = states[symbol]&.fetch(:params, nil) || {}
      params = klass.default_params.merge(previous).merge(params)
      state = (states[symbol] ||= { power: 0.0, target: 0.0, step: 0.0, generation: 0, params: params })
      if state[:params] != params
        state[:params] = params
        state[:generation] += 1
      end
      state.delete(:instant)
      state[:map_id] = $game_map.map_id
      apply_target(state, power.to_f.clamp(0.0, MAX_POWER), duration)
      klass.on_start(state)
    end

    # Arrête un effet avec un fondu
    # @param symbol [Symbol]
    # @param duration [Integer] durée du fondu en frames (0 = disparition immédiate)
    def stop(symbol, duration: DEFAULT_DURATION)
      return unless (state = states[symbol])

      state[:instant] = true if duration.to_i <= 0
      apply_target(state, 0.0, duration)
      effect_class(symbol)&.on_stop(state, duration.to_i)
    end

    # Arrête tous les effets
    # @param duration [Integer]
    def stop_all(duration: DEFAULT_DURATION)
      states.keys.each { |symbol| stop(symbol, duration: duration) }
    end

    # Crée l'objet graphique d'un effet
    # @param symbol [Symbol]
    # @param viewport [Viewport]
    # @param state [Hash]
    # @return [MapEffects::Base, nil]
    def create(symbol, viewport, state)
      effect_class(symbol)&.new(viewport, symbol, state)
    end

    # Indique si un effet appartient à la map actuelle (un effet ne suit pas le joueur
    # d'une map à l'autre)
    # @param state [Hash]
    # @return [Boolean]
    def on_current_map?(state)
      state[:map_id].nil? || state[:map_id] == $game_map.map_id
    end

    # Fait avancer les fondus et retire les effets terminés (appelé chaque frame)
    # @param effect_states [Hash{Symbol => Hash}]
    def update_states(effect_states)
      effect_states.delete_if do |symbol, state|
        klass = effect_class(symbol)
        next true unless klass # effet retiré du code : on nettoie la sauvegarde

        state[:map_id] ||= $game_map.map_id # état antérieur à ce suivi : rattaché à la map actuelle
        unless on_current_map?(state)
          # Changement de map : l'effet disparaît immédiatement
          state[:instant] = true
          klass.on_leave_map(state)
          next true
        end

        advance(state)
        klass.on_update(state)
        finished = state[:target] <= 0 && state[:power] <= 0
        klass.on_end(state) if finished
        next finished
      end
    end

    private

    # Définit la puissance cible et la vitesse du fondu
    # @param state [Hash]
    # @param target [Float]
    # @param duration [Integer]
    def apply_target(state, target, duration)
      state[:target] = target
      if duration.to_i <= 0
        state[:power] = target
        state[:step] = 0.0
      else
        state[:step] = (target - state[:power]).abs / duration.to_f
      end
    end

    # Rapproche la puissance de sa cible
    # @param state [Hash]
    def advance(state)
      power = state[:power]
      target = state[:target]
      return if power == target

      step = state[:step] > 0 ? state[:step] : (target - power).abs
      state[:power] = power < target ? [power + step, target].min : [power - step, target].max
    end
  end
end
