# Séisme et Ampleur doublent leurs dégâts sur une cible qui utilise Tunnel ; Surf et Tourbillon
# doublent leurs dégâts sur une cible qui utilise Plongée. Mécanique officielle depuis la Gen II
# (Séisme/Ampleur) et la Gen III (Surf/Tourbillon).
# @see https://bulbapedia.bulbagarden.net/wiki/Dig_(move)
# @see https://bulbapedia.bulbagarden.net/wiki/Dive_(move)
#
# PSDK ne gère déjà ce doublement que pour Ampleur (300 Magnitude.rb dans pokemonsdk, non modifié
# ici). La cible semi-invulnérable est bien touchée par Séisme/Surf/Tourbillon dans tous les cas
# (ces trois attaques figurent déjà dans les exceptions de Battle::Move::TwoTurnBase::CAN_HIT_BY_TYPE),
# mais sans doubler les dégâts. Séisme et Surf utilisent la classe générique s_basic, et Tourbillon
# la classe générique s_bind partagée avec toutes les attaques d'immobilisation (Ligotage, Étau...) :
# on ne peut donc pas patcher ces classes génériques sans faire doubler des attaques qui ne le
# doivent pas. Chaque attaque concernée est donc déplacée sur sa propre classe be_method ; il faut
# mettre à jour battleEngineMethod dans Pokémon Studio en conséquence :
#   - earthquake.json : s_basic -> s_earthquake
#   - surf.json        : s_basic -> s_surf
#   - whirlpool.json   : s_bind  -> s_whirlpool
module Battle
  class Move
    module Mechanics
      # Double les dégâts d'une attaque quand sa cible est semi-invulnérable (Tunnel/Plongée) et
      # que cette attaque fait partie de celles qui doublent leurs dégâts dans cet état.
      module DoubleDamageOnDigDive
        # Attaques doublant leurs dégâts, par attaque déclenchant l'invulnérabilité de la cible
        # @return [Hash{Symbol => Array<Symbol>}]
        DOUBLE_DAMAGE_MOVES = {
          dig: %i[earthquake magnitude],
          dive: %i[surf whirlpool]
        }.freeze

        # Method calculating the damages done by the actual move
        # @param user [PFM::PokemonBattler] user of the move
        # @param target [PFM::PokemonBattler] target of the move
        # @return [Integer]
        def damages(user, target)
          d = super(user, target)
          return d unless double_damage_on_out_of_reach_target?(target)

          log_data("damage = #{d * 2} # #{d} * 2 (#{db_symbol} deals double damage against a semi-invulnerable target)")
          return (d * 2).floor
        end

        private

        # @param target [PFM::PokemonBattler] target of the move
        # @return [Boolean]
        def double_damage_on_out_of_reach_target?(target)
          effect = target.effects.get(&:out_of_reach?)
          return false unless effect

          return DOUBLE_DAMAGE_MOVES[effect.move.db_symbol]&.include?(db_symbol) == true
        end
      end
    end

    # Séisme : double ses dégâts sur une cible utilisant Tunnel
    class Earthquake < Basic
      include Mechanics::DoubleDamageOnDigDive
    end
    Move.register(:s_earthquake, Earthquake)

    # Surf : double ses dégâts sur une cible utilisant Plongée
    class Surf < Basic
      include Mechanics::DoubleDamageOnDigDive
    end
    Move.register(:s_surf, Surf)

    # Tourbillon : double ses dégâts sur une cible utilisant Plongée
    class Whirlpool < Bind
      include Mechanics::DoubleDamageOnDigDive
    end
    Move.register(:s_whirlpool, Whirlpool)
  end
end
