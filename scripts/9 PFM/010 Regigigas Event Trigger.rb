module PFM
	class GameState
		def regigigas_trigger
			return if $game_switches[114] == true
			# Liste des trois Poké nécessaire dans l'équipe pour invoquer Regigigas
			required_mons = %i[regirock regice registeel]

			# On prends le db_symbol des Pokémon présent dans l'équipe du joueur
			actors_symbol = $actors.map(&:db_symbol)

			# On soustrait à notre tableau des Regis l'équipe du joueur, si la soustraction renvoie un tableau vide, c'est 
			# que le joueur a tous les Regis dans son équipe
			#$game_system.map_interpreter.launch_common_event(69) if (required_mons - actors_symbol).empty?
			$game_switches[113] = true if (required_mons - actors_symbol).empty?
		end
	end
end
Scheduler::EventTasks.on(:end_step, 'Regigigas Trigger', -1) { PFM.game_state.regigigas_trigger }