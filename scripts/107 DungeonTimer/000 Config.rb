# Timer d'exploration de donjon (doc : README.md de ce dossier)
module DungeonTimer
  # Secondes de timer par pas de donjon (300 pas = 10 min)
  SECONDS_PER_STEP = 2
  # Secondes restantes sous lesquelles le timer passe en rouge
  WARNING_SECONDS = 60
  # Secondes restantes sous lesquelles le timer clignote
  BLINK_SECONDS = 10
  # Temps maximal compté en une frame (en secondes)
  MAX_FRAME_DELTA = 0.25
  # % de ralentissement de l'upgrade « pas sautés » (switch 111), par nombre de badges
  SKIP_STEPS_SLOWDOWN = [1, 3, 6, 9, 12, 15]
  # Switch posé par le common event de l'Extension d'explo
  EXTENDER_USED_SWITCH = 112
end
