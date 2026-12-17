# =============================================================================
# 030 Interpreter.rb
# Commandes d'event (Script) pour piloter les effets overworld.
#
#   map_effect(:strong_wind, power: 7, debris: :leaves, direction: :down)
#   map_effect(:strong_wind, power: 3)          # change la puissance en fondu (garde le reste)
#   stop_map_effect(:strong_wind)               # fondu de sortie (40 frames)
#   stop_map_effect(:strong_wind, duration: 0)  # arrêt immédiat
#   stop_all_map_effects
#   map_effect_active?(:strong_wind)            # pour une condition
# =============================================================================
class Interpreter
  # Lance un effet overworld, ou modifie sa puissance / ses paramètres
  # @param symbol [Symbol] nom de l'effet (ex : :strong_wind)
  # @param power [Numeric] puissance 1 à 10
  # @param duration [Integer] durée du fondu en frames
  # @param params [Hash] paramètres propres à l'effet
  def map_effect(symbol, power: 5, duration: MapEffects::DEFAULT_DURATION, **params)
    MapEffects.start(symbol, power: power, duration: duration, **params)
    return true
  end

  # Arrête un effet overworld
  # @param symbol [Symbol]
  # @param duration [Integer] durée du fondu en frames (0 = immédiat)
  def stop_map_effect(symbol, duration: MapEffects::DEFAULT_DURATION)
    MapEffects.stop(symbol, duration: duration)
    return true
  end

  # Arrête tous les effets overworld
  # @param duration [Integer]
  def stop_all_map_effects(duration: MapEffects::DEFAULT_DURATION)
    MapEffects.stop_all(duration: duration)
    return true
  end

  # Indique si un effet est lancé
  # @param symbol [Symbol]
  # @return [Boolean]
  def map_effect_active?(symbol)
    MapEffects.active?(symbol)
  end
end
