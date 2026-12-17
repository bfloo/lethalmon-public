# F1 (proc 'KeyBinding addition' de PSDK) et le bouton tactile « Touches » d'Android
# (53 AndroidControls/001) ouvrent GamePlay::KeyBinding depuis Graphics.update, n'importe où, dès que
# $game_temp.message_window_showing est faux. Or au tout premier frame d'un display_message, le
# message est déjà posé dans $game_temp.message_text mais la fenêtre de la scène ne l'a pas encore
# affiché (message_window_showing encore faux) : la fenêtre de KeyBinding le récupère, l'affiche et le
# termine à la place de la scène.
# En combat, pendant la transition (Battle::Visual::Transition), ça débloque la suite de l'animation
# alors que le display_message de la scène n'est pas fini : « Le Champion envoie X » est lancé dans
# le display_message de « Vous êtes défié par » => ScriptError « display_message was called inside
# display_message » (Arène Fée, Android 1.7.0).
#
# Correctif : ces raccourcis attendent aussi qu'aucun message ne soit en attente (message_text),
# la même condition que Yuki::Animation::MessageLocked.
module KeyBindingShortcutGuard
  module_function

  # Tell if a message is shown or waiting to be shown by the current scene
  # @return [Boolean]
  def message_pending?
    return false unless $game_temp

    return $game_temp.message_window_showing || !$game_temp.message_text.nil?
  end
end

# Proc F1 de PSDK (9 Loaded Last/100 PSDK Tasks.rb), même corps avec la garde en plus
Scheduler.instance_variable_get(:@tasks)[:on_update]&.each_value do |tasks|
  tasks.each do |task|
    next unless task.is_a?(Scheduler::ProcTask) && task.name == 'KeyBinding addition'

    task.instance_variable_set(:@proc, proc do
      if $scene.class != GamePlay::KeyBinding &&
         Input::Keyboard.press?(Input::Keyboard::F1) && !KeyBindingShortcutGuard.message_pending?
        Studio::Text.load unless $options
        GamePlay::KeyBinding.new.main
        Graphics.transition
      end
    end)
  end
end
