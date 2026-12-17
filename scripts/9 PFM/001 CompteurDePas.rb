module PFM
	class GameState
		attr_reader :dungeon_steps
		on_initialize(:dungeon_steps) { @dungeon_steps = 0 }
		on_initialize(:is_dungeon_finished) { @is_dungeon_finished = true }
		# Change the dugeon_steps
		# @param v [Integer]
		def dungeon_steps=(v)
			@dungeon_steps = v.to_i.abs
		end
		attr_accessor :is_dungeon_finished

		def steps_dungeon
			#log_error("#{@dungeon_steps} #{$game_variables[996]} #{@is_dungeon_finished}")
			return if cant_process_event_tasks?

			apply_dungeon_step
		end

		# Applique un pas de donjon sans la garde cant_process_event_tasks?, qui ne vaut que pour
		# les pas reellement marches (elle bloque entre autres pendant une glissade). Sert aux couts
		# en pas factures par un autre systeme, comme une rencontre sur la pente du DJ26.
		def apply_dungeon_step
			return if @is_dungeon_finished
			return if $game_switches[977] == true
			return unless @dungeon_steps < $game_variables[996]
			@dungeon_steps += 1
			decrease_steps if $game_switches[Yuki::Sw::Skip_Steps_Upgrade]
			return unless @dungeon_steps == $game_variables[996]
			if $bag.has_item?(:extension_dexplo) && $game_switches[112] == false
				return $game_temp.common_event_id = Game_CommonEvent::EXTENDER
			end
			handle_end_dungeon
		end

		# @param count [Integer]
		# @return [Boolean] le coût en pas est payable sans finir l'exploration
		def dungeon_steps_affordable?(count)
			return @dungeon_steps + count < $game_variables[996]
		end

		# Facture un coût en pas (sans fin d'exploration)
		# @param count [Integer]
		def charge_dungeon_steps(count)
			@dungeon_steps += count
		end

		def decrease_steps
			luck = [1, 3, 6, 9, 12, 15]
			index = $game_variables[988]

			return unless index.between?(0, luck.size - 1)

			if rand(0..100) < luck[index]
				@dungeon_steps = [@dungeon_steps - 1, 0].max
				$game_variables[Yuki::Var::Skipped_Steps] += 1
			end
		end


		def handle_end_dungeon
			$game_switches[Yuki::Sw::DUNGEON_FINISHED] = true
			$game_map.need_refresh = true
			$game_switches[75] = true # player_spotted? OFF -> Bug dans le DJ8 si on prends un tronc en même temps que la fin d'un DJ
			$game_variables[122] += @dungeon_steps # Stats de nombre de pas total
			$game_variables[Yuki::Var::StepDoneLastDJ] = @dungeon_steps # Pour les stats
			@dungeon_steps = 0 # Remise à zéro des Pas pour le prochain donjon
			$scene.message_window.auto_skip = true
			$scene.display_message(ext_text(24,10))
			@is_dungeon_finished = true
		end
	end
end
Scheduler::EventTasks.on(:end_step, 'Donjon steps', -1) { PFM.game_state.steps_dungeon }