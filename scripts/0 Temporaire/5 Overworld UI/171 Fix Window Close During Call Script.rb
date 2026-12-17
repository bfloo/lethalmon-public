# Closing the game window while a Call Script runs a scene (GamePlay.open_choose_starter_ui, a shop, the
# PC...) makes Graphics.update raise LiteRGSS::DisplayWindow::ClosedWindowError inside that scene. It is a
# StandardError, so Interpreter#eval_script rescues it: Yuki::EXC.run drops it silently (closing the window
# isn't a crash), then eval_script sets $scene = nil to stop the game.
#
# The game doesn't stop right away though: the Interpreter#update loop keeps executing the next commands of
# the event in the same frame. With $scene = nil, the first one that shows a message crashes
# (receive_pokemon_sequence -> rmxp_message -> nil.display_message, Map044 event 3 in a crash report), writes
# an Error.log and sends a crash report for what was only the player closing the game. Those commands also
# run for real meanwhile (the starter was added to the party).
#
# Fix: let ClosedWindowError go through the Call Script / condition / move route rescues, up to the main
# loop (tools/GameLoader/Z_main.rb) which already handles it as a normal close, exactly as when the window
# is closed on the map.
class Interpreter
  # Function that execute a script
  # @param script [String]
  def eval_script(script)
    last_eval = Yuki::EXC.get_eval_script
    Yuki::EXC.set_eval_script(script)
    send(resolve_method_symbol(Interpreter, script))
  rescue LiteRGSS::DisplayWindow::ClosedWindowError
    raise
  rescue StandardError => e
    Yuki::EXC.run(e)
    $scene = nil # It's better to close the game in that case
  ensure
    Yuki::EXC.set_eval_script(last_eval)
  end

  # Evaluate a script for a condition
  # @param script [String]
  # @return [Boolean]
  def eval_condition_script(script)
    last_eval = Yuki::EXC.get_eval_script
    Yuki::EXC.set_eval_script(script)
    result = send(resolve_method_symbol(Interpreter, script)) ? true : false
    return result
  rescue LiteRGSS::DisplayWindow::ClosedWindowError
    raise
  rescue StandardError => e
    Yuki::EXC.run(e)
    return false
  ensure
    Yuki::EXC.set_eval_script(last_eval)
  end
end

class Game_Character
  private

  # Function that execute a script
  # @param script [String]
  def eval_script(script)
    last_eval = Yuki::EXC.get_eval_script
    Yuki::EXC.set_eval_script(script)
    send(resolve_method_symbol(Game_Character, script))
  rescue LiteRGSS::DisplayWindow::ClosedWindowError
    raise
  rescue StandardError => e
    Yuki::EXC.run(e)
  ensure
    Yuki::EXC.set_eval_script(last_eval)
  end
end
