class Interpreter

  def handle_fusion
    pokemon_kept = $actors[$game_variables[Yuki::Var::Fusion_Keep]]
    pokemon_merged = $actors[$game_variables[Yuki::Var::Fusion_Merge]]

    pokemon_egg = $pokemon_party.daycare.fusion(pokemon_kept, pokemon_merged)

    #log_debug("=== FUSION DEBUG ===")
    #log_debug("Pokemon fusionné : #{pokemon_egg.name} (#{pokemon_egg.db_symbol})")

    loop do
      remindable = pokemon_egg.remindable_skills(4)
      #log_debug("Capacités réapprenables (4) : #{remindable.map(&:name).join(', ')}")
      #log_debug("Nombre de capacités réapprenables : #{remindable.size}")

      break unless remindable.any?

      learnt = false
      #log_debug("Ouverture du move reminder...")

      GamePlay.open_move_reminder(pokemon_egg, 4) do |scene|
        #log_debug("Dans le bloc scene, scene = #{scene.inspect}")
        learnt = scene.reminded_move?
        #log_debug("reminded_move? => #{learnt}")
      end

      #log_debug("Après le reminder : learnt = #{learnt}")
      #log_debug("Capacités actuelles du pokemon : #{pokemon_egg.skills_set.map { |s| s&.name }.compact.join(', ')}")
      break unless learnt
    end

    #log_debug("Ajout du pokemon à la party")
    $pokemon_party.add_pokemon(pokemon_egg)
    puts pokemon_egg.item_holding
    pokemon_egg.item_holding = 0
    #log_debug("=== FIN FUSION DEBUG ===")
  end

end