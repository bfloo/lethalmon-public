# Dresseurs sans classe (Studio 2.12 / PSDK 26.62).
# La classe d'un dresseur n'est plus lue dans 100029 mais dans une entité TrainerClass (noms en 100078).
# La migration a donné aux dresseurs dont la cellule 100029 était vide (545-547, 723, 896, 897, « ??? »)
# une classe placeholder trainer_class_58 « Trainer Class 58 », dont la ligne de 100078 a été vidée.
#
# 1. Une classe au nom vide compte comme « pas de classe » : BattleInfo#add_party ne l'ajoute pas et le
#    combat prend les messages sans classe (« ??? veut se battre ! ») au lieu de « ␣??? veut se battre ! ».
# 2. Bug PSDK sur ce chemin, jamais emprunté jusque-là : trainer_sending_pokemon_start_no_class remplit
#    PKNICK(2..) alors que les textes 18:18-20 attendent PKNICK(1..) => « ??? envoie  ! » sans le Pokémon.
module TrainerWithoutClass
  # @return [String, nil] nil when the trainer class has no name
  def class_name
    name = super
    return name.to_s.empty? ? nil : name
  end
end
Studio::Trainer.prepend(TrainerWithoutClass)

module Battle
  module Message
    module_function

    # When the trainer has no class and it sends out its Pokemon
    # @param name [String] name of the trainer
    # @param index [String] index of the trainer in the name array
    # @return [String]
    def trainer_sending_pokemon_start_no_class(name, index)
      # Get the pokemon
      arr = Array.new(@battle_info.vs_type) { |i| @logic.battler(1, i) }
      arr.select! { |pokemon| pokemon&.party_id == index }
      arr.each_with_index { |pokemon, i| @text.set_pknick(pokemon, i + 1) }
      return @text.parse(18, 18 + arr.size - 1, TRNAME[0] => name)
    ensure
      @text.reset_variables
    end
  end
end
